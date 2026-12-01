part of '../view/nird_question1.dart';

/// Reusable presentation widgets for the NIRD questionnaire.
mixin NirdQuestionWidgets on GetView<NirdQuestionController> {
  static const _blue = AppColors.accent;
  static const _ink = AppColors.textPrimary;
  static const _line = AppColors.divider;

  Widget _header() => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: _line)),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: _blue,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000080),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.description_outlined,
            color: Colors.white,
            size: 23,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STEP ${controller.currentStep.value + 1} OF 3 · ${controller.currentStep.value == 0 ? 'START · MASTER INFO' : 'FIELD TOOL'}',
                  style: const TextStyle(
                    color: _blue,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.currentStep.value == 0
                      ? 'Asset Details'
                      : NirdQuestionController.steps[controller
                          .currentStep
                          .value],
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  controller.currentStep.value == 0
                      ? 'Consent and master information — auto-filled from the portal and confirmed in the field.'
                      : controller.currentStep.value == 1
                      ? 'Verify the asset against portal records and capture geo-tagged evidence.'
                      : 'Record how the asset is working, its utilisation and any gaps.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value:
                        (controller.currentStep.value + 1) /
                        NirdQuestionController.steps.length,
                    minHeight: 5,
                    backgroundColor: AppColors.background,
                    valueColor: const AlwaysStoppedAnimation(_blue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _section({
    required String title,
    required IconData icon,
    required Widget child,
  }) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: const BoxDecoration(color: AppColors.background),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  softWrap: true,
                  style: const TextStyle(
                    color: _blue,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Padding(padding: const EdgeInsets.all(14), child: child),
      ],
    ),
  );

  Widget _choiceRow(String label, Widget control) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.background),
      borderRadius: BorderRadius.circular(12),
    ),
    child: LayoutBuilder(
      builder:
          (context, c) =>
              c.maxWidth > 620
                  ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(flex: 6, child: control),
                    ],
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 11),
                      control,
                    ],
                  ),
    ),
  );

  Widget _pill(
    String label, {
    required bool selected,
    required VoidCallback onTap,
    bool checked = false,
    bool positive = false,
  }) {
    final filled = selected;
    final color = positive ? AppColors.secondary : _blue;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
          decoration: BoxDecoration(
            color: filled ? color : Colors.white,
            border: Border.all(color: filled ? color : _line, width: 1.4),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (filled)
                Icon(
                  checked ? Icons.check_circle_outline : Icons.check,
                  size: 16,
                  color: Colors.white,
                )
              else
                const SizedBox.shrink(),
              if (filled) const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  softWrap: true,
                  style: TextStyle(
                    color: filled ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid(bool wide, List<Widget> items) => LayoutBuilder(
    builder: (context, c) {
      final int columns = wide ? items.length.clamp(1, 3) as int : 1;
      final gap = 18.0;
      final width = (c.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: 16,
        children: items.map((e) => SizedBox(width: width, child: e)).toList(),
      );
    },
  );

  Widget _field(
    String label,
    TextEditingController textController, {
    String? helper,
    String? hint,
    bool readOnly = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label.isNotEmpty) ...[
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
      ],
      TextField(
        controller: textController,
        readOnly: readOnly,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textHint),
          filled: true,
          fillColor: readOnly ? AppColors.cardBackground : Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _blue, width: 1.4),
          ),
        ),
      ),
      if (helper != null) ...[
        const SizedBox(height: 5),
        Text(
          helper,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    ],
  );

  Widget _toolPage(bool wide) {
    if (controller.currentStep.value == 1) {
      final physical = <String>[
        'Asset exists and matches portal details *',
        'Handover *',
        'Completed for sanctioned purpose *',
        'Structure / service spaces usable *',
        'Electricity, water and sanitation available *',
        'Required furniture / equipment usable (if applicable) *',
        'Safe and barrier-free, where applicable *',
        'Permanent bilingual PMJVK display board displayed *',
        'Encroachment / unauthorized use *',
        'Observed quality / condition of civil work *',
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _section(
            title: 'ASSET STATUS',
            icon: Icons.fact_check_outlined,
            child: Column(
              children: [
                _questionRow(
                  'Sanctioned purpose *',
                  'sanctioned_purpose',
                  options: const ['Yes', 'Partly', 'No'],
                  hint: 'Official record',
                ),
                _questionRow(
                  'Responsible Department',
                  'responsible_department',
                  hint: 'Official record / confirmed department',
                ),
                _questionRow(
                  'Location / geo-coordinates',
                  'location_coordinates',
                  hint: 'Actual coordinates captured in Geo-visual Record',
                ),
                _questionRow(
                  'Completion and handover date',
                  'completion_handover',
                  hint: 'Document / field confirmation',
                ),
                _questionRow(
                  'Operational / Functional status',
                  'operational_status',
                  hint: 'Actual functionality captured only in Tool 2',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _section(
            title: 'PHYSICAL VERIFICATION',
            icon: Icons.fact_check_outlined,
            child: Column(
              children: [
                for (var i = 0; i < physical.length; i++)
                  _questionRow(
                    physical[i],
                    'physical_$i',
                    options:
                        i == 9
                            ? const ['High', 'Moderate', 'Low']
                            : const ['Yes', 'Partly', 'No'],
                    hint:
                        i == 9
                            ? 'Major visible defect (if any)'
                            : 'Brief remark',
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _section(
            title: 'GEO-VISUAL RECORD',
            icon: Icons.location_on_outlined,
            child: Column(
              children: [
                _questionRow(
                  'Coordinates *',
                  'coordinates',
                  hint: 'Latitude / Longitude — capture location',
                ),
                _questionRow(
                  'Photographs',
                  'photographs',
                  options: const [
                    'Exterior · Add photo',
                    'Signage · Add photo',
                    'Functional area · Add photo',
                    'Utilities / equipment · Add photo',
                  ],
                ),
                _questionRow(
                  'Short video',
                  'short_video',
                  hint:
                      'Up to 2 minutes — where configured and subject to consent',
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(
          title: 'FUNCTIONALITY',
          icon: Icons.monitor_heart_outlined,
          child: _questionRow(
            'Current status *',
            'current_status',
            options: const [
              'Fully functional',
              'Partly functional',
              'Non-functional',
            ],
            hint: 'Response / evidence',
          ),
        ),
        const SizedBox(height: 16),
        _section(
          title: 'UTILISATION',
          icon: Icons.groups_outlined,
          child: Column(
            children: [
              _questionRow(
                'Actual use: footfall / enrolment / attendance / occupancy / transactions',
                'actual_use',
                hint: 'Value / finding · Source / period',
              ),
              _questionRow(
                'Frequency and continuity of use',
                'frequency_use',
                hint: 'Value / finding · Source / period',
              ),
              _questionRow(
                'Utilisation against capacity',
                'capacity_use',
                options: const ['Yes', 'No'],
                hint: 'Source / period',
              ),
              _questionRow(
                'Overall utilisation *',
                'overall_utilisation',
                options: const ['High', 'Moderate', 'Low', 'Very Low', 'None'],
                hint: 'Main constraints and action',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _section(
          title: 'GAPS',
          icon: Icons.warning_amber_outlined,
          child: Column(
            children: [
              for (final gap in [
                'Staff',
                'Furniture / Equipment',
                'Maintenance',
                'Awareness',
                'Accessibility',
                'Coordination / record discrepancy',
                'Other',
              ])
                _questionRow(
                  gap,
                  'gap_${gap.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '_')}',
                  options: const ['Record action'],
                  hint: 'Tick to record action',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _questionRow(
    String label,
    String key, {
    List<String> options = const [],
    String? hint,
  }) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.cardBackground,
      border: Border.all(color: AppColors.divider),
      borderRadius: BorderRadius.circular(10),
    ),
    child: LayoutBuilder(
      builder: (context, c) {
        final title = Text(
          label,
          style: const TextStyle(
            color: _ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        );
        final controls = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (options.isNotEmpty)
              Obx(
                () => Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children:
                      options
                          .map(
                            (v) => _pill(
                              v,
                              selected: controller.answer(key) == v,
                              onTap: () => controller.setAnswer(key, v),
                            ),
                          )
                          .toList(),
                ),
              ),
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextField(
                  controller: controller.answerField('${key}_text'),
                  onChanged: (v) => controller.setAnswer('${key}_text', v),
                  decoration: InputDecoration(
                    hintText: hint,
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _line),
                    ),
                  ),
                ),
              ),
          ],
        );
        return c.maxWidth > 620
            ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: title),
                const SizedBox(width: 16),
                Expanded(flex: 6, child: controls),
              ],
            )
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, const SizedBox(height: 10), controls],
            );
      },
    ),
  );

  Widget _footer() => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: _line)),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final actions = Row(
          children: [
            Obx(
              () => OutlinedButton(
                onPressed:
                    controller.currentStep.value == 0
                        ? null
                        : controller.previousStep,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(compact ? 52 : 112, 48),
                  padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
                  foregroundColor: _ink,
                  side: const BorderSide(color: _line),
                ),
                child:
                    compact
                        ? const Icon(Icons.arrow_back)
                        : const Text('Previous'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => FilledButton(
                  onPressed:
                      controller.currentStep.value ==
                              NirdQuestionController.steps.length - 1
                          ? controller.submit
                          : controller.nextStep,
                  style: FilledButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          compact
                              ? (controller.currentStep.value == 2
                                  ? 'Submit'
                                  : 'Next step')
                              : (controller.currentStep.value == 2
                                  ? 'Submit'
                                  : 'Next: ${NirdQuestionController.steps[controller.currentStep.value + 1]}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        controller.currentStep.value == 2
                            ? Icons.check
                            : Icons.arrow_forward,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
        if (!compact) {
          return Row(
            children: [
              TextButton.icon(
                onPressed: controller.clearDraft,
                icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                label: const Text('Clear draft'),
              ),
              const Spacer(),
              SizedBox(width: 390, child: actions),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: controller.clearDraft,
                icon: const Icon(Icons.refresh, size: 17),
                label: const Text('Clear draft'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
            actions,
          ],
        );
      },
    ),
  );
}
