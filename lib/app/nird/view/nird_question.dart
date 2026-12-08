import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/nird/data/repo/nird_question_repo_impl.dart';
import 'package:ministry_of_minority_affairs/app/nird/sections/asset_details_section.dart';
import 'package:ministry_of_minority_affairs/app/nird/sections/tool_one_section.dart';
import 'package:ministry_of_minority_affairs/app/nird/sections/tool_two_section.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_navigation_widgets.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class NirdQuestion extends StatefulWidget {
  const NirdQuestion({super.key});

  @override
  State<NirdQuestion> createState() => _NirdQuestionState();
}

class _NirdQuestionState extends State<NirdQuestion> {
  late final NirdQuestionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      NirdQuestionController(
        Get.find<AuthService>(),
        NirdQuestionRepoImpl(Get.find<ApiService>()),
      ),
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<NirdQuestionController>()) {
      Get.delete<NirdQuestionController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NirdQuestionController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF4F7FA),
          appBar: AppBar(
            backgroundColor: AppColors.newPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'NIRDPR Field Verification',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NirdProjectHeader(controller: controller),
                    NirdStepIndicator(currentStep: controller.currentStep),
                    if (controller.currentStep == 0)
                      AssetDetailsSection(controller: controller)
                    else if (controller.currentStep == 1)
                      IgnorePointer(
                        ignoring: controller.projectDetails?.tool1Submitted == true,
                        child: ToolOneSection(controller: controller),
                      )
                    else
                      IgnorePointer(
                        ignoring: controller.projectDetails?.tool2Submitted == true,
                        child: ToolTwoSection(controller: controller),
                      ),
                    NirdBottomNavigation(
                      currentStep: controller.currentStep,
                      onPrevious: controller.previousStep,
                      onNext:
                          controller.currentStep == 0
                              ? controller.submitAssetDetailsAndNext
                              : controller.submitToolOneAndNext,
                      onSubmit: controller.submitToolTwo,
                      isLoading: controller.isSubmitting,
                    ),
                  ],
                ),
              ),
              if (controller.isLoadingDetails)
                Container(
                  color: Colors.black.withValues(alpha: 0.12),
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      },
    );
  }
}
