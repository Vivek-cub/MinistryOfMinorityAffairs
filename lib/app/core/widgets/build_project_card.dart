import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/custom_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/project_details_bottom_sheet.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/title_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/widgets.dart';
import 'package:ministry_of_minority_affairs/app/modules/projectList/data/model/unit_details.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/utils/helpers.dart';

class BuildProjectCard extends StatelessWidget {
  final UnitDetails project;
  final VoidCallback? onPressed;
  bool? isUrgent = false;
  bool? isShowingCalendar = false;
  bool? showFunctionalButton = false;
  bool? hideButton = false;
  String? thumbnail;
  BuildProjectCard({
    required this.project,
    required this.onPressed,
    required this.isUrgent,
    required this.isShowingCalendar,
    required this.showFunctionalButton,
    required this.thumbnail,
    required this.hideButton,
  });
  @override
  Widget build(BuildContext context) {
    return buildProjectCard(project, onPressed);
  }

  Widget buildProjectCard(UnitDetails project, VoidCallback? onPressed) {
    debugPrint("isShowingCalendar  ${isShowingCalendar.toString()}");
    final projectTitle =
        project.projectName ??
        project.unitProject?.projectName ??
        project.projectUniqueId ??
        project.unitCode ??
        "";
    Color statusColor;
    Color statusBgColor;

    switch (project.status) {
      case 'ACTIVE':
        statusColor = Colors.blue;
        statusBgColor = Colors.blue.withValues(alpha: 0.1);
        break;
      case 'Pending':
        statusColor = Colors.amber;
        statusBgColor = Colors.amber.withValues(alpha: 0.1);
        break;

      case 'In Progress':
        statusColor = Colors.orange;
        statusBgColor = Colors.orange.withValues(alpha: 0.1);
        break;
      case 'Assigned':
        statusColor = Colors.red;
        statusBgColor = Colors.red.withValues(alpha: 0.1);
        break;
      case 'Completed':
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
                  onTap: () => _showProjectDetails(project),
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
              _projectMediaPreview(project, thumbnail)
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
                        child: _mediaThumbnail(
                          _firstProjectImage(project, thumbnail),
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
              project.status != null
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
                      text: project.status ?? "",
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
                            // project.address ??
                            //project.unitProject?.blockTownName ??
                            // project.blockName ??
                            project.unitProject?.districtName ??
                            project.districtName ??
                            project.unitProject?.stateName ??
                            project.stateName ??
                            "No Address Found",
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),

              //  const SizedBox(width: AppDimensions.md),

              // Row(
              //   mainAxisSize: MainAxisSize.min,
              //   children: [
              //     Icon(
              //       Icons.access_time,
              //       size: 16,
              //       color: AppColors.textPrimary,
              //     ),
              //     const SizedBox(width: 4),
              //     CustomText(
              //       text: Helpers.formatDateMedium(
              //         project.createdAt ?? DateTime.now(),
              //       ),
              //       maxLines: 1,
              //     ),
              //   ],
              // ),
            ],
          ),

          // isShowingCalendar == true
          //     ? const SizedBox(height: AppDimensions.md)
          //     : SizedBox.shrink(),
          // isShowingCalendar == true
          //     ? Row(
          //       children: [Expanded(child: MilestoneProgress(progress: 40))],
          //     )
          //     : SizedBox.shrink(),
          const SizedBox(height: AppDimensions.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GradientButton(
                text:
                    isShowingCalendar == false
                        ? showFunctionalButton == false
                            ? "Update Current Status"
                            : "Update Functionality"
                        : "View Images",
                onPressed: onPressed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showProjectDetails(UnitDetails project) {
    Get.bottomSheet(
      ProjectDetailsBottomSheet(project: project),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

Widget _mediaThumbnail(String? image) =>
    image != null
        ? Image.network(
            Helpers().resolveImageUrl(image),
            fit: BoxFit.cover,
          )
        : const ColoredBox(
            color: Color(0xFFE8E8E8),
            child: Icon(Icons.play_circle_fill, color: Colors.black54),
          );

String? _firstProjectImage(UnitDetails project, String? fallback) {
  for (final attachment in project.imageAtt ?? const []) {
    if (attachment.attachmentType?.toLowerCase().trim() == 'image' &&
        (attachment.images?.trim().isNotEmpty ?? false)) {
      return attachment.images;
    }
  }
  if (project.imageAtt?.isNotEmpty ?? false) return null;
  return fallback?.trim().isNotEmpty == true ? fallback : null;
}

bool _projectMediaPreview(UnitDetails project, String? fallback) {
  if (_firstProjectImage(project, fallback) != null) return true;
  return project.imageAtt?.any((attachment) =>
          attachment.attachmentType?.toLowerCase().trim() == 'video' &&
          (attachment.images?.trim().isNotEmpty ?? false)) ??
      false;
}
