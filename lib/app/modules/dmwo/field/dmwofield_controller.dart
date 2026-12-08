import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_repository.dart';
import 'package:ministry_of_minority_affairs/app/services/audio_recorder_service.dart';

class DmwoFieldController extends GetxController {
  DmwoFieldController(this.repository);
  final DmwoFieldRepository repository;
  final form = DmwoField(unitId: _argumentUnitId());
  final currentIndex = 0.obs;
  final busy = false.obs;
  final recording = false.obs;
  final ImagePicker _picker = ImagePicker();
  final AudioRecorderService _audio = AudioRecorderService();
  String? _audioPath;
  final Map<String, TextEditingController> _text = {};
  static String? _argumentUnitId() {
    final args = Get.arguments;
    if (args is Map) return (args['id'] ?? args['unitId'])?.toString();
    return args?.toString();
  }

  List<DmwoFieldQuestion> get visibleQuestions => <DmwoFieldQuestion>[
    ...dmwoFieldQuestions.take(4),
    if (form.answer('q3') == 'Yes') ...dmwoFieldQuestions.skip(4).take(8),
    ...dmwoFieldQuestions.skip(12),
  ];
  DmwoFieldQuestion get question =>
      visibleQuestions[currentIndex.value
          .clamp(0, visibleQuestions.length - 1)
          .toInt()];
  double get progress => (currentIndex.value + 1) / visibleQuestions.length;
  TextEditingController text(String key) => _text.putIfAbsent(
    key,
    () => TextEditingController(text: form.answer(key) ?? ''),
  );
  void updateAnswer(String key, Object? value) {
    form.setAnswer(key, value);
    update();
  }

  bool validateCurrent() {
    final key = question.key;
    final yes = form.answer(key) == 'Yes';
    final needsEvidence = yes || key == 'q13' || key == 'q14' || key == 'q15';
    if (form.answer(key) == null) return false;
    final evidenceRequired =
        key == 'q1' ||
        key.startsWith('q1') ||
        (int.parse(key.substring(1)) >= 5 &&
            int.parse(key.substring(1)) <= 12) ||
        const {'q13', 'q14', 'q15'}.contains(key);
    if (yes &&
        needsEvidence &&
        evidenceRequired &&
        (form.answer('${key}Evidence') ?? '').isEmpty)
      return false;
    if (!yes && (form.answer('${key}Remarks') ?? '').trim().isEmpty)
      return false;
    if (key == 'q1' && yes && (form.answer('q1Date') ?? '').isEmpty)
      return false;
    if (key == 'q12' && yes && (form.answer('q12Date') ?? '').isEmpty)
      return false;
    return true;
  }

  void next() {
    if (!validateCurrent()) {
      Get.snackbar('Required', 'Complete the required fields to continue.');
      return;
    }
    if (currentIndex.value < visibleQuestions.length - 1) currentIndex.value++;
    update();
  }

  void previous() {
    if (currentIndex.value > 0) currentIndex.value--;
    update();
  }

  Future<void> takePhoto(String field) async {
    final photo =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 80) ??
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (photo == null) return;
    busy.value = true;
    update();
    try {
      form.setAnswer(field, await repository.upload(File(photo.path)));
    } catch (e) {
      Get.snackbar('Upload failed', e.toString());
    } finally {
      busy.value = false;
      update();
    }
  }

  Future<void> toggleRecording() async {
    if (recording.value) {
      await _audio.stopRecording();
      recording.value = false;
      form.setAnswer('dmwoAudio', _audioPath);
    } else {
      final path = await _audio.startRecording();
      if (path != null) {
        _audioPath = path;
        recording.value = true;
      }
    }
    update();
  }

  Future<void> submit() async {
    if (form.answer('confirmation') != 'true') {
      Get.snackbar('Required', 'Confirm the declaration before submitting.');
      return;
    }
    if ((form.answer('assetPhoto') ?? '').isEmpty ||
        (form.answer('dmwoAudio') ?? '').isEmpty) {
      Get.snackbar('Required', 'Add the asset photograph and DMWO voice note.');
      return;
    }
    if (busy.value) return;
    busy.value = true;
    update();
    try {
      if (_audioPath != null)
        form.setAnswer('dmwoAudio', await repository.upload(File(_audioPath!)));
      await repository.submit(form);
      Get.back(result: true);
      Get.snackbar('Submitted', 'Questionnaire submitted successfully.');
    } catch (e) {
      Get.snackbar('Submission failed', e.toString());
    } finally {
      busy.value = false;
      update();
    }
  }

  @override
  void onClose() {
    for (final item in _text.values) {
      item.dispose();
    }
    _audio.dispose();
    super.onClose();
  }
}
