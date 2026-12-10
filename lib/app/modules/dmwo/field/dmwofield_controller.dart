import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_repository.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_view.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_image_utils.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/services/audio_recorder_service.dart';

class DmwoFieldController extends GetxController {
  DmwoFieldController(this.repository);
  final DmwoFieldRepository repository;
  final form = DmwoField(unitId: _argumentUnitId());
  final currentIndex = 0.obs;
  final busy = false.obs;
  final loading = true.obs;
  final recording = false.obs;
  final recordingElapsedSeconds = 0.obs;
  final errors = <String, String>{}.obs;
  final fields = <DmwoFieldQuestion>[].obs;
  final ImagePicker _picker = ImagePicker();
  final AudioRecorderService _audio = AudioRecorderService();
  final Map<String, TextEditingController> _text = {};
  String? _audioPath;
  Timer? _recordingTimer;

  static const _facilityQuestionIds = {
    'electricity',
    'water',
    'sanitation',
    'furnitureEquipment',
    'accessibility',
    'safety',
    'signage',
    'inaugurated',
  };

  static String? _argumentUnitId() {
    final args = Get.arguments;
    if (args is Map) return (args['id'] ?? args['unitId'])?.toString();
    return args?.toString();
  }

  bool get isReadOnly =>
      Get.arguments is Map && Get.arguments['readOnly'] == true;

  List<DmwoFieldQuestion> get mainQuestions =>
      fields.where((f) => f.questionType == 'YES_NO').toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  List<DmwoFieldQuestion> get applicableQuestions => mainQuestions;
  int get total => applicableQuestions.length;
  DmwoFieldQuestion get question =>
      applicableQuestions[currentIndex.value.clamp(
        0,
        applicableQuestions.length - 1,
      )];
  String get questionText => question.questionText;
  double get progress => total == 0 ? 0 : (currentIndex.value + 1) / total;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    if (form.unitId == null || form.unitId!.isEmpty) {
      loading.value = false;
      Get.snackbar('Unable to load', 'Project ID was not provided.');
      return;
    }
    try {
      final result = await repository.getQuestions(form.unitId!);
      fields.assignAll(result);
      for (final f in result) {
        final answer = _normalizeApiAnswer(f.answer);
        if (answer != null) {
          final value = answer.toString();
          final isLocalMedia =
              (f.questionType == 'IMAGE' || f.questionType == 'AUDIO') &&
              isLocalDmwoImagePath(value);
          if (!isLocalMedia || await dmwoImageFile(value).exists()) {
            form.setAnswer(f.questionId, value);
            final textController = _text[f.questionId];
            if (textController != null) {
              textController.value = TextEditingValue(
                text: value,
                selection: TextSelection.collapsed(offset: value.length),
              );
            }
          }
        }
      }
    } catch (e) {
      Get.snackbar('Unable to load', e.toString());
    } finally {
      loading.value = false;
      update();
    }
  }

  Object? _normalizeApiAnswer(Object? answer) {
    if (answer is String) return answer.trim();
    if (answer is! Map) return answer;
    for (final key in const [
      'answer',
      'answerValue',
      'value',
      'response',
      'path',
      'url',
      'filePath',
      'fileUrl',
      'imageUrl',
      'audioUrl',
    ]) {
      final value = answer[key];
      if (value != null && value.toString().isNotEmpty) {
        return _normalizeApiAnswer(value);
      }
    }
    return null;
  }

  bool matches(DmwoFieldQuestion field) {
    final isFacilityBranch =
        _facilityQuestionIds.contains(field.questionId) ||
        field.visibleWhen.any(
          (condition) => _facilityQuestionIds.contains(condition.key),
        );
    return field.visibleWhen
        .where((condition) {
          // The form asks every facility question; only the Yes/No answer to each
          // facility question controls its own evidence and remarks fields.
          return !(isFacilityBranch && condition.key == 'functional');
        })
        .every(
          (condition) =>
              (form.answer(condition.key) ?? '').toUpperCase() ==
              condition.value.toUpperCase(),
        );
  }

  List<DmwoFieldQuestion> get supportingFields {
    if (total == 0) return [];
    final key = question.questionId;
    return fields.where((f) {
        if (f.questionType == 'YES_NO') return false;
        if (f.visibleWhen.isEmpty) return false;
        return isRelatedTo(f, key) && matches(f);
      }).toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  bool isRelatedTo(DmwoFieldQuestion field, String questionId) {
    if (field.visibleWhen.isEmpty) return false;
    final controllingConditions =
        field.visibleWhen
            .where((condition) => condition.key != 'functional')
            .toList();
    final controllingQuestionId =
        controllingConditions.isEmpty
            ? field.visibleWhen.last.key
            : controllingConditions.last.key;
    return controllingQuestionId == questionId;
  }

  List<DmwoFieldQuestion> get officerFields =>
      fields
          .where(
            (field) =>
                field.visibleWhen.isEmpty &&
                (field.questionType == 'IMAGE' ||
                    field.questionType == 'AUDIO'),
          )
          .toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

  List<DmwoFieldQuestion> get answeredRelatedFields {
    final questionId = question.questionId;
    return fields.where((field) {
        return field.questionType != 'YES_NO' &&
            isRelatedTo(field, questionId) &&
            form.answers.containsKey(field.questionId);
      }).toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  TextEditingController text(String key) => _text.putIfAbsent(
    key,
    () => TextEditingController(text: form.answer(key) ?? ''),
  );
  void updateAnswer(String key, Object? value) {
    if (isReadOnly) return;
    form.setAnswer(key, value);
    for (final field in fields) {
      if (field.visibleWhen.isNotEmpty && !matches(field)) {
        form.setAnswer(field.questionId, null);
        _text[field.questionId]?.clear();
      }
    }
    errors.remove(key);
    update();
  }

  String? _error(DmwoFieldQuestion field) {
    if (!field.isMandatory) return null;
    final value = form.answer(field.questionId);
    if (value == null || value.trim().isEmpty) return 'This field is required.';
    return null;
  }

  bool validateCurrent() {
    errors.clear();
    final visible = <DmwoFieldQuestion>[question, ...supportingFields];
    for (final f in visible) {
      final message = _error(f);
      if (message != null) errors[f.questionId] = message;
    }
    update();
    return errors.isEmpty;
  }

  bool validateAll() {
    errors.clear();
    for (final f in fields.where((field) {
      if (!matches(field)) return false;
      if (_facilityQuestionIds.contains(field.questionId) &&
          form.answer('functional')?.toUpperCase() == 'NO') {
        return false;
      }
      return true;
    })) {
      final message = _error(f);
      if (message != null) errors[f.questionId] = message;
    }
    update();
    return errors.isEmpty;
  }

  Future<void> next() async {
    if (isReadOnly) return;
    if (!validateCurrent()) return;
    if (busy.value) return;
    final saved = await _saveDraft();
    if (!saved) return;
    if (currentIndex.value < applicableQuestions.length - 1) {
      currentIndex.value++;
    } else {
      Get.to(() => DmwoFieldOfficerPage(controller: this));
    }
    update();
  }

  Future<void> continueToReview() async {
    if (isReadOnly) return;
    if (recording.value) await _finishRecording();
    errors.clear();
    for (final field in officerFields) {
      final message = _error(field);
      if (message != null) errors[field.questionId] = message;
    }
    if (errors.isNotEmpty) {
      update();
      Get.snackbar('Required', 'Complete the required site record fields.');
      return;
    }
    final officerAnswers =
        officerFields
            .where((field) => (form.answer(field.questionId) ?? '').isNotEmpty)
            .toList();
    if (officerAnswers.isNotEmpty) {
      if (busy.value) return;
      busy.value = true;
      update();
      try {
        for (final officerAnswer in officerAnswers) {
          await repository.uploadOfficerFieldsToDraft(
            form,
            officerFields: [officerAnswer],
          );
        }
      } catch (error) {
        Get.snackbar('Draft save failed', error.toString());
        return;
      } finally {
        busy.value = false;
        update();
      }
    }
    Get.to(() => DmwoFieldReviewPage(controller: this));
  }

  Future<bool> _saveDraft() async {
    if (isReadOnly) return false;
    busy.value = true;
    update();
    try {
      await repository.uploadtoDraft(
        form,
        question: question,
        relatedQuestions: answeredRelatedFields,
      );
      return true;
    } catch (e) {
      Get.snackbar('Draft save failed', e.toString());
      return false;
    } finally {
      busy.value = false;
      update();
    }
  }

  void previous() {
    if (currentIndex.value > 0) currentIndex.value--;
    errors.clear();
    update();
  }

  Future<void> takePhoto(String field) async {
    if (isReadOnly || busy.value) return;
    final photo =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 80) ??
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (photo == null) return;
    await _uploadCapturedMedia(field, photo.path, 'Image upload failed');
  }

  Future<void> pickFile(String field) async {
    if (isReadOnly) return;
    final result = await openFile();
    if (result != null) updateAnswer(field, result.path);
  }

  Future<void> toggleRecording() async {
    if (isReadOnly) return;
    if (recording.value) {
      await _finishRecording();
    } else {
      if (busy.value) return;
      recordingElapsedSeconds.value = 0;
      _audioPath = await _audio.startRecording();
      recording.value = _audioPath != null;
      if (recording.value) {
        _recordingTimer?.cancel();
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          final nextSecond = recordingElapsedSeconds.value + 1;
          recordingElapsedSeconds.value = nextSecond.clamp(0, 60).toInt();
          update();
          if (nextSecond >= 60) {
            timer.cancel();
            unawaited(_finishRecording());
          }
        });
      }
    }
    update();
  }

  Future<void> _finishRecording() async {
    if (!recording.value) return;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    recording.value = false;
    final localPath = _audioPath;
    _audioPath = null;
    await _audio.stopRecording();
    final audioFields = fields.where((f) => f.questionType == 'AUDIO');
    final audioField = audioFields.isEmpty ? null : audioFields.first;
    if (localPath != null && audioField != null) {
      await _uploadCapturedMedia(
        audioField.questionId,
        localPath,
        'Audio upload failed',
      );
    }
    update();
  }

  String get recordingTimerLabel {
    final seconds = recordingElapsedSeconds.value;
    return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _uploadCapturedMedia(
    String questionId,
    String localPath,
    String failureTitle,
  ) async {
    if (isReadOnly) return;
    busy.value = true;
    update();
    try {
      final serverPath = await repository.upload(File(localPath));
      updateAnswer(questionId, serverPath);
      final localFile = File(localPath);
      if (await localFile.exists()) await localFile.delete();
      if (_audioPath == localPath) _audioPath = null;
    } catch (error) {
      Get.snackbar(failureTitle, error.toString());
    } finally {
      busy.value = false;
      update();
    }
  }

  Future<void> submit({required bool declarationConfirmed}) async {
    if (isReadOnly) return;
    if (!validateAll()) {
      Get.snackbar(
        'Required',
        'Complete the required fields before submitting.',
      );
      return;
    }
    if (busy.value) return;
    busy.value = true;
    update();
    try {
      form.declarationConfirmed = declarationConfirmed;
      await repository.submit(form);
      Get.offAllNamed(AppRoutes.stateDashboard);
      Get.snackbar('Submitted', 'Questionnaire submitted successfully.');
    } catch (e) {
      Get.snackbar('Submission failed', e.toString());
    } finally {
      busy.value = false;
      if (!isClosed) update();
    }
  }

  Future<void> removeAnswer(String questionId) async {
    if (isReadOnly) return;
    final path = form.answer(questionId);
    final question = fields.where((field) => field.questionId == questionId);
    if (question.isNotEmpty &&
        question.first.questionType == 'AUDIO' &&
        path != null &&
        !path.startsWith('http://') &&
        !path.startsWith('https://')) {
      final file = File(path);
      if (await file.exists()) await file.delete();
      if (_audioPath == path) _audioPath = null;
    }
    updateAnswer(questionId, null);
  }

  Future<File> audioFileForPlayback(String source) async {
    if (!isLocalDmwoImagePath(source)) {
      return repository.downloadAudio(source);
    }
    final file = dmwoImageFile(source);
    if (!await file.exists())
      throw Exception('The voice note file is missing.');
    return file;
  }

  @override
  void onClose() {
    _recordingTimer?.cancel();
    for (final item in _text.values) {
      item.dispose();
    }
    _audio.dispose();
    super.onClose();
  }
}
