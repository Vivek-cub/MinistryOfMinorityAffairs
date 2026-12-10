import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/custom_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/title_text.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/data/model/dmwolist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/utils/helpers.dart';

class DMWOProjectCard extends StatelessWidget {
  final DMWOProjectModel project;
  final VoidCallback? onPressed;
  final bool? isUrgent;
  final bool? isShowingCalendar;
  final bool? showFunctionalButton;
  final bool? hideButton;
  final String? thumbnail;
  const DMWOProjectCard({
    super.key,
    required this.project,
    required this.onPressed,
    this.isUrgent = false,
    this.isShowingCalendar = false,
    this.showFunctionalButton = false,
    this.thumbnail,
    this.hideButton = false,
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
    final verificationStatus =
        project.dmwoAssetVerificationStatus?.trim().toUpperCase() ?? '';
    final isDraft = verificationStatus == 'DRAFT';
    final isSubmitted = verificationStatus == 'SUBMITTED';
    final actionLabel =
        isDraft
            ? 'Continue'
            : isSubmitted
            ? 'Completed'
            : 'Inspect';
    final gradientColors =
        isDraft
            ? const [Color(0xFFFFA726), Color(0xFFEF6C00)]
            : isSubmitted
            ? const [Color(0xFF43A047), Color(0xFF087F23)]
            : const [Color(0xFF42A5F5), Color(0xFF1565C0)];
    final statusColor = gradientColors.last;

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
                  onTap: onPressed,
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
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(
                  text:
                      verificationStatus.isEmpty
                          ? 'PENDING'
                          : verificationStatus,
                  color: statusColor,
                ),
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
            children: [_actionButton(actionLabel, gradientColors, onPressed)],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
    String label,
    List<Color> colors,
    VoidCallback? onPressed,
  ) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: colors,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: colors.last.withValues(alpha: 0.28),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
