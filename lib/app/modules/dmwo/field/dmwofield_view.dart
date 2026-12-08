import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_controller.dart';

class DmwoFieldView extends GetView<DmwoFieldController> {
  const DmwoFieldView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('DMWO Field Questionnaire')),
    body: Obx(() {
      final review =
          controller.currentIndex.value >= controller.visibleQuestions.length;
      final total = controller.visibleQuestions.length;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review
                      ? 'Review and submit'
                      : 'Question ${controller.currentIndex.value + 1} of $total',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value:
                      review ? 1 : (controller.currentIndex.value + 1) / total,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: review ? _review(context) : _question(context),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (controller.currentIndex.value > 0)
                    OutlinedButton(
                      onPressed: controller.previous,
                      child: const Text('Previous'),
                    ),
                  const Spacer(),
                  if (!review)
                    FilledButton(
                      onPressed: controller.next,
                      child: Text(
                        controller.currentIndex.value == total - 1
                            ? 'Review'
                            : 'Next',
                      ),
                    )
                  else
                    FilledButton(
                      onPressed:
                          controller.busy.value ? null : controller.submit,
                      child: Text(
                        controller.busy.value ? 'Submitting…' : 'Submit',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }),
  );

  Widget _question(BuildContext context) {
    final q = controller.question;
    final key = q.key;
    final answer = controller.form.answer(key);
    final yes = answer == 'Yes';
    final no = answer == 'No';
    final responseKey = '${key}Evidence';
    final remarksKey = '${key}Remarks';
    final needsEvidence = yes || const {'q13', 'q14', 'q15'}.contains(key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(q.text, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 18),
        const Text('Select one *'),
        Wrap(
          spacing: 12,
          children: ['Yes', 'No']
              .map(
            (v) => ChoiceChip(
                  label: Text(v),
                  selected: answer == v,
                  onSelected: (_) => controller.updateAnswer(key, v),
                ),
          ).toList(),
        ),
        if (yes && q.evidenceLabel != null) ...[
          const SizedBox(height: 22),
          _evidence(
            context,
            responseKey,
            '${q.evidenceLabel}${<String>{'q1', 'q12'}.contains(key) ? ' *' : ''}',
          ),
        ],
        if (no) ...[
          const SizedBox(height: 22),
          _input(remarksKey, 'Remarks *', maxLines: 4),
        ],
        if (yes && (key == 'q1' || key == 'q12')) ...[
          const SizedBox(height: 14),
          _date(
            key == 'q1' ? 'q1Date' : 'q12Date',
            key == 'q1' ? 'Handover date *' : 'Inauguration date *',
          ),
        ],
        if (no && key == 'q12') ...[
          const SizedBox(height: 14),
          _date(
            'q12TentativeDate',
            'Tentative date of inauguration (optional)',
          ),
        ],
        if (yes && needsEvidence && key != 'q12' && key != 'q1')
          const SizedBox(height: 2),
      ],
    );
  }

  Widget _evidence(BuildContext context, String key, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed:
            controller.busy.value ? null : () => controller.takePhoto(key),
        icon: const Icon(Icons.add_a_photo),
        label: Text(controller.busy.value ? 'Uploading…' : 'Capture or upload'),
      ),
      if ((controller.form.answer(key) ?? '').isNotEmpty)
        Text(
          'Evidence attached',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
    ],
  );

  Widget _input(String key, String label, {int maxLines = 1}) => TextField(
    controller: controller.text(key),
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    onChanged: (v) => controller.updateAnswer(key, v),
  );

  Widget _date(String key, String label) => Builder(
    builder:
        (context) => InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              initialDate: DateTime.now(),
            );
            if (date != null)
              controller.updateAnswer(
                key,
                '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
              );
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
            child: Text(controller.form.answer(key) ?? 'Select date'),
          ),
        ),
  );

  Widget _review(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Site record', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      _evidence(context, 'assetPhoto', 'Asset photograph *'),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: controller.toggleRecording,
        icon: Icon(controller.recording.value ? Icons.stop : Icons.mic),
        label: Text(
          controller.recording.value
              ? 'Stop voice note'
              : 'Record DMWO voice note',
        ),
      ),
      if ((controller.form.answer('dmwoAudio') ?? '').isNotEmpty)
        const Text('Voice note recorded'),
      const Divider(height: 28),
      const Text(
        'I have verified the site findings and recorded the action taken or required on all deficiencies.',
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: controller.form.answer('confirmation') == 'true',
        title: const Text('I agree and confirm the declaration above *'),
        onChanged:
            (v) => controller.updateAnswer(
              'confirmation',
              v == true ? 'true' : 'false',
            ),
      ),
    ],
  );
}
