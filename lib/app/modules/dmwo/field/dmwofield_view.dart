import 'dart:io';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_image_utils.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_model.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

Image _remoteDmwoImage(
  String source, {
  required double height,
  required double width,
}) {
  final token = Get.find<AuthService>().getToken;
  return Image.network(
    dmwoImageUrl(source),
    headers: {
      'X-Client': 'mobile',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    },
    height: height,
    width: width,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => const Text('Image unavailable'),
  );
}

bool _isMaintenanceEvidenceField(DmwoFieldQuestion field) {
  final label = field.questionText.toLowerCase();
  return field.questionType == 'FILE' &&
      label.contains('maintenance') &&
      (label.contains('record') || label.contains('evidence'));
}

class DmwoFieldView extends GetView<DmwoFieldController> {
  const DmwoFieldView({super.key});
  @override
  Widget build(BuildContext context) => GetBuilder<DmwoFieldController>(
    builder:
        (_) =>
            controller.isReadOnly
                ? DmwoFieldReviewPage(controller: controller, readOnly: true)
                : Scaffold(
                  appBar: AppBar(
                    title: const Text('PMJVK Asset Field Verification Form'),
                  ),
                  body: Obx(() {
                    if (controller.loading.value)
                      return const Center(child: CircularProgressIndicator());
                    if (controller.total == 0)
                      return const Center(
                        child: Text('Questionnaire questions are unavailable.'),
                      );
                    final finalQuestion =
                        controller.currentIndex.value ==
                        controller.applicableQuestions.length - 1;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Question ${controller.currentIndex.value + 1} of ${controller.total}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 10),
                              LinearProgressIndicator(
                                value: controller.progress,
                                minHeight: 7,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: _question(context),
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
                                if (finalQuestion)
                                  FilledButton(
                                    onPressed:
                                        controller.busy.value
                                            ? null
                                            : controller.next,
                                    child: Text(
                                      controller.busy.value
                                          ? 'Saving draft…'
                                          : 'Next',
                                    ),
                                  )
                                else
                                  FilledButton(
                                    onPressed:
                                        controller.busy.value
                                            ? null
                                            : controller.next,
                                    child: Text(
                                      controller.busy.value
                                          ? 'Saving draft…'
                                          : 'Next',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
  );

  Widget _question(BuildContext context) {
    final q = controller.question;
    final answer = (controller.form.answer(q.questionId) ?? '').toUpperCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (controller.mainQuestions.indexOf(q) == 4)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '1A. Facility Checks',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        if (controller.mainQuestions.indexOf(q) == 12)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '2. Service Delivery and Utilisation',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        Text(
          controller.questionText,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 18),
        const Text('Select one'),
        Wrap(
          spacing: 12,
          children:
              q.options.map((option) {
                final value = option.optionValue ?? '';
                return ChoiceChip(
                  label: Text(value),
                  selected: answer == value.toUpperCase(),
                  onSelected:
                      (_) => controller.updateAnswer(q.questionId, value),
                );
              }).toList(),
        ),
        _fieldError(context, q),
        ...controller.supportingFields.map(
          (field) => Padding(
            padding: const EdgeInsets.only(top: 20),
            child: _supportingField(context, field),
          ),
        ),
      ],
    );
  }

  Widget _supportingField(BuildContext context, DmwoFieldQuestion field) {
    final key = field.questionId;
    final value = controller.form.answer(key);
    final error = controller.errors[key];
    Widget input;
    switch (field.questionType) {
      case 'TEXT':
        input = TextField(
          controller: controller.text(key),
          maxLength: field.maxLength,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: field.questionText,
            border: const OutlineInputBorder(),
            errorText: error,
          ),
          onChanged: (v) => controller.updateAnswer(key, v),
        );
      case 'DATE':
        input = InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
              initialDate: DateTime.now(),
            );
            if (date != null)
              controller.updateAnswer(
                key,
                DateFormat(field.dateFormat ?? 'yyyy-MM-dd').format(date),
              );
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: field.questionText,
              border: const OutlineInputBorder(),
              errorText: error,
            ),
            child: Text(value ?? 'Select date'),
          ),
        );
      case 'IMAGE':
        input = _uploadControl(
          field,
          error,
          Icons.add_a_photo,
          'Capture or upload image',
        );
      case 'FILE':
        input =
            _isMaintenanceEvidenceField(field)
                ? _uploadControl(
                  field,
                  error,
                  Icons.add_a_photo,
                  'Capture image',
                )
                : _uploadControl(
                  field,
                  error,
                  Icons.attach_file,
                  'Choose file',
                );
      case 'AUDIO':
        input = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(field.questionText),
            Text('${controller.recordingTimerLabel} / 01:00'),
            OutlinedButton.icon(
              onPressed: controller.toggleRecording,
              icon: Icon(controller.recording.value ? Icons.stop : Icons.mic),
              label: Text(
                controller.recording.value
                    ? 'Stop recording'
                    : 'Record voice note',
              ),
            ),
            if ((value ?? '').isNotEmpty) const Text('Audio attached'),
            if (error != null)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        );
      default:
        input = TextField(
          controller: controller.text(key),
          maxLines: 3,
          decoration: InputDecoration(
            labelText: field.questionText,
            border: const OutlineInputBorder(),
            errorText: error,
          ),
          onChanged: (v) => controller.updateAnswer(key, v),
        );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        input,
        if (field.isMandatory &&
            (value == null || value.isEmpty) &&
            field.questionType != 'TEXT' &&
            field.questionType != 'DATE' &&
            error == null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('Required', style: TextStyle(fontSize: 12)),
          ),
      ],
    );
  }

  Widget _uploadControl(
    DmwoFieldQuestion field,
    String? error,
    IconData icon,
    String label,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(field.questionText),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed:
            controller.busy.value
                ? null
                : () =>
                    (field.questionType == 'IMAGE' ||
                            _isMaintenanceEvidenceField(field))
                        ? controller.takePhoto(field.questionId)
                        : controller.pickFile(field.questionId),
        icon: Icon(icon),
        label: Text(
          controller.busy.value
              ? 'Saving…'
              : (field.questionType == 'IMAGE' ||
                      _isMaintenanceEvidenceField(field)) &&
                  (controller.form.answer(field.questionId) ?? '').isNotEmpty
              ? 'Retake / replace image'
              : label,
        ),
      ),
      if ((controller.form.answer(field.questionId) ?? '').isNotEmpty)
        (field.questionType == 'IMAGE' || _isMaintenanceEvidenceField(field))
            ? _imagePreview(controller.form.answer(field.questionId)!)
            : const Text('File attached'),
      if (error != null) Text(error, style: const TextStyle(color: Colors.red)),
    ],
  );

  Widget _imagePreview(String source) {
    final isLocal = isLocalDmwoImagePath(source);
    final file = dmwoImageFile(source);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child:
            isLocal && file.existsSync()
                ? Image.file(
                  file,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
                : !isLocal
                ? _remoteDmwoImage(source, height: 180, width: double.infinity)
                : const Text('Image unavailable'),
      ),
    );
  }

  Widget _fieldError(BuildContext context, DmwoFieldQuestion field) {
    final error = controller.errors[field.questionId];
    return error == null
        ? const SizedBox.shrink()
        : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );
  }
}

class DmwoFieldOfficerPage extends StatelessWidget {
  const DmwoFieldOfficerPage({super.key, required this.controller});
  final DmwoFieldController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Officer Confirmation and Site Record')),
    body: GetBuilder<DmwoFieldController>(
      builder:
          (_) => Obx(
            () => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ...controller.officerFields.map((field) {
                  final value = controller.form.answer(field.questionId) ?? '';
                  final error = controller.errors[field.questionId];
                  if (field.questionType == 'IMAGE') {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            field.questionText,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed:
                                controller.busy.value
                                    ? null
                                    : () =>
                                        controller.takePhoto(field.questionId),
                            icon: const Icon(Icons.add_a_photo),
                            label: Text(
                              value.isEmpty
                                  ? 'Capture or upload image'
                                  : 'Retake / replace image',
                            ),
                          ),
                          if (value.isNotEmpty) _officerImagePreview(value),
                          if (field.isMandatory && value.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Text('Required'),
                            ),
                          if (error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                error,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          field.questionText,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text('${controller.recordingTimerLabel} / 01:00'),
                        OutlinedButton.icon(
                          onPressed: controller.toggleRecording,
                          icon: Icon(
                            controller.recording.value ? Icons.stop : Icons.mic,
                          ),
                          label: Text(
                            controller.recording.value
                                ? 'Stop recording'
                                : 'Record voice note',
                          ),
                        ),
                        if (value.isNotEmpty)
                          Text(
                            'Voice note attached: ${value.split(Platform.pathSeparator).last}',
                          ),
                        if (error != null)
                          Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: Get.back,
                      child: const Text('Previous'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed:
                          controller.busy.value
                              ? null
                              : controller.continueToReview,
                      child: const Text('Review Answers'),
                    ),
                  ],
                ),
              ],
            ),
          ),
    ),
  );

  Widget _officerImagePreview(String source) {
    final isLocal = isLocalDmwoImagePath(source);
    final file = dmwoImageFile(source);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child:
            !isLocal
                ? _remoteDmwoImage(source, height: 180, width: double.infinity)
                : file.existsSync()
                ? Image.file(
                  file,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
                : const Text('Image unavailable'),
      ),
    );
  }
}

class DmwoFieldReviewPage extends StatefulWidget {
  const DmwoFieldReviewPage({
    super.key,
    required this.controller,
    this.readOnly = false,
  });
  final DmwoFieldController controller;
  final bool readOnly;
  @override
  State<DmwoFieldReviewPage> createState() => _DmwoFieldReviewPageState();
}

class _DmwoFieldReviewPageState extends State<DmwoFieldReviewPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Set<String> _loadingAudioIds = {};
  String? _activeAudioId;
  bool confirmed = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio(DmwoFieldQuestion field, String source) async {
    if (_activeAudioId == field.questionId &&
        _audioPlayer.state == PlayerState.playing) {
      await _audioPlayer.stop();
      if (mounted) setState(() => _activeAudioId = null);
      return;
    }
    if (!_loadingAudioIds.add(field.questionId)) return;
    setState(() {});
    try {
      await _audioPlayer.stop();
      final audioFile = await widget.controller.audioFileForPlayback(source);
      await _audioPlayer.play(DeviceFileSource(audioFile.path));
      if (mounted) setState(() => _activeAudioId = field.questionId);
    } catch (error) {
      Get.snackbar('Audio playback failed', error.toString());
    } finally {
      _loadingAudioIds.remove(field.questionId);
      if (mounted) setState(() {});
    }
  }

  Widget _preview(DmwoFieldQuestion field, String? value) {
    final label = _relatedLabel(field);
    if (value == null || value.isEmpty) return Text('$label: —');
    if (field.questionType == 'IMAGE' || _isMaintenanceEvidenceField(field)) {
      final isLocal = isLocalDmwoImagePath(value);
      final file = dmwoImageFile(value);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label:'),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child:
                !isLocal
                    ? _remoteDmwoImage(
                      value,
                      height: 150,
                      width: double.infinity,
                    )
                    : file.existsSync()
                    ? Image.file(
                      file,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                    : const Text('Image unavailable'),
          ),
        ],
      );
    }
    if (field.questionType == 'AUDIO') {
      return Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('$label: $value'),
          StreamBuilder<PlayerState>(
            stream: _audioPlayer.onPlayerStateChanged,
            initialData: _audioPlayer.state,
            builder: (context, snapshot) {
              final loading = _loadingAudioIds.contains(field.questionId);
              final playing =
                  _activeAudioId == field.questionId &&
                  snapshot.data == PlayerState.playing;
              return IconButton(
                onPressed: loading ? null : () => _toggleAudio(field, value),
                icon:
                    loading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Icon(playing ? Icons.pause : Icons.play_arrow),
              );
            },
          ),
          if (!widget.readOnly)
            IconButton(
              onPressed: () {
                widget.controller.removeAnswer(field.questionId);
              },
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: Text('$label: ${value.split(Platform.pathSeparator).last}'),
        ),
        if (!widget.readOnly)
          IconButton(
            onPressed: () async {
              await _audioPlayer.stop();
              await widget.controller.removeAnswer(field.questionId);
            },
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
  }

  String _relatedLabel(DmwoFieldQuestion field) {
    final text = field.questionText;
    final suffix =
        text.contains(' - ')
            ? text.substring(text.indexOf(' - ') + 3).trim()
            : text;
    final normalized = suffix.toLowerCase();
    if (field.questionType == 'IMAGE' ||
        _isMaintenanceEvidenceField(field) ||
        normalized.contains('image')) {
      return 'Evidence';
    }
    if (field.questionType == 'AUDIO') return 'Voice note';
    if (normalized.contains('remark')) return 'Remarks';
    if (normalized.contains('date')) return 'Date';
    if (normalized.contains('record')) return 'Supporting record';
    if (normalized.contains('evidence')) return 'Supporting evidence';
    return suffix;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.readOnly ? 'Asset Verification Preview' : 'Review & Submit',
      ),
    ),
    body: GetBuilder<DmwoFieldController>(
      builder:
          (_) => Obx(
            () =>
                widget.controller.loading.value
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Asset Readiness and Functionality',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ...widget.controller.applicableQuestions
                            .asMap()
                            .entries
                            .map((entry) {
                              final q = entry.value;
                              final idx = widget.controller.mainQuestions
                                  .indexOf(q);
                              final answer =
                                  widget.controller.form.answer(q.questionId) ??
                                  'Not answered';
                              final related = widget.controller.fields.where(
                                (f) =>
                                    f.questionType != 'YES_NO' &&
                                    widget.controller.isRelatedTo(
                                      f,
                                      q.questionId,
                                    ) &&
                                    widget.controller.matches(f) &&
                                    (widget.controller.form.answer(
                                              f.questionId,
                                            ) ??
                                            '')
                                        .isNotEmpty,
                              );
                              return Card(
                                child: ListTile(
                                  title: Text('${idx + 1}. ${q.questionText}'),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Answer: $answer'),
                                      ...related.map(
                                        (f) => Padding(
                                          padding: const EdgeInsets.only(
                                            top: 6,
                                          ),
                                          child: _preview(
                                            f,
                                            widget.controller.form.answer(
                                              f.questionId,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing:
                                      widget.readOnly
                                          ? null
                                          : TextButton(
                                            onPressed: () {
                                              widget
                                                  .controller
                                                  .currentIndex
                                                  .value = widget
                                                  .controller
                                                  .applicableQuestions
                                                  .indexOf(q);
                                              Get.back();
                                            },
                                            child: const Text('Edit'),
                                          ),
                                ),
                              );
                            }),
                        if (widget.readOnly &&
                            widget.controller.officerFields.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Officer Confirmation and Site Record',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          ...widget.controller.officerFields.map(
                            (field) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: _preview(
                                field,
                                widget.controller.form.answer(field.questionId),
                              ),
                            ),
                          ),
                        ],
                        if (!widget.readOnly) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'Declaration: I have verified the site findings and recorded the action taken or required on all deficiencies.',
                          ),
                          CheckboxListTile(
                            value: confirmed,
                            onChanged:
                                (v) => setState(() => confirmed = v ?? false),
                            title: const Text(
                              'I agree and confirm the declaration above.',
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          FilledButton(
                            onPressed:
                                widget.controller.busy.value || !confirmed
                                    ? null
                                    : () => widget.controller.submit(
                                      declarationConfirmed: confirmed,
                                    ),
                            child:
                                widget.controller.busy.value
                                    ? const CircularProgressIndicator()
                                    : const Text('Submit'),
                          ),
                        ],
                      ],
                    ),
          ),
    ),
  );
}
