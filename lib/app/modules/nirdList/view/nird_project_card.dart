import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/custom_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/title_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/widgets.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdlist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/view/nird_details_bottom_sheet.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/utils/helpers.dart';

class NirdProjectCard extends StatelessWidget {
  final NirdData project;
  final VoidCallback? onPressed;
  bool? isUrgent = false;
  bool? isShowingCalendar = false;
  bool? showFunctionalButton = false;
  bool? hideButton = false;
  String? thumbnail;
  NirdProjectCard({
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
    return buildNirdProjectCard(project, onPressed);
  }

  Widget buildNirdProjectCard(NirdData project, VoidCallback? onPressed) {
    final projectTitle = project.project?.projectName ?? "";
    final responseStatus = project.nirdprResponse?.status?.trim().toLowerCase();
    final buttonText =
        responseStatus == 'in draft'
            ? 'Continue'
            : responseStatus == 'completed'
                ? 'Completed'
                : 'Inspect';
    final buttonGradientColors =
        responseStatus == 'in draft'
            ? [const Color(0xFFFF6A00), const Color(0xFFFF3D2E)]
            : responseStatus == 'completed'
                ? [const Color(0xFF00A878), const Color(0xFF36C275)]
                : [const Color(0xFF3568E8), const Color(0xFF6A5AE0)];
    Color statusColor;
    Color statusBgColor;

    switch (project.nigraniCurrentStatus) {
      case 'ACTIVE':
      case 'active':
        statusColor = Colors.blue;
        statusBgColor = Colors.blue.withValues(alpha: 0.1);
        break;
      case 'Pending':
      case 'pending':
        statusColor = Colors.amber;
        statusBgColor = Colors.amber.withValues(alpha: 0.1);
        break;

      case 'In Progress':
      case 'in progress':
        statusColor = Colors.orange;
        statusBgColor = Colors.orange.withValues(alpha: 0.1);
        break;
      case 'Assigned':
      case 'assigned':
        statusColor = Colors.red;
        statusBgColor = Colors.red.withValues(alpha: 0.1);
        break;
      case 'Completed':
      case 'completed':
        statusColor = Colors.green;
        statusBgColor = Colors.green.withValues(alpha: 0.1);
        break;
      default:
        statusColor = Colors.grey;
        statusBgColor = Colors.grey.withValues(alpha: 0.1);
    }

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
                  onTap: () => _showNirdProjectDetails(project),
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
              project.nigraniCurrentStatus != null
                  ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: CustomText(
                      text: project.nigraniCurrentStatus ?? "",
                      color: statusColor,
                    ),
                  )
                  : SizedBox.shrink(),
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
                            project.district?.name ??
                            project.project?.state?.name ??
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
              GradientButton(
                text: buttonText,
                onPressed: onPressed,
                gradientColors: buttonGradientColors,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showNirdProjectDetails(NirdData project) {
    Get.bottomSheet(
      NirdDetailsBottomSheet(project: project),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
