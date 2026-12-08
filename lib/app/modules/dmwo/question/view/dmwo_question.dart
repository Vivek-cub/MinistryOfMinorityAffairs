import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/repo/dmwo_question_repo_impl.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/sections/tool_one_section.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/sections/tool_two_section.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_navigation_widgets.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class DMWOQuestion extends StatefulWidget {
  const DMWOQuestion({super.key});

  @override
  State<DMWOQuestion> createState() => _DMWOQuestionState();
}

class _DMWOQuestionState extends State<DMWOQuestion> {
  late final DMWOQuestionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      DMWOQuestionController(
        Get.find<AuthService>(),
        DMWOQuestionRepoImpl(Get.find<ApiService>()),
      ),
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<DMWOQuestionController>()) {
      Get.delete<DMWOQuestionController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DMWOQuestionController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF4F7FA),
          appBar: AppBar(
            backgroundColor: AppColors.newPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Field Verification',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DMWOProjectHeader(controller: controller),
                    DMWOStepIndicator(currentStep: controller.currentStep),
                    if (controller.currentStep == 0)
                      IgnorePointer(
                        ignoring: controller.projectDetails?.tool1Submitted == true,
                        child: ToolOneSection(controller: controller),
                      )
                    else
                      IgnorePointer(
                        ignoring: controller.projectDetails?.tool2Submitted == true,
                        child: ToolTwoSection(controller: controller),
                      ),
                    DMWOBottomNavigation(
                      currentStep: controller.currentStep,
                      onPrevious: controller.previousStep,
                      onNext: controller.submitToolOneAndNext,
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
              if (controller.isUploadingMedia || controller.isFetchingLocation)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.35),
                    child: Center(
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                controller.isFetchingLocation
                                    ? 'Fetching location…'
                                    : 'Uploading media…',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
