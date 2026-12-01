import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/custom_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/title_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/widgets.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/data/model/dmwolist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/view/dmwo_details_bottom_sheet.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/utils/helpers.dart';

class DMWOProjectCard extends StatelessWidget {
  final DMWOProjectModel project;
  final VoidCallback? onPressed;
  bool? isUrgent = false;
  bool? isShowingCalendar = false;
  bool? showFunctionalButton = false;
  bool? hideButton = false;
  String? thumbnail;
  DMWOProjectCard({
    required this.project,
    required this.onPressed,
    this.isUrgent,
    this.isShowingCalendar,
    this.showFunctionalButton,
    this.thumbnail,
    this.hideButton,
  });
  @override
  Widget build(BuildContext context) {
    return buildDMWOProjectCard(project, onPressed);
  }

  Widget buildDMWOProjectCard(
    DMWOProjectModel project,
    VoidCallback? onPressed,
  ) {
    final projectTitle = project.titleOrProjectName ?? "";
    Color statusColor;
    Color statusBgColor;

    statusColor = Colors.green;
    statusBgColor = Colors.green.withValues(alpha: 0.1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isUrgent == false ? AppColors.textHint : AppColors.error,
        ),
        boxShadow: [
          BoxShadow(
            color:
                isUrgent == false
                    ? Colors.black.withValues(alpha: 0.2)
                    : Colors.red.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color:
                isUrgent == false
                    ? Colors.black.withValues(alpha: 0.2)
                    : Colors.red.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                flex: 5,
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () => _showDMWOProjectDetails(project),
                  child: TitleText(
                    text: projectTitle,
                    fontWeight: FontWeight.bold,
                    maxLines: 2,
                    color:
                        isUrgent == false
                            ? AppColors.textPrimary
                            : AppColors.error,
                  ),
                ),
              ),
              thumbnail != "" && thumbnail != null
                  ? InkWell(
                    onTap: () {
                      Get.toNamed(
                        AppRoutes.seeImageList,
                        arguments: {"unitDetails": project},
                      );
                    },
                    child: SizedBox(
                      height: 30,
                      width: 50,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          child: Image.network(
                            Helpers().resolveImageUrl(thumbnail ?? ""),
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  )
                  : SizedBox.shrink(),
            ],
          ),

          // const SizedBox(height: AppDimensions.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              project.unitCode != null
                  ? Expanded(
                    child: CustomText(
                      text: "${project.unitCode}",
                      fontWeight: FontWeight.w500,
                    ),
                  )
                  : SizedBox.shrink(),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(text: "completed", color: statusColor),
              ),
            ],
          ),
          // const SizedBox(height: AppDimensions.md),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: CustomText(
                        text:
                            project.unitDistrict ??
                            project.unitState ??
                            "No Address Found",
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GradientButton(text: "Questionaire", onPressed: onPressed),
            ],
          ),
        ],
      ),
    );
  }

  void _showDMWOProjectDetails(DMWOProjectModel project) {
    Get.bottomSheet(
      DMWODetailsBottomSheet(project: project),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
