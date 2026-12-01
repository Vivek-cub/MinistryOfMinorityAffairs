import 'package:flutter/material.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';

class DMWOSourceDocumentsField extends StatelessWidget {
  const DMWOSourceDocumentsField({
    super.key,
    required this.controller,
    required this.answerKey,
    required this.options,
    this.label = 'Source documents checked',
  });

  final DMWOQuestionController controller;
  final String answerKey;
  final List<String> options;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isReadOnly = controller.isFieldReadOnly(answerKey);
    final selected = controller.answer(answerKey)
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet();

    final chips = Wrap(
      alignment: WrapAlignment.start,
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final active = selected.contains(option);
        return InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: isReadOnly ? null : () {
            final updated = Set<String>.from(selected);
            if (active) {
              updated.remove(option);
            } else {
              updated.add(option);
            }
            controller.setAnswer(answerKey, updated.join(','));
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: active ? AppColors.newPrimary.withValues(alpha: .08) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: active ? AppColors.newPrimary : const Color(0xFFD8E2EC),
              ),
            ),
            child: Text(
              option,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.newPrimary : const Color(0xFF475467),
              ),
            ),
          ),
        );
      }).toList(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        return compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF475467))),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: chips),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    flex: 0,
                    child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF475467))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: chips),
                ],
              );
      },
    );
  }
}
