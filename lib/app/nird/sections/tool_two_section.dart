import 'package:flutter/material.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_form_widgets.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_aligned_widgets.dart';

class ToolTwoSection extends StatelessWidget {
  const ToolTwoSection({super.key, required this.controller});
  final NirdQuestionController controller;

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
    return NirdFormScroll(
      children: [
        NirdSectionHeading(
          title: 'Tool 2 – Functionality, Utilisation & Gaps',
          subtitle: 'Is the asset working and used for its purpose? Record utilisation and gaps',
          icon: Icons.analytics_outlined,
          color: AppColors.newSecondary,
        ),
        NirdFormCard(
          title: 'Functionality',
          icon: Icons.settings_outlined,
          accent: AppColors.newSecondary,
          child: Column(
            children: [
              NirdAlignedRow(
                label: 'Current status',
                required: true,
                child: NirdChoicePills(
                  controller: controller,
                  answerKey: 'functionalityCurrentStatus',
                  options: const ['Fully functional', 'Partly functional', 'Non-functional'],
                  optionValues: const {
                    'Fully functional': 'FULL',
                    'Partly functional': 'PARTIAL',
                    'Non-functional': 'NON_FUNCTIONAL',
                  },
                  selectedColor: AppColors.newSecondary,
                ),
              ),
              NirdAlignedRow(
                label: 'Response / evidence',
                child: NirdAlignedTextInput(
                  controller: controller.text('functionalityCurrentStatusResponseOrEvidence'),
                  hint: 'Response / evidence',
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
        NirdFormCard(
          title: 'Utilisation',
          icon: Icons.trending_up_outlined,
          accent: AppColors.newSecondary,
          child: Column(
            children: [
              NirdAlignedRow(
                label: 'Actual use: footfall / enrolment / attendance / occupancy / transactions',
                helper: 'Evidence: Photo of asset / document',
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: NirdAlignedTextInput(
                            controller: controller.text('actualUseValue'),
                            hint: 'Value / finding',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: NirdAlignedTextInput(
                            controller: controller.text('actualUseSource'),
                            hint: 'Source / period',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    NirdPhotoEvidenceButton(
                      controller: controller,
                      answerKey: 'actualUseEvidencePhotoPath',
                      label: 'Add evidence',
                    ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Frequency and continuity of use',
                helper: 'Evidence: Photo of asset / service record (periodic)',
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: NirdAlignedTextInput(
                            controller: controller.text('frequencyUseValue'),
                            hint: 'Value / finding',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: NirdAlignedTextInput(
                            controller: controller.text('frequencyUseSource'),
                            hint: 'Source / period',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    NirdPhotoEvidenceButton(
                      controller: controller,
                      answerKey: 'frequenceUseEvidencePhotoPath',
                      label: 'Add evidence',
                    ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Utilisation against capacity',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdChoicePills(
                      controller: controller,
                      answerKey: 'utiliazationAgainstCapacity',
                      options: const ['Yes', 'No'],
                      optionValues: const {'Yes': 'YES', 'No': 'NO'},
                      selectedColor: AppColors.newSecondary,
                    ),
                    const SizedBox(height: 9),
                    NirdAlignedTextInput(
                      controller: controller.text('utilizationAgainstCapacitySource'),
                      hint: 'Source / period',
                    ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Overall utilisation',
                required: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdChoicePills(
                      controller: controller,
                      answerKey: 'overallUtilization',
                      options: const ['High', 'Moderate', 'Low', 'Very Low', 'None'],
                      optionValues: const {
                        'High': 'HIGH',
                        'Moderate': 'MODERATE',
                        'Low': 'LOW',
                        'Very Low': 'VERY_LOW',
                        'None': 'NONE',
                      },
                      selectedColor: AppColors.newSecondary,
                    ),
                    const SizedBox(height: 9),
                    NirdAlignedTextInput(
                      controller: controller.text('overallUtilizationRemarks'),
                      hint: _overallUtilizationRemarkHint(),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        NirdFormCard(
          title: 'Gaps',
          icon: Icons.warning_amber_rounded,
          accent: AppColors.newSecondary,
          child: Column(
            children: gaps.map((gap) {
              final key = _gapKey(gap);
              return NirdGapItem(
                title: gap,
                checked: controller.checkedGaps.contains(key) ||
                    controller.checkedGaps.contains(gap),
                onChanged: (value) => controller.toggleGap(key, value),
                actionController: controller.text('gap_$key'),
                specifyController: key == 'other'
                    ? controller.text('gap_other_specify')
                    : null,
              );
            }).toList(),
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

  String _overallUtilizationRemarkHint() {
    final value = controller.answer('overallUtilization').trim().toUpperCase();
    return value == 'HIGH' || value == 'MODERATE'
        ? 'Remarks (optional)'
        : 'Remarks (required)';
  }
}
