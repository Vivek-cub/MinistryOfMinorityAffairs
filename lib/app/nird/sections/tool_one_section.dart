import 'package:flutter/material.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_form_widgets.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_source_documents_field.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_aligned_widgets.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/media_path_preview.dart';

class ToolOneSection extends StatelessWidget {
  const ToolOneSection({super.key, required this.controller});
  final NirdQuestionController controller;

  @override
  Widget build(BuildContext context) {
    return NirdFormScroll(
      children: [
        NirdSectionHeading(
          title: 'Tool 1 – Asset Status & Physical Verification',
          subtitle: 'Verify the asset against portal records and capture geo-tagged evidence',
          icon: Icons.fact_check_outlined,
          color: AppColors.newPrimary,
        ),
        NirdFormCard(
          title: 'Asset Status',
          icon: Icons.assignment_turned_in_outlined,
          child: Column(
            children: [
              NirdAlignedRow(
                label: 'Sanctioned purpose',
                required: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdAlignedTextInput(
                      controller: controller.text('sanctionedPurpose'),
                      hint: 'Official record',
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Matches sanctioned purpose',
                      style: TextStyle(fontSize: 12, color: Color(0xFF475467)),
                    ),
                    const SizedBox(height: 7),
                    NirdChoicePills(
                      controller: controller,
                      answerKey: 'matchesSanctionedPurpose',
                      options: const ['Yes', 'Partly', 'No'],
                      optionValues: const {'Yes': 'YES', 'Partly': 'PARTLY', 'No': 'NO'},
                    ),
                    const SizedBox(height: 9),
                    NirdSourceDocumentsField(
                      controller: controller,
                      answerKey: 'sanctionedPurposeSourceDocumentsChecked',
                      options: const ['Sanction'],
                    ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Responsible Department',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdAlignedTextInput(
                      controller: controller.text('responsibleDepartmentOfficialRecord'),
                      hint: 'Official record',
                    ),
                    const SizedBox(height: 9),
                    NirdAlignedTextInput(
                      controller: controller.text('responsibleDepartmentconfirmedDepartmentOfficialRecord'),
                      hint: 'Confirmed department',
                    ),
                    const SizedBox(height: 9),
                    NirdSourceDocumentsField(
                      controller: controller,
                      answerKey: 'responsibleDepartmentStatusSourceDocumentsChecked',
                      options: const ['Handover'],
                    ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Completion and handover date',
                helper: 'Official record: Completed',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdAlignedTextInput(
                      controller: controller.text('completeHandoverOfficialRecord'),
                      hint: 'Official record',
                    ),
                    const SizedBox(height: 9),
                    NirdAlignedTextInput(
                      controller: controller.text('completionHandoverDateFieldConfirmation'),
                      hint: 'Completed it by December 2026',
                    ),
                    const SizedBox(height: 9),
                    const Padding(
                      padding: EdgeInsets.only(left: 1, bottom: 5),
                      child: Text(
                        'Date',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475467)),
                      ),
                    ),
                    NirdAlignedTextInput(
                      controller: controller.text('completeHandoverCompletionDate'),
                      hint: 'dd/mm/yyyy',
                      keyboardType: TextInputType.datetime,
                    ),
                    const SizedBox(height: 9),
                    NirdSourceDocumentsField(
                      controller: controller,
                      answerKey: 'completionHandoverDateSourceDocumentsChecked',
                      options: const ['Completion', 'Handover', 'UC'],
                    ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Operational / Functional status',
                helper: 'Actual functionality captured only in Tool 2',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdAlignedTextInput(
                      controller: controller.text('operationalFunctionalOfficialRecord'),
                      hint: 'Official record',
                    ),
                    const SizedBox(height: 9),
                    NirdSourceDocumentsField(
                      controller: controller,
                      answerKey: 'operationalFunctionalStatusSourceDocumentsChecked',
                      options: const ['NIGRANI'],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        NirdFormCard(
          title: 'Physical Verification',
          icon: Icons.checklist_outlined,
          child: Column(
            children: [
              _PhysicalQuestion(
                title: 'Asset exists and matches portal details',
                answerKey: 'assetExistsAndMatchesPortalDetails',
                remarkKey: 'assetExistsAndMatchesPortalDetailsRemark',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Handover',
                answerKey: 'handover',
                remarkKey: 'handoverRamark',
                photoKey: 'handoverEvidenceFilePath',
                controller: controller,
                required: true,
                photoLabel: 'Attach handover evidence',
              ),
              _PhysicalQuestion(
                title: 'Completed for sanctioned purpose',
                answerKey: 'completedForSanctionedPurpose',
                remarkKey: 'completedForSanctionedPurposeRemark',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Structure / service spaces usable',
                answerKey: 'structureServiceSpacesUsable',
                remarkKey: 'structureServiceSpacesUsableRemark',
                photoKey: 'structureServiceSpacesUsablePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Electricity, water and sanitation available',
                answerKey: 'electricityWaterSanitationAvailable',
                remarkKey: 'electricityWaterSanitationAvailableRemark',
                photoKey: 'electricityWaterSanitationAvailablePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Required furniture / equipment usable (if applicable)',
                answerKey: 'requiredFurniture',
                remarkKey: 'requiredFurnitureRemark',
                photoKey: 'requiredFurniturePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Safe and barrier-free, where applicable',
                answerKey: 'safeBarrierFreeApplicable',
                remarkKey: 'safeBarrierFreeApplicableRemark',
                photoKey: 'safeBarrierFreeApplicablePhotoPath',
                controller: controller,
                required: true,
              ),
              _PhysicalQuestion(
                title: 'Permanent bilingual PMJVK display board displayed',
                answerKey: 'permanentBilingualBoard',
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
              NirdAlignedRow(
                label: 'Observed quality / condition of civil work',
                required: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NirdChoicePills(
                      controller: controller,
                      answerKey: 'observedQuality',
                      options: const ['High', 'Moderate', 'Low'],
                      optionValues: const {'High': 'HIGH', 'Moderate': 'MODERATE', 'Low': 'LOW'},
                    ),
                    const SizedBox(height: 9),
                    NirdAlignedTextInput(
                      controller: controller.text('observedQualityMajorVisibleDefect'),
                      hint: 'Major visible defect (if any)',
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        NirdFormCard(
          title: 'Geo-Visual Record',
          icon: Icons.photo_camera_outlined,
          child: Column(
            children: [
              NirdAlignedRow(
                label: 'Coordinates',
                required: true,
                helper: 'Captured by device with timestamp',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Latitude', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 5),
                          NirdAlignedTextInput(
                            controller: controller.text('geoCoordinatesLat'),
                            hint: 'Latitude',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Longitude', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 5),
                          NirdAlignedTextInput(
                            controller: controller.text('geoCoordinatesLng'),
                            hint: 'Longitude',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (controller.answer('geoCoordinatesLat').trim().isEmpty ||
                        controller.answer('geoCoordinatesLng').trim().isEmpty)
                      OutlinedButton.icon(
                        onPressed: controller.captureCurrentLocation,
                        icon: const Icon(Icons.my_location, size: 16),
                        label: const Text('Capture location'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.newPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                        ),
                      ),
                  ],
                ),
              ),
              NirdAlignedRow(
                label: 'Photographs',
                helper: 'Each image geotagged and linked to the relevant question',
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final itemWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _PhotoCard(title: 'Exterior', answerKey: 'photographExteriorPath', controller: controller, width: itemWidth),
                        _PhotoCard(title: 'Signage', answerKey: 'photographSignagePath', controller: controller, width: itemWidth),
                        _PhotoCard(title: 'Functional area', answerKey: 'photographFunctionalAreaPath', controller: controller, width: itemWidth),
                        _PhotoCard(title: 'Utilities / equipment', answerKey: 'photographUtilitiesPath', controller: controller, width: itemWidth),
                      ],
                    );
                  },
                ),
              ),
              if (controller.answer('photoVideoTaken').toUpperCase() == 'CONSENT')
              NirdAlignedRow(
                label: 'Short video',
                helper: 'Up to 2 minutes — only where configured and subject to consent',
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Builder(
                    builder: (context) {
                      final path = controller.answer('shortVideoPath').trim();
                      if (path.isNotEmpty) {
                        return MediaPathPreview(path: path, forceVideo: true);
                      }
                      return OutlinedButton.icon(
                        onPressed: controller.isFieldReadOnly('shortVideoPath')
                            ? null
                            : controller.captureVideo,
                        icon: const Icon(Icons.videocam_outlined, size: 16),
                        label: const Text('Add video'),
                      );
                    },
                  ),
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
  final NirdQuestionController controller;
  final bool required;
  final String photoLabel;

  @override
  Widget build(BuildContext context) {
    return NirdAlignedRow(
      label: title,
      required: required,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NirdChoicePills(
            controller: controller,
            answerKey: answerKey,
            options: const ['Yes', 'Partly', 'No'],
            optionValues: const {'Yes': 'YES', 'Partly': 'PARTLY', 'No': 'NO'},
          ),
          const SizedBox(height: 9),
          NirdAlignedTextInput(
            controller: controller.text(remarkKey),
            hint: _remarkHint(),
            maxLines: 2,
          ),
          if (photoKey != null) ...[
            const SizedBox(height: 9),
            NirdPhotoEvidenceButton(
              controller: controller,
              answerKey: photoKey!,
              label: photoLabel,
            ),
          ],
        ],
      ),
    );
  }

  String _remarkHint() {
    final value = controller.answer(answerKey).trim().toUpperCase();
    final required = answerKey == 'enroachmentUnauthorizedUse'
        ? value == 'YES' || value == 'PARTLY'
        : value.isNotEmpty && value != 'YES';
    return required ? 'Remarks (required)' : 'Remarks (optional)';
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
  final NirdQuestionController controller;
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
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
            NirdPhotoEvidenceButton(
              controller: controller,
              answerKey: answerKey,
              label: 'Add photo',
            ),
            if (path.isNotEmpty)
              const SizedBox(height: 3),
          ],
        ),
      ),
    );
  }
}
