import 'package:flutter/material.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/widget/dmwo_form_widgets.dart';

class AssetDetailsSection extends StatelessWidget {
  const AssetDetailsSection({super.key, required this.controller});
  final DMWOQuestionController controller;

  @override
  Widget build(BuildContext context) {
    return DMWOFormScroll(
      children: [
        DMWOSectionHeading(
          title: 'Asset Details',
          subtitle: 'Consent and master information',
          icon: Icons.description_outlined,
          color: AppColors.newPrimary,
        ),
        DMWOFormCard(
          title: 'Consent',
          icon: Icons.handshake_outlined,
          child: Column(
            children: [
              DMWOConsentToggleRow(
                label: 'Interview / anonymous quotation',
                controller: controller,
                items: const [
                  DMWOConsentToggleItem(
                    label: 'Interview agreed',
                    answerKey: 'interviewAgreedConsent',
                  ),
                  DMWOConsentToggleItem(
                    label: 'Quote may be used anonymously',
                    answerKey: 'quoteAnonymousConsent',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DMWOConsentOptionRow(
                label: 'Photo / audio / video, if taken',
                controller: controller,
                answerKey: 'photoVideoTaken',
                options: const [
                  DMWOConsentOption(label: 'Consent', value: 'CONSENT'),
                  DMWOConsentOption(label: 'No consent', value: 'NO_CONSENT'),
                  DMWOConsentOption(label: 'Not taken', value: 'NOT_TAKEN'),
                ],
              ),
            ],
          ),
        ),
        DMWOFormCard(
          title: 'Asset Details (Master Information)',
          icon: Icons.apartment_outlined,
          child: Column(
            children: [
              DMWOTextField(
                controller: controller.text('pmjvkProjectOrAssetId'),
                label: 'PMJVK Project / Asset ID',
                hint: 'Project / Asset ID',
              ),
              DMWOTextField(
                controller: controller.text('typeOfProjectOrAsset'),
                label: 'Type of Project / Asset',
                hint: 'Project / Asset type',
              ),
              DMWOTextField(
                controller: controller.text('nameOfProjectOrAsset'),
                label: 'Name of Project / Asset',
                hint: 'Project / Asset name',
                maxLines: 2,
              ),
              DMWOChoiceField(
                label: 'Location confirmed in field?',
                options: const ['Yes', 'No'],
                optionValues: const {'Yes': 'YES', 'No': 'NO'},
                controller: controller,
                answerKey: 'locationConfirmedInField',
              ),
              DMWOTextField(
                controller: controller.text('locationDiffersValue'),
                label: 'Location / difference, if any',
                hint: 'Enter actual location or difference',
              ),
              DMWOTextField(
                controller: controller.text('implementingUserDepartmentOfficial'),
                label: 'Implementing / user department official',
                hint: 'Name / designation / department',
              ),
              DMWOChoiceField(
                label: 'Department official confirmed?',
                options: const ['Yes', 'No'],
                optionValues: const {'Yes': 'YES', 'No': 'NO'},
                controller: controller,
                answerKey: 'implementingUserDepartmentOfficialConfirmed',
              ),
              DMWOTextField(
                controller: controller.text('dateOfVisit'),
                label: 'Date of Visit',
                hint: 'YYYY-MM-DD',
              ),
              DMWOTextField(
                controller: controller.text('timeOfVisit'),
                label: 'Time of Visit',
                hint: 'Visit time',
              ),
              DMWOTextField(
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



/// Two independent boolean consent fields presented as one grouped row.
class DMWOConsentToggleItem {
  const DMWOConsentToggleItem({required this.label, required this.answerKey});
  final String label;
  final String answerKey;
}

class DMWOConsentToggleRow extends StatelessWidget {
  const DMWOConsentToggleRow({super.key, required this.label, required this.controller, required this.items});
  final String label;
  final DMWOQuestionController controller;
  final List<DMWOConsentToggleItem> items;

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

class DMWOConsentOption {
  const DMWOConsentOption({required this.label, required this.value});
  final String label;
  final String value;
}

class DMWOConsentOptionRow extends StatelessWidget {
  const DMWOConsentOptionRow({super.key, required this.label, required this.controller, required this.answerKey, required this.options});
  final String label;
  final DMWOQuestionController controller;
  final String answerKey;
  final List<DMWOConsentOption> options;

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
