import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/model/dmwo_question_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/domain/dmwo_question_repo.dart';
import 'package:ministry_of_minority_affairs/app/modules/projectDetails/data/services/ffmpeg_video_compressor.dart';
import 'package:ministry_of_minority_affairs/app/modules/projectDetails/mixin/compress_mixin.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/view/dmwolist_view.dart';

class DMWOQuestionController extends GetxController
    with SnackBarMixin, PopupMixin, CompressMixin {
  DMWOQuestionController(this.authService, this.repo);

  final AuthService authService;
  final DMWOQuestionRepo repo;

  int currentStep = 0;
  bool isLoadingDetails = false;
  bool isSubmitting = false;
  bool isFetchingLocation = false;
  String? loadError;

  /// True while any media field is being uploaded.
  final Set<String> uploadingFields = <String>{};

  DMWOQuestionDataModel? projectDetails;

  /// Holds the values used by the form and PATCH payload.
  /// For media fields, values are remote URLs returned by the upload API.
  final Map<String, String> answers = <String, String>{};
  final Map<String, TextEditingController> textControllers =
      <String, TextEditingController>{};
  final Set<String> checkedGaps = <String>{};

  /// API fields that already contained a non-empty value in the GET response.
  final Set<String> prefilledFields = <String>{};

  /// Date/time values generated locally because the API returned them empty.
  final Set<String> autoCapturedFields = <String>{};

  final ImagePicker _imagePicker = ImagePicker();
  final FfmpegVideoCompressor _videoCompressor = FfmpegVideoCompressor();
  final RxString projectId = ''.obs;

  bool get isUploadingMedia => uploadingFields.isNotEmpty;
  bool get isBusy => isSubmitting || isUploadingMedia;
  bool get hasLocationCoordinates =>
      answer('latitude').isNotEmpty && answer('longitude').isNotEmpty;
  bool get hasApiLocationCoordinates =>
      prefilledFields.contains('latitude') &&
      prefilledFields.contains('longitude');

  @override
  void onInit() {
    super.onInit();

    // Keep the handover date visible from the first frame, including while the
    // details request is in flight. A non-empty API value replaces this below.
    final initialHandoverDate = _formatApiDate(DateTime.now());
    answers['handoverDate'] = initialHandoverDate;
    textControllers.putIfAbsent('handoverDate', () => TextEditingController())
      ..text = initialHandoverDate;
    autoCapturedFields.add('handoverDate');

    final arguments = Get.arguments;
    if (arguments is Map) {
      projectId.value = arguments['id']?.toString() ?? '';
    } else if (arguments is String) {
      projectId.value = arguments;
    }

    if (projectId.value.isNotEmpty) {
      getDMWOProjectDetails();
    } else {
      loadError = 'Project ID was not provided.';
      update();
    }
  }

  Future<void> getDMWOProjectDetails() async {
    try {
      isLoadingDetails = true;
      loadError = null;
      update();

      final response = await repo.getDMWOProjectDetails(id: projectId.value);

      if (response == null) {
        loadError = 'Unable to load project details.';
        return;
      }

      if (response.statusCode != '200') {
        loadError = response.statusMessage ?? 'Unable to load project details.';
        return;
      }

      final data = response.data;
      if (data == null) {
        loadError = 'Project details were not found.';
        return;
      }

      projectDetails = data;
      _populateFields(data);
    } catch (error, stackTrace) {
      loadError = error.toString();
      debugPrint('NIRD details loading error: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isLoadingDetails = false;
      update();
    }
  }

  /// Hydrates scalar fields from the GET response. Booleans are represented
  /// as YES/NO for the existing choice controls.
  void _populateFields(DMWOQuestionDataModel data) {
    final json = data.toJson();
    prefilledFields.clear();
    autoCapturedFields.clear();

    for (final entry in json.entries) {
      final key = entry.key;
      final value = entry.value;
      if (value == null || value is List || value is Map) continue;

      final fieldValue =
          value is bool ? (value ? 'YES' : 'NO') : value.toString().trim();

      if (fieldValue.isNotEmpty) {
        // false is a valid API value and must also be treated as prefilled.
        prefilledFields.add(key);
        answers[key] = fieldValue;
        textControllers.putIfAbsent(key, () => TextEditingController()).text =
            fieldValue;
      } else {
        answers.remove(key);
        textControllers.putIfAbsent(key, () => TextEditingController()).clear();
      }
    }

    // Populate current date/time only when the API did not provide a value.
    final now = DateTime.now();
    if (!prefilledFields.contains('dateOfVisit')) {
      final value = _formatVisitDate(now);
      answers['dateOfVisit'] = value;
      textControllers
          .putIfAbsent('dateOfVisit', () => TextEditingController())
          .text = value;
      autoCapturedFields.add('dateOfVisit');
    }

    if (!prefilledFields.contains('timeOfVisit')) {
      final value = _formatVisitTime(now);
      answers['timeOfVisit'] = value;
      textControllers
          .putIfAbsent('timeOfVisit', () => TextEditingController())
          .text = value;
      autoCapturedFields.add('timeOfVisit');
    }

    if (!prefilledFields.contains('handoverDate')) {
      final value = _formatApiDate(now);
      answers['handoverDate'] = value;
      textControllers
          .putIfAbsent('handoverDate', () => TextEditingController())
          .text = value;
      autoCapturedFields.add('handoverDate');
    }

    checkedGaps.clear();
    for (final gap in data.gapsArray ?? <DMWOGapModel>[]) {
      final key = gap.key ?? gap.gap;
      if (key == null || key.isEmpty) continue;
      checkedGaps.add(key);
      if (gap.remark != null) {
        textControllers.putIfAbsent(
          'gap_$key',
          () => TextEditingController(text: gap.remark!),
        );
      }
    }
  }

  String _formatVisitDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }

  String _formatApiDate(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  String _formatVisitTime(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// Pass the exact API/model JSON field name.
  bool isFieldReadOnly(String apiFieldKey) =>
      prefilledFields.contains(apiFieldKey) ||
      autoCapturedFields.contains(apiFieldKey);

  /// Resolve whether a text controller belongs to a prefilled API field.
  bool isTextControllerReadOnly(TextEditingController fieldController) {
    for (final entry in textControllers.entries) {
      if (identical(entry.value, fieldController)) {
        return isFieldReadOnly(entry.key);
      }
    }
    return false;
  }

  TextEditingController text(String key, {String initialValue = ''}) {
    return textControllers.putIfAbsent(
      key,
      () => TextEditingController(text: initialValue),
    );
  }

  String answer(String key) => answers[key] ?? '';

  void setAnswer(String key, String value) {
    answers[key] = value;
    final fieldController = textControllers[key];
    if (fieldController != null && fieldController.text != value) {
      fieldController.text = value;
    }
    update();
  }

  void toggleGap(String key, bool selected) {
    if (selected) {
      checkedGaps.add(key);
    } else {
      checkedGaps.remove(key);
    }
    update();
  }

  /// Uploads one local media file and returns the server URL.
  /// The URL is saved in [answerKey] and its TextEditingController.
  /// The local device path is never placed in the PATCH payload.
  Future<String?> uploadMediaFile({
    required File file,
    required String answerKey,
  }) async {
    if (!await file.exists()) {
      _showMessage(
        'File not found',
        'The selected file is no longer available.',
      );
      return null;
    }

    if (uploadingFields.contains(answerKey)) return null;

    try {
      uploadingFields.add(answerKey);
      update();

      final response = await repo.uploadPhotoAndVideo(files: file);
      final uploadedUrl = response?.data?.path;

      if (response == null ||
          response.statusCode != '200' ||
          uploadedUrl == null ||
          uploadedUrl.trim().isEmpty) {
        throw Exception(response?.statusMessage ?? 'Media upload failed.');
      }

      // Save only the remote URL. This is what _buildSectionPayload sends.
      answers[answerKey] = uploadedUrl;
      text(answerKey).text = uploadedUrl;
      update();
      return uploadedUrl;
    } catch (error, stackTrace) {
      debugPrint('Media upload failed for $answerKey: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage(
        'Upload failed',
        'Unable to upload the selected media. Please try again.',
      );
      return null;
    } finally {
      uploadingFields.remove(answerKey);
      update();
    }
  }

  /// Capture one image and upload it immediately.
  Future<void> captureImage(String answerKey) async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (image == null) return;

      final compressed = await compressImageIfNeeded(File(image.path));
      if (await compressed.length() >= 2 * 1024 * 1024) {
        _showMessage(
          'Image too large',
          'Please capture an image smaller than 2 MB.',
        );
        return;
      }
      await uploadMediaFile(file: compressed, answerKey: answerKey);
    } catch (error, stackTrace) {
      debugPrint('Image capture failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage('Image error', 'Unable to capture the image.');
    }
  }

  /// Capture one video and upload it immediately.
  Future<void> captureVideo({String answerKey = 'shortVideoPath'}) async {
    try {
      final video = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 2),
      );
      if (video == null) return;

      final compressed = await _videoCompressor.compressIfNeeded(
        File(video.path),
      );
      if (await compressed.length() >= 20 * 1024 * 1024) {
        _showMessage(
          'Video too large',
          'Please capture a video smaller than 20 MB.',
        );
        return;
      }
      await uploadMediaFile(file: compressed, answerKey: answerKey);
    } catch (error, stackTrace) {
      debugPrint('Video capture failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage('Video error', 'Unable to capture the video.');
    }
  }

  Future<void> uploadAudioFile({
    required File file,
    required String answerKey,
  }) async {
    await uploadMediaFile(file: file, answerKey: answerKey);
  }

  Future<void> captureCurrentLocation() async {
    if (isFetchingLocation) return;
    isFetchingLocation = true;
    update();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('Location disabled', 'Please enable location services.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('Permission denied', 'Location permission is required.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final lat = position.latitude.toStringAsFixed(6);
      final lng = position.longitude.toStringAsFixed(6);
      setAnswer('latitude', lat);
      setAnswer('longitude', lng);
    } catch (error, stackTrace) {
      debugPrint('Current location capture failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage('Location error', 'Unable to capture the current location.');
    } finally {
      isFetchingLocation = false;
      update();
    }
  }

  /// Asset Details -> PATCH with submit='' -> move to Tool 1 on success.
  Future<void> submitAssetDetailsAndNext() async {
    final success = await _patchSection(
      submit: '',
      fields: _assetDetailsFields,
    );
    if (success) {
      currentStep = 1;
      update();
    }
  }

  /// Tool 1 -> PATCH with submit='tool1' -> move to Tool 2 on success.
  Future<void> submitToolOneAndNext() async {
    if (projectDetails?.tool1Submitted == true) {
      currentStep = 1;
      update();
      return;
    }
    if (!await _confirmSubmission('Tool 1')) return;
    final success = await _patchSection(
      submit: 'tool1',
      fields: _toolOneFields,
    );
    if (success) {
      currentStep = 1;
      update();
    }
  }

  /// Tool 2 -> PATCH with submit='tool2'.
  Future<void> submitToolTwo() async {
    if (projectDetails?.tool2Submitted == true) {
      Get.off(() => const DMWOListView());
      return;
    }
    if (!await _confirmSubmission('Tool 2')) return;
    final success = await _patchSection(
      submit: 'tool2',
      fields: _toolTwoFields,
    );
    if (success) {
      Get.off(() => const DMWOListView());
    }
  }

  Future<bool> _confirmSubmission(String section) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Confirm submission'),
        content: Text(
          'After submitting $section, you cannot change its details. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    return confirmed == true;
  }

  Future<bool> _patchSection({
    required String submit,
    required Set<String> fields,
  }) async {
    if (isSubmitting) return false;
    if (isUploadingMedia) {
      _showMessage('Please wait', 'Media upload is still in progress.');
      return false;
    }

    final missingFields = _missingRequiredFields(submit);
    if (missingFields.isNotEmpty) {
      _showMessage(
        'Required fields',
        'Complete the required fields: ${missingFields.join(', ')}.',
      );
      return false;
    }

    final id = projectId.value;
    if (id.trim().isEmpty) {
      _showMessage(
        'Missing project ID',
        'Please reload the project and try again.',
      );
      return false;
    }

    try {
      isSubmitting = true;
      update();

      final payload = _buildSectionPayload(fields);
      final success = await repo.patchDMWOProjectDetails(
        id: id,
        submit: submit,
        payload: payload,
      );

      if (!success) {
        _showMessage(
          'Submission failed',
          'Unable to save ${_sectionTitle(submit)}. Please try again.',
        );
        return false;
      }

      _applyPayloadToLocalModel(payload);
      if (submit == 'tool1') projectDetails?.tool1Submitted = true;
      if (submit == 'tool2') projectDetails?.tool2Submitted = true;
      _showMessage('Success', '${_sectionTitle(submit)} saved successfully.');
      return true;
    } catch (error, stackTrace) {
      debugPrint('NIRD section PATCH failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage('Error', 'Unable to submit. ${error.toString()}');
      return false;
    } finally {
      isSubmitting = false;
      update();
    }
  }

  List<String> _missingRequiredFields(String submit) {
    final requiredFields = switch (submit) {
      'tool1' => const <(String, String)>[
        ('Sanctioned purpose', 'sanctionedPurpose'),
        ('Structure / service spaces usable', 'structureServiceSpaceUsable'),
        ('Electricity, water and sanitation available', 'electricityAvailable'),
        ('Required furniture / equipment usable', 'requiredFurniture'),
        ('Safe and barrier-free', 'safeBarrierFree'),
        ('Permanent bilingual PMJVK display board', 'permanentBilingual'),
        ('Encroachment / unauthorized use', 'enroachmentUnauthorizedUse'),
        ('Observed quality / condition of civil work', 'observedQuality'),
        ('Latitude', 'latitude'),
        ('Longitude', 'longitude'),
      ],
      'tool2' => const <(String, String)>[
        ('Current status', 'currentStatus'),
        ('Overall utilisation', 'overallUtilisation'),
      ],
      _ => const <(String, String)>[],
    };
    final missing = requiredFields
        .where((field) => _fieldValue(field.$2).trim().isEmpty)
        .map((field) => field.$1)
        .toList();

    if (submit == 'tool1') {
      for (final (label, answerKey, remarkKey) in <(String, String, String)>[
        ('Structure / service spaces usable', 'structureServiceSpaceUsable', 'structureServiceSpaceUsableRemarks'),
        ('Electricity, water and sanitation available', 'electricityAvailable', 'electricityAvailableRemarks'),
        ('Required furniture / equipment usable', 'requiredFurniture', 'requiredFurnitureRemarks'),
        ('Safe and barrier-free', 'safeBarrierFree', 'safeBarrierFreeRemarks'),
        ('Permanent bilingual PMJVK display board', 'permanentBilingual', 'permanentBilingualRemarks'),
      ]) {
        if (_fieldValue(answerKey).trim().toUpperCase() != 'YES' &&
            _fieldValue(remarkKey).trim().isEmpty) {
          missing.add('$label remarks');
        }
      }
      final encroachment = _fieldValue('enroachmentUnauthorizedUse').trim().toUpperCase();
      if ((encroachment == 'YES' || encroachment == 'PARTLY') &&
          _fieldValue('enroachmentUnauthorizedUseRemarks').trim().isEmpty) {
        missing.add('Encroachment / unauthorized use remarks');
      }
    }

    if (submit == 'tool2' && _fieldValue('gap').trim().toLowerCase() == 'others') {
      if (_fieldValue('specifyGaps').trim().isEmpty) missing.add('Specify Gaps');
      if (_fieldValue('gapRemarks').trim().isEmpty) missing.add('Remarks');
    }

    return missing;
  }

  String _fieldValue(String key) =>
      textControllers[key]?.text ?? answers[key] ?? '';

  void _showMessage(String title, String message) {
    Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM);
  }

  String _sectionTitle(String submit) {
    if (submit.isEmpty) return 'Asset Details';
    if (submit == 'tool1') return 'Tool 1';
    return 'Tool 2';
  }

  Map<String, dynamic> _buildSectionPayload(Set<String> fields) {
    final original = projectDetails?.toJson() ?? <String, dynamic>{};
    final payload = <String, dynamic>{};

    for (final key in fields) {
      dynamic value = original[key];
      if (textControllers.containsKey(key)) {
        value = textControllers[key]!.text;
      } else if (answers.containsKey(key)) {
        value = answers[key];
      }

      // Preserve the original JSON types for booleans and numeric fields.
      if (original[key] is bool &&
          value != null &&
          value.toString().isNotEmpty) {
        final normalized = value?.toString().toUpperCase();
        value = normalized == 'YES' || normalized == 'TRUE';
      } else if (original[key] is int) {
        value = int.tryParse(value?.toString() ?? '') ?? original[key];
      } else if (original[key] is double) {
        value = double.tryParse(value?.toString() ?? '') ?? original[key];
      }

      if (key == 'gapsArray') {
        value = _buildGapsArray(original['gapsArray']);
      }

      payload[key] = value;
    }

    return payload;
  }

  List<Map<String, dynamic>> _buildGapsArray(dynamic originalValue) {
    final originalList = originalValue is List ? originalValue : const [];
    final byKey = <String, Map<String, dynamic>>{};

    for (final item in originalList) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        final key = (map['key'] ?? map['gap'] ?? '').toString();
        if (key.isNotEmpty) byKey[key] = map;
      }
    }

    final result = <Map<String, dynamic>>[];
    for (final key in checkedGaps) {
      final item = Map<String, dynamic>.from(
        byKey[key] ?? <String, dynamic>{'gap': key, 'key': key, 'remark': ''},
      );
      final remarkController = textControllers['gap_$key'];
      if (remarkController != null) {
        item['remark'] = remarkController.text;
      }
      result.add(item);
    }
    return result;
  }

  void _applyPayloadToLocalModel(Map<String, dynamic> payload) {
    if (projectDetails == null) return;
    final merged = projectDetails!.toJson()..addAll(payload);
    projectDetails =
        DMWOQuestionResponseModel.fromJson({
          'statusCode': '200',
          'statusMessage': 'Updated',
          'data': merged,
        }).data;
  }

  static const Set<String> _assetDetailsFields = <String>{
    'interviewAgreedConsent',
    'quoteAnonymousConsent',
    'photoVideoTaken',
    'pmjvkProjectOrAssetId',
    'typeOfProjectOrAsset',
    'nameOfProjectOrAsset',
    'locationConfirmedInField',
    'locationDiffersValue',
    'implementingUserDepartmentOfficial',
    'implementingUserDepartmentOfficialConfirmed',
    'dateOfVisit',
    'timeOfVisit',
    'investigator',
    'investigatorConsent',
  };

  static const Set<String> _toolOneFields = <String>{
    'sanctionedPurpose',
    'responsibleDepartment',
    'locationSourceDocumentsChecked',
    'handoverDate',
    'operationalStatus',
    'structureServiceSpaceUsable',
    'structureServiceSpaceUsableRemarks',
    'structureServciceSpaceUsablePhotoPath',
    'electricityAvailable',
    'electricityAvailableRemarks',
    'electricityAvailablePhotoPath',
    'requiredFurniture',
    'requiredFurnitureRemarks',
    'requiredFurniturePhotoPath',
    'safeBarrierFree',
    'safeBarrierFreeRemarks',
    'safeBarrierFreePhotoPath',
    'permanentBilingual',
    'permanentBilingualRemarks',
    'permanentBilingualPhotoPath',
    'enroachmentUnauthorizedUse',
    'enroachmentUnauthorizedUseRemarks',
    'enroachmentUnauthorizedUsePhotoPath',
    'observedQuality',
    'observedQualityRemarks',
    'latitude',
    'longitude',
  };

  static const Set<String> _toolTwoFields = <String>{
    'currentStatus',
    'responseOrEvidence',
    'actualUseValue',
    'actualUseSource',
    'actualUsePhotoPath',
    'overallUtilisation',
    'gapsArray',
    'gap',
    'specifyGaps',
    'gapRemarks',
  };

  void previousStep() {
    if (currentStep > 0 && !isBusy) {
      currentStep--;
      update();
    }
  }

  @override
  void onClose() {
    for (final textController in textControllers.values) {
      textController.dispose();
    }
    super.onClose();
  }
}
