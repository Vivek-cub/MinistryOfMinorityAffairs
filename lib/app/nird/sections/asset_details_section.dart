import 'package:flutter/material.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/nird/widget/nird_form_widgets.dart';

class AssetDetailsSection extends StatelessWidget {
  const AssetDetailsSection({super.key, required this.controller});
  final NirdQuestionController controller;

  @override
  Widget build(BuildContext context) {
    return NirdFormScroll(
      children: [
        NirdSectionHeading(
          title: 'Asset Details',
          subtitle: 'Consent and master information',
          icon: Icons.description_outlined,
          color: AppColors.newPrimary,
        ),
        NirdFormCard(
          title: 'Consent',
          icon: Icons.handshake_outlined,
          child: Column(
            children: [
              NirdConsentToggleRow(
                label: 'Interview / anonymous quotation',
                controller: controller,
                items: const [
                  NirdConsentToggleItem(
                    label: 'Interview agreed',
                    answerKey: 'interviewAgreedConsent',
                  ),
                  NirdConsentToggleItem(
                    label: 'Quote may be used anonymously',
                    answerKey: 'quoteAnonymousConsent',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              NirdConsentOptionRow(
                label: 'Photo / audio / video, if taken',
                controller: controller,
                answerKey: 'photoVideoTaken',
                options: const [
                  NirdConsentOption(label: 'Consent', value: 'CONSENT'),
                  NirdConsentOption(label: 'No consent', value: 'NO_CONSENT'),
                  NirdConsentOption(label: 'Not taken', value: 'NOT_TAKEN'),
                ],
              ),
            ],
          ),
        ),
        NirdFormCard(
          title: 'Asset Details (Master Information)',
          icon: Icons.apartment_outlined,
          child: Column(
            children: [
              NirdTextField(
                controller: controller.text('pmjvkProjectOrAssetId'),
                label: 'PMJVK Project / Asset ID',
                hint: 'Project / Asset ID',
              ),
              NirdTextField(
                controller: controller.text('typeOfProjectOrAsset'),
                label: 'Type of Project / Asset',
                hint: 'Project / Asset type',
              ),
              NirdTextField(
                controller: controller.text('nameOfProjectOrAsset'),
                label: 'Name of Project / Asset',
                hint: 'Project / Asset name',
                maxLines: 2,
              ),
              _NirdLocationConfirmation(controller: controller),
              NirdTextField(
                controller: controller.text('implementingUserDepartmentOfficial'),
                label: 'Implementing / user department official',
                hint: 'Name / designation / department',
              ),
              NirdChoiceField(
                label: 'Department official confirmed?',
                options: const ['Yes', 'No'],
                optionValues: const {'Yes': 'YES', 'No': 'NO'},
                controller: controller,
                answerKey: 'implementingUserDepartmentOfficialConfirmed',
              ),
              NirdTextField(
                controller: controller.text('dateOfVisit'),
                label: 'Date of Visit',
                hint: 'YYYY-MM-DD',
              ),
              NirdTextField(
                controller: controller.text('timeOfVisit'),
                label: 'Time of Visit',
                hint: 'Visit time',
              ),
              NirdTextField(
                controller: controller.text('investigator'),
                label: 'Investigator(s)',
                hint: 'Investigator name',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NirdLocationConfirmation extends StatelessWidget {
  const _NirdLocationConfirmation({required this.controller});
  final NirdQuestionController controller;

  @override
  Widget build(BuildContext context) {
    final location = [
      controller.nirdData?.project?.state?.name,
      controller.nirdData?.district?.name,
      controller.nirdData?.block?.name,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');
    final confirmed = controller.answer('locationConfirmedInField') != 'NO';

    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('State/UT, District, Block/Town/Village or ward *',
            style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFF1F5FF), borderRadius: BorderRadius.circular(9), border: Border.all(color: const Color(0xFFD5E0FA))),
          child: Text(location.isEmpty ? 'Location unavailable' : location,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF243447))),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          _LocationOption(label: 'Confirmed in field', selected: confirmed, onTap: () => controller.setAnswer('locationConfirmedInField', 'YES')),
          _LocationOption(label: 'Differs', selected: !confirmed, onTap: () => controller.setAnswer('locationConfirmedInField', 'NO')),
        ]),
        if (!confirmed) ...[
          const SizedBox(height: 8),
          NirdTextField(controller: controller.text('locationDiffersValue'), label: 'Describe the difference', hint: 'Enter actual location or difference', maxLines: 2),
        ],
      ]),
    );
  }
}

class _LocationOption extends StatelessWidget {
  const _LocationOption({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(color: selected ? const Color(0xFFE52424) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? const Color(0xFFE52424) : const Color(0xFFDDE4EB))),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: selected ? Colors.white : const Color(0xFF475467))),
    ),
  );
}



/// Two independent boolean consent fields presented as one grouped row.
class NirdConsentToggleItem {
  const NirdConsentToggleItem({required this.label, required this.answerKey});
  final String label;
  final String answerKey;
}

class NirdConsentToggleRow extends StatelessWidget {
  const NirdConsentToggleRow({super.key, required this.label, required this.controller, required this.items});
  final String label;
  final NirdQuestionController controller;
  final List<NirdConsentToggleItem> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final compact = constraints.maxWidth < 620;
    final labelWidth = constraints.maxWidth * 0.40;
    final controls = Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final selected = controller.answer(item.answerKey).toUpperCase() == 'YES';
        return _ConsentPill(
          label: item.label,
          selected: selected,
          onTap: () => controller.setAnswer(item.answerKey, selected ? 'NO' : 'YES'),
        );
      }).toList(),
    );
    final labelWidget = Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF243447)));
    return _ConsentRowContainer(
      child: compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              labelWidget,
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: controls),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: labelWidth, child: labelWidget),
              const SizedBox(width: 12),
              Expanded(child: controls),
            ],
          ),
    );
  });
}

class NirdConsentOption {
  const NirdConsentOption({required this.label, required this.value});
  final String label;
  final String value;
}

class NirdConsentOptionRow extends StatelessWidget {
  const NirdConsentOptionRow({super.key, required this.label, required this.controller, required this.answerKey, required this.options});
  final String label;
  final NirdQuestionController controller;
  final String answerKey;
  final List<NirdConsentOption> options;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final compact = constraints.maxWidth < 620;
    final labelWidth = constraints.maxWidth * 0.40;
    final selectedValue = controller.answer(answerKey).toUpperCase();
    final pills = Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) => _ConsentPill(
        label: option.label,
        selected: selectedValue == option.value,
        selectedColor: AppColors.newSecondary,
        onTap: () => controller.setAnswer(answerKey, option.value),
      )).toList(),
    );
    final labelWidget = Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF243447)));
    return _ConsentRowContainer(
      child: compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              labelWidget,
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: pills),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: labelWidth, child: labelWidget),
              const SizedBox(width: 12),
              Expanded(child: pills),
            ],
          ),
    );
  });
}

class _ConsentRowContainer extends StatelessWidget {
  const _ConsentRowContainer({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFCFE),
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: const Color(0xFFE8EEF5)),
    ),
    child: child,
  );
}

class _ConsentPill extends StatelessWidget {
  const _ConsentPill({required this.label, required this.selected, required this.onTap, this.selectedColor = AppColors.newPrimary});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? selectedColor : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? selectedColor : const Color(0xFFD8E2EC)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (selected) ...[const Icon(Icons.check_circle_outline, size: 14, color: Colors.white), const SizedBox(width: 5)],
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? Colors.white : const Color(0xFF475467))),
        ]),
      ),
    ),
  );
}
