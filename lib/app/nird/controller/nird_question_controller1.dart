import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class NirdQuestionController extends GetxController
    with SnackBarMixin, PopupMixin {
  NirdQuestionController(this.authService);

  final AuthService authService;
  final currentStep = 0.obs;
  final interviewAgreed = true.obs;
  final anonymousQuote = true.obs;
  final mediaConsent = 'Consent'.obs;
  final locationConfirmed = true.obs;
  final officialConfirmed = false.obs;
  final answers = <String, String>{}.obs;
  final Map<String, TextEditingController> answerFields = {};

  final assetId = TextEditingController(text: 'BRHE20180412');
  final assetType = TextEditingController(text: 'Health Centre');
  final assetName = TextEditingController(
    text: 'Primary Health Centre building with staff quarters',
  );
  final official = TextEditingController();
  final visitDate = TextEditingController(text: '23 Nov 2026');
  final visitTime = TextEditingController(text: '01:20 PM');
  final investigator = TextEditingController(text: 'nirdpr');

  static const steps = ['Asset Details', 'Tool 1', 'Tool 2'];

  void setAnswer(String key, String value) => answers[key] = value;

  String? answer(String key) => answers[key];

  TextEditingController answerField(String key) =>
      answerFields.putIfAbsent(key, () => TextEditingController());

  void nextStep() {
    if (currentStep.value < steps.length - 1) currentStep.value++;
  }

  void previousStep() {
    if (currentStep.value > 0) currentStep.value--;
  }

  void clearDraft() {
    interviewAgreed.value = false;
    anonymousQuote.value = false;
    mediaConsent.value = '';
    locationConfirmed.value = false;
    officialConfirmed.value = false;
    official.clear();
    answers.clear();
    for (final field in answerFields.values) {
      field.clear();
    }
  }

  void submit() {
    Get.snackbar('Submitted', 'Field verification responses are ready.');
  }

  @override
  void onClose() {
    assetId.dispose();
    assetType.dispose();
    assetName.dispose();
    official.dispose();
    visitDate.dispose();
    visitTime.dispose();
    investigator.dispose();
    for (final field in answerFields.values) {
      field.dispose();
    }
    super.onClose();
  }
}
