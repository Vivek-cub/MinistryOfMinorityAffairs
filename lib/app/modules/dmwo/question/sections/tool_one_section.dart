import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_form_widgets.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_aligned_widgets.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_source_documents_field.dart';

class ToolOneSection extends StatelessWidget {
  const ToolOneSection({super.key, required this.controller});
  final DMWOQuestionController controller;

  @override
  Widget build(BuildContext context) {
    return DMWOFormScroll(
      children: [
        DMWOSectionHeading(
          title: 'Tool 1 – Asset Status & Physical Verification',
          subtitle:
              'Verify the asset against portal records and capture geo-tagged evidence',
          icon: Icons.fact_check_outlined,
          color: AppColors.newPrimary,
        ),
        DMWOFormCard(
          title: 'Asset Status',
          icon: Icons.assignment_turned_in_outlined,
          child: Column(
            children: [
              DMWOAlignedRow(
                label: 'Sanctioned purpose',
                required: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DMWOAlignedTextInput(
                      controller: controller.text('sanctionedPurpose'),
                      hint: 'Official record',
                    ),
                  ],
                ),
              ),
              DMWOAlignedRow(
                label: 'Responsible Department (official record)',
                helper: 'Official record',
                child: DMWOAlignedTextInput(
                  controller: controller.text('responsibleDepartment'),
                  hint: 'Official record',
                ),
              ),
              DMWOAlignedRow(
                label: 'Location / geo-coordinates',
                helper: 'Actual coordinates captured in Geo-visual Record',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DMWOSourceDocumentsField(
                      controller: controller,
                      answerKey: 'locationSourceDocumentsChecked',
                      options: const ['Portal'],
                    ),
                  ],
                ),
              ),
              DMWOAlignedRow(
                label: 'Handover Date',
                helper: 'Official record: Completed',
                child: DMWOAlignedTextInput(
                  controller: controller.text('handoverDate'),
                  hint: 'Document / field confirmation',
                  readOnly: true,
                ),
              ),
              DMWOAlignedRow(
                label: 'Operational / Functional status',
                child: DMWOChoicePills(
                  controller: controller,
                  answerKey: 'operationalStatus',
                  options: const ['Yes', 'No'],
                  optionValues: const {'Yes': 'YES', 'No': 'NO'},
                ),
              ),
            ],
          ),
        ),
        DMWOFormCard(
          title: 'Physical Verification',
          icon: Icons.checklist_outlined,
          child: Column(
            children: [
              _PhysicalQuestion(
                title: 'Structure / service spaces usable',
                answerKey: 'structureServiceSpaceUsable',
                remarkKey: 'structureServiceSpaceUsableRemarks',
                photoKey: 'structureServciceSpaceUsablePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Electricity, water and sanitation available',
                answerKey: 'electricityAvailable',
                remarkKey: 'electricityAvailableRemarks',
                photoKey: 'electricityAvailablePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Required furniture / equipment usable (if applicable)',
                answerKey: 'requiredFurniture',
                remarkKey: 'requiredFurnitureRemarks',
                photoKey: 'requiredFurniturePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Safe and barrier-free, where applicable',
                answerKey: 'safeBarrierFree',
                remarkKey: 'safeBarrierFreeRemarks',
                photoKey: 'safeBarrierFreePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Permanent bilingual PMJVK display board displayed',
                answerKey: 'permanentBilingual',
                remarkKey: 'permanentBilingualRemarks',
                photoKey: 'permanentBilingualPhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Encroachment / unauthorized use',
                answerKey: 'enroachmentUnauthorizedUse',
                remarkKey: 'enroachmentUnauthorizedUseRemarks',
                photoKey: 'enroachmentUnauthorizedUsePhotoPath',
                controller: controller,
                required: true,
              ),
              DMWOAlignedRow(
                label: 'Observed quality / condition of civil work',
                required: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DMWOChoicePills(
                      controller: controller,
                      answerKey: 'observedQuality',
                      options: const ['High', 'Moderate', 'Low'],
                      optionValues: const {
                        'High': 'HIGH',
                        'Moderate': 'MODERATE',
                        'Low': 'LOW',
                      },
                    ),
                    const SizedBox(height: 9),
                    DMWOAlignedTextInput(
                      controller: controller.text('observedQualityRemarks'),
                      hint: 'Major visible defect (if any)',
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        DMWOFormCard(
          title: 'Geo-Visual Record',
          icon: Icons.photo_camera_outlined,
          child: Column(
            children: [
              DMWOAlignedRow(
                label: 'Capture Location',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!controller.hasApiLocationCoordinates) ...[
                      OutlinedButton.icon(
                        onPressed: controller.captureCurrentLocation,
                        icon: const Icon(Icons.my_location, size: 16),
                        label: const Text('Capture location'),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text('Latitude: ${controller.answer('latitude')}'),
                    Text('Longitude: ${controller.answer('longitude')}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhysicalQuestion extends StatelessWidget {
  const _PhysicalQuestion({
    required this.title,
    required this.answerKey,
    required this.remarkKey,
    required this.controller,
    this.photoKey,
    this.required = false,
    this.photoLabel = 'Add photo evidence',
  });

  final String title;
  final String answerKey;
  final String remarkKey;
  final String? photoKey;
  final DMWOQuestionController controller;
  final bool required;
  final String photoLabel;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DMWOQuestionController>(
      builder: (controller) {
        final selected = controller.answer(answerKey).trim().toUpperCase();
        final remarksRequired =
            answerKey == 'enroachmentUnauthorizedUse'
                ? selected == 'YES' || selected == 'PARTLY'
                : selected != 'YES';
        return DMWOAlignedRow(
          label: title,
          required: required,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DMWOChoicePills(
                controller: controller,
                answerKey: answerKey,
                options: const ['Yes', 'Partly', 'No'],
                optionValues: const {
                  'Yes': 'YES',
                  'Partly': 'PARTLY',
                  'No': 'NO',
                },
              ),
              const SizedBox(height: 9),
              DMWOAlignedTextInput(
                controller: controller.text(remarkKey),
                hint:
                    remarksRequired
                        ? 'Remarks (required)'
                        : 'Remarks (optional)',
                maxLines: 2,
              ),
              if (photoKey != null) ...[
                const SizedBox(height: 9),
                DMWOPhotoEvidenceButton(
                  controller: controller,
                  answerKey: photoKey!,
                  label: photoLabel,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.title,
    required this.answerKey,
    required this.controller,
    required this.width,
  });

  final String title;
  final String answerKey;
  final DMWOQuestionController controller;
  final double width;

  @override
  Widget build(BuildContext context) {
    final path = controller.answer(answerKey);
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFCFE),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE3EAF2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 7),
            DMWOPhotoEvidenceButton(
              controller: controller,
              answerKey: answerKey,
              label: 'Add photo',
            ),
            if (path.isNotEmpty) const SizedBox(height: 3),
          ],
        ),
      ),
    );
  }
}
