import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_form_widgets.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_aligned_widgets.dart';

class ToolTwoSection extends StatelessWidget {
  const ToolTwoSection({super.key, required this.controller});
  final DMWOQuestionController controller;

  static const gaps = [
    'Staff',
    'Furniture / Equipment',
    'Maintenance',
    'Awareness',
    'Accessibility',
    'Coordination / record discrepancy',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return DMWOFormScroll(
      children: [
        DMWOSectionHeading(
          title: 'Tool 2 – Functionality, Utilisation & Gaps',
          subtitle: 'Is the asset working and used for its purpose? Record utilisation and gaps',
          icon: Icons.analytics_outlined,
          color: AppColors.newSecondary,
        ),
        DMWOFormCard(
          title: 'Functionality',
          icon: Icons.settings_outlined,
          accent: AppColors.newSecondary,
          child: Column(
            children: [
              DMWOAlignedRow(
                label: 'Current status',
                required: true,
                child: DMWOChoicePills(
                  controller: controller,
                  answerKey: 'currentStatus',
                  options: const ['Fully functional', 'Partly functional', 'Non-functional'],
                  optionValues: const {
                    'Fully functional': 'FULL',
                    'Partly functional': 'PARTIAL',
                    'Non-functional': 'NON_FUNCTIONAL',
                  },
                  selectedColor: AppColors.newSecondary,
                ),
              ),
              DMWOAlignedRow(
                label: 'Response / evidence',
                child: DMWOAlignedTextInput(
                  controller: controller.text('responseOrEvidence'),
                  hint: 'Response / evidence',
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
        DMWOFormCard(
          title: 'Utilisation',
          icon: Icons.trending_up_outlined,
          accent: AppColors.newSecondary,
          child: Column(
            children: [
              DMWOAlignedRow(
                label: 'Actual use: footfall / enrolment / attendance / occupancy / transactions',
                helper: 'Evidence: Photo of asset / document',
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DMWOAlignedTextInput(
                            controller: controller.text('actualUseValue'),
                            hint: 'Value / finding',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DMWOAlignedTextInput(
                            controller: controller.text('actualUseSource'),
                            hint: 'Source / period',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DMWOPhotoEvidenceButton(
                      controller: controller,
                      answerKey: 'actualUsePhotoPath',
                      label: 'Add evidence',
                    ),
                  ],
                ),
              ),
              DMWOAlignedRow(
                label: 'Overall utilisation',
                required: true,
                child: DMWOChoicePills(
                  controller: controller,
                  answerKey: 'overallUtilisation',
                  options: const ['Yes', 'No'],
                  optionValues: const {'Yes': 'YES', 'No': 'NO'},
                  selectedColor: AppColors.newSecondary,
                ),
              ),
            ],
          ),
        ),
        DMWOFormCard(
          title: 'Gaps',
          icon: Icons.warning_amber_rounded,
          accent: AppColors.newSecondary,
          child: Column(
            children: gaps.map((gap) {
              final key = _gapKey(gap);
              return DMWOGapItem(
                title: gap,
                checked: controller.checkedGaps.contains(key) ||
                    controller.checkedGaps.contains(gap),
                onChanged: (value) => controller.toggleGap(key, value),
                actionController: controller.text('gap_$key'),
              );
            }).toList(),
          ),
        ),
        DMWOFormCard(
          title: 'Other Gaps',
          icon: Icons.edit_note_outlined,
          accent: AppColors.newSecondary,
          child: GetBuilder<DMWOQuestionController>(
            builder: (controller) {
              final hasOtherGap = controller.answer('gap').trim().toLowerCase() == 'others';
              return Column(
                children: [
                  DMWOAlignedRow(
                    label: 'Gap',
                    child: DMWOChoicePills(
                      controller: controller,
                      answerKey: 'gap',
                      options: const ['Staff', 'Furniture / Equipment', 'Maintenance', 'Awareness', 'Accessibility', 'Coordination / record discrepancy', 'Others'],
                    ),
                  ),
                  if (hasOtherGap) ...[
                    DMWOAlignedRow(
                      label: 'Specify Gaps',
                      required: true,
                      child: DMWOAlignedTextInput(
                        controller: controller.text('specifyGaps'),
                        hint: 'Specify Gaps',
                      ),
                    ),
                    DMWOAlignedRow(
                      label: 'Remarks',
                      required: true,
                      child: DMWOAlignedTextInput(
                        controller: controller.text('gapRemarks'),
                        hint: 'Remarks (required)',
                        maxLines: 2,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  String _gapKey(String label) {
    switch (label) {
      case 'Furniture / Equipment':
        return 'furniture';
      case 'Coordination / record discrepancy':
        return 'coordination';
      default:
        return label.toLowerCase();
    }
  }
}
