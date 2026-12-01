import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';

bool _isDMWOTextControllerReadOnly(TextEditingController fieldController) {
  if (!Get.isRegistered<DMWOQuestionController>()) return false;
  return Get.find<DMWOQuestionController>()
      .isTextControllerReadOnly(fieldController);
}

class DMWOAlignedRow extends StatelessWidget {
  const DMWOAlignedRow({
    super.key,
    required this.label,
    required this.child,
    this.helper,
    this.required = false,
    this.labelFlex = 4,
    this.contentFlex = 6,
  });

  final String label;
  final String? helper;
  final Widget child;
  final bool required;
  final int labelFlex;
  final int contentFlex;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        final labelWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.3,
                  color: Color(0xFF243447),
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(text: label),
                  if (required)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
            if (helper != null) ...[
              const SizedBox(height: 3),
              Text(
                helper!,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  color: Color(0xFF667085),
                ),
              ),
            ],
          ],
        );

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFCFE),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE8EEF5)),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget,
                    const SizedBox(height: 10),
                    SizedBox(width: double.infinity, child: child),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: labelFlex, child: labelWidget),
                    const SizedBox(width: 14),
                    Expanded(flex: contentFlex, child: child),
                  ],
                ),
        );
      },
    );
  }
}

class DMWOChoicePills extends StatelessWidget {
  const DMWOChoicePills({
    super.key,
    required this.controller,
    required this.answerKey,
    required this.options,
    this.optionValues,
    this.selectedColor = AppColors.newPrimary,
    this.spacing = 8,
  });

  final DMWOQuestionController controller;
  final String answerKey;
  final List<String> options;
  final Map<String, String>? optionValues;
  final Color selectedColor;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final selected = controller.answer(answerKey);
    final isReadOnly = controller.isFieldReadOnly(answerKey);
    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing,
      runSpacing: 8,
      children: options.map((option) {
        final value = optionValues?[option] ?? option;
        final active = selected == value;
        return InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: isReadOnly ? null : () => controller.setAnswer(answerKey, value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
            decoration: BoxDecoration(
              color: active ? selectedColor : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: active ? selectedColor : const Color(0xFFD8E2EC),
              ),
            ),
            child: Text(
              option,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : const Color(0xFF475467),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class DMWOAlignedTextInput extends StatelessWidget {
  const DMWOAlignedTextInput({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.enabled = true,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool enabled;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      readOnly: readOnly || _isDMWOTextControllerReadOnly(controller),
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 13, color: Color(0xFF344054)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF98A2B3)),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD8E2EC)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD8E2EC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.newPrimary, width: 1.3),
        ),
      ),
    );
  }
}

class DMWOPhotoEvidenceButton extends StatelessWidget {
  const DMWOPhotoEvidenceButton({
    super.key,
    required this.controller,
    required this.answerKey,
    this.label = 'Add photo evidence',
  });

  final DMWOQuestionController controller;
  final String answerKey;
  final String label;

  @override
  Widget build(BuildContext context) {
    final path = controller.answer(answerKey);
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 9,
        children: [
          OutlinedButton.icon(
            onPressed: controller.isFieldReadOnly(answerKey)
                ? null
                : () => controller.captureImage(answerKey),
            icon: const Icon(Icons.photo_camera_outlined, size: 16),
            label: Text(label, style: const TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.newPrimary,
              side: const BorderSide(
                color: Color(0xFF9DBBEA),
                style: BorderStyle.solid,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
          if (path.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                path.split('/').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: Color(0xFF667085)),
              ),
            ),
        ],
      ),
    );
  }
}
