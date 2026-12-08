import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';

bool _isControllerReadOnly(TextEditingController fieldController) {
  // The field's controller is obtained from controller.text(apiFieldKey).
  // Resolve the API key through the registered NIRD controller.
  if (Get.isRegistered<NirdQuestionController>()) {
    return Get.find<NirdQuestionController>().isTextControllerReadOnly(
      fieldController,
    );
  }
  return false;
}

// -----------------------------------------------------------------------------
// REUSABLE FORM WIDGETS
// -----------------------------------------------------------------------------

class NirdFormScroll extends StatelessWidget {
  const NirdFormScroll({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class NirdSectionHeading extends StatelessWidget {
  const NirdSectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.color = AppColors.newPrimary,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.newPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NirdFormCard extends StatelessWidget {
  const NirdFormCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.accent = AppColors.newPrimary,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EDF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 29,
                width: 29,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class NirdReadOnlyField extends StatelessWidget {
  const NirdReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7F9),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFFE8EDF2)),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF344054),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NirdTextField extends StatelessWidget {
  const NirdTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            readOnly: _isControllerReadOnly(controller),
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(fontSize: 12, color: Color(0xFF344054)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF98A2B3),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Color(0xFFE0E6ED)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(
                  color: AppColors.newPrimary,
                  width: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NirdChoiceField extends StatelessWidget {
  const NirdChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.controller,
    required this.answerKey,
    this.multiSelect = false,
    this.optionValues,
  });

  final String label;
  final List<String> options;
  final NirdQuestionController controller;
  final String answerKey;
  final bool multiSelect;
  final Map<String, String>? optionValues;

  @override
  Widget build(BuildContext context) {
    final selected = controller.answer(answerKey);
    final isReadOnly = controller.isFieldReadOnly(answerKey);
    final selectedValues =
        selected.isEmpty ? <String>[] : selected.split(multiSelect ? '|' : ',');

    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 9,
            children:
                options.map((option) {
                  final storedValue = optionValues?[option] ?? option;
                  final isSelected = selectedValues.contains(storedValue);
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap:
                        isReadOnly
                            ? null
                            : () {
                              if (multiSelect) {
                                final values = [...selectedValues];
                                isSelected
                                    ? values.remove(storedValue)
                                    : values.add(storedValue);
                                controller.setAnswer(
                                  answerKey,
                                  values.join('|'),
                                );
                              } else {
                                controller.setAnswer(answerKey, storedValue);
                              }
                            },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? AppColors.newPrimary
                                : const Color(0xFFF7F9FB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.newPrimary
                                  : const Color(0xFFDDE4EB),
                        ),
                      ),
                      child: Text(
                        option,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color:
                              isSelected
                                  ? Colors.white
                                  : const Color(0xFF475467),
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}

class NirdPhysicalQuestion extends StatelessWidget {
  const NirdPhysicalQuestion({
    super.key,
    required this.question,
    required this.answerKey,
    required this.remarkController,
    required this.controller,
    this.options = const ['Yes', 'Partly', 'No'],
    this.remarkHint = 'Brief remark',
    this.showEvidence = true,
    this.onEvidence,
  });

  final String question;
  final String answerKey;
  final TextEditingController remarkController;
  final NirdQuestionController controller;
  final List<String> options;
  final String remarkHint;
  final bool showEvidence;
  final VoidCallback? onEvidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEF1F4))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 9),
          NirdChoiceField(
            label: 'Select response',
            options: options,
            controller: controller,
            answerKey: answerKey,
          ),
          NirdTextField(
            controller: remarkController,
            label: 'Remark',
            hint: remarkHint,
            maxLines: 2,
          ),
          if (showEvidence)
            Align(
              alignment: Alignment.centerLeft,
              child: NirdSmallAction(
                label: 'Add photo evidence',
                icon: Icons.add_a_photo_outlined,
                onTap: onEvidence ?? () {},
              ),
            ),
        ],
      ),
    );
  }
}

class NirdUploadTile extends StatelessWidget {
  const NirdUploadTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon = Icons.add_a_photo_outlined,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: const Color(0xFFDCE5EC)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.newPrimary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.newPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.add, size: 17, color: AppColors.newPrimary),
          ],
        ),
      ),
    );
  }
}

class NirdSmallAction extends StatelessWidget {
  const NirdSmallAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 10)),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.newPrimary,
        side: const BorderSide(color: Color(0xFFD6E0E8)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class NirdGapItem extends StatelessWidget {
  const NirdGapItem({
    super.key,
    required this.title,
    required this.checked,
    required this.onChanged,
    required this.actionController,
    this.specifyController,
  });

  final String title;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final TextEditingController actionController;
  final TextEditingController? specifyController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 25,
                height: 28,
                child: Checkbox(
                  value: checked,
                  activeColor: AppColors.newSecondary,
                  onChanged: (value) => onChanged(value ?? false),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (checked && specifyController != null) ...[
            TextField(
              controller: specifyController,
              style: const TextStyle(fontSize: 11),
              decoration: const InputDecoration(hintText: 'Specify gaps (required)'),
            ),
            const SizedBox(height: 6),
          ],
          if (checked || specifyController == null) TextField(
            controller: actionController,
            style: const TextStyle(fontSize: 11),
            decoration: InputDecoration(
              hintText: specifyController != null
                  ? 'Remarks (required)'
                  : 'Remarks (optional)',
              hintStyle: const TextStyle(
                fontSize: 10,
                color: Color(0xFF98A2B3),
              ),
              isDense: true,
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE1E7ED)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE1E7ED)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.newSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
