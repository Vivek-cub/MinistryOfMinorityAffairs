import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller1.dart';
part '../widget/dmwo_question_widgets.dart';

class DMWOQuestion1 extends GetView<DMWOQuestionController>
    with DMWOQuestionWidgets {
  const DMWOQuestion1({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final wide = bounds.maxWidth >= 800;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _header(),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  wide ? 28 : 16,
                                  wide ? 22 : 16,
                                  wide ? 28 : 16,
                                  24,
                                ),
                                child: Obx(
                                  () =>
                                      controller.currentStep.value == 0
                                          ? Column(
                                            children: [
                                              _section(
                                                title: 'CONSENT',
                                                icon: Icons.fact_check_outlined,
                                                child: Column(
                                                  children: [
                                                    _choiceRow(
                                                      'Interview / anonymous quotation',
                                                      Obx(
                                                        () => Wrap(
                                                          spacing: 8,
                                                          runSpacing: 8,
                                                          children: [
                                                            _pill(
                                                              'Interview agreed',
                                                              selected:
                                                                  controller
                                                                      .interviewAgreed
                                                                      .value,
                                                              onTap:
                                                                  () =>
                                                                      controller
                                                                          .interviewAgreed
                                                                          .toggle(),
                                                              checked: true,
                                                            ),
                                                            _pill(
                                                              'Quote may be used anonymously',
                                                              selected:
                                                                  controller
                                                                      .anonymousQuote
                                                                      .value,
                                                              onTap:
                                                                  () =>
                                                                      controller
                                                                          .anonymousQuote
                                                                          .toggle(),
                                                              checked: true,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    _choiceRow(
                                                      'Photo / audio / video, if taken *',
                                                      Obx(
                                                        () => Wrap(
                                                          spacing: 8,
                                                          runSpacing: 8,
                                                          children:
                                                              [
                                                                    'Consent',
                                                                    'No consent',
                                                                    'Not taken',
                                                                  ]
                                                                  .map(
                                                                    (
                                                                      v,
                                                                    ) => _pill(
                                                                      v,
                                                                      selected:
                                                                          controller
                                                                              .mediaConsent
                                                                              .value ==
                                                                          v,
                                                                      onTap:
                                                                          () =>
                                                                              controller.mediaConsent.value = v,
                                                                      positive:
                                                                          v ==
                                                                          'Consent',
                                                                    ),
                                                                  )
                                                                  .toList(),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 20),
                                              _section(
                                                title:
                                                    'ASSET DETAILS (MASTER INFORMATION)',
                                                icon:
                                                    Icons.description_outlined,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .stretch,
                                                  children: [
                                                    _grid(wide, [
                                                      _field(
                                                        'PMJVK Project / Asset ID',
                                                        controller.assetId,
                                                        helper: 'Auto-fill',
                                                        readOnly: true,
                                                      ),
                                                      _field(
                                                        'Type of Project / Asset',
                                                        controller.assetType,
                                                        helper: 'Auto-fill',
                                                        readOnly: true,
                                                      ),
                                                    ]),
                                                    const SizedBox(height: 18),
                                                    _field(
                                                      'Name of Project / Asset',
                                                      controller.assetName,
                                                      helper: 'Auto-fill',
                                                      readOnly: true,
                                                    ),
                                                    const SizedBox(height: 18),
                                                    _choiceRow(
                                                      'State/UT, District, Block/Town/Village or ward\nAUTO  Bihar, Kishanganj, Kochadhaman *',
                                                      Obx(
                                                        () => Wrap(
                                                          spacing: 8,
                                                          children: [
                                                            _pill(
                                                              'Confirmed in field',
                                                              selected:
                                                                  controller
                                                                      .locationConfirmed
                                                                      .value,
                                                              onTap:
                                                                  () =>
                                                                      controller
                                                                          .locationConfirmed
                                                                          .value = true,
                                                            ),
                                                            _pill(
                                                              'Differs',
                                                              selected:
                                                                  !controller
                                                                      .locationConfirmed
                                                                      .value,
                                                              onTap:
                                                                  () =>
                                                                      controller
                                                                          .locationConfirmed
                                                                          .value = false,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    _choiceRow(
                                                      'Implementing / user department official  AUTO\nField confirmation required',
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          _field(
                                                            '',
                                                            controller.official,
                                                            hint:
                                                                'Name / designation / department',
                                                          ),
                                                          const SizedBox(
                                                            height: 10,
                                                          ),
                                                          Obx(
                                                            () => Wrap(
                                                              spacing: 8,
                                                              children: [
                                                                _pill(
                                                                  'Confirmed',
                                                                  selected:
                                                                      controller
                                                                          .officialConfirmed
                                                                          .value,
                                                                  onTap:
                                                                      () =>
                                                                          controller
                                                                              .officialConfirmed
                                                                              .value = true,
                                                                ),
                                                                _pill(
                                                                  'Not confirmed',
                                                                  selected:
                                                                      !controller
                                                                          .officialConfirmed
                                                                          .value,
                                                                  onTap:
                                                                      () =>
                                                                          controller
                                                                              .officialConfirmed
                                                                              .value = false,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(height: 18),
                                                    _grid(wide, [
                                                      _field(
                                                        'Date of Visit',
                                                        controller.visitDate,
                                                        helper:
                                                            'Time stamp by device',
                                                        readOnly: true,
                                                      ),
                                                      _field(
                                                        'Time of Visit',
                                                        controller.visitTime,
                                                        helper:
                                                            'Time stamp by device',
                                                        readOnly: true,
                                                      ),
                                                      _field(
                                                        'Investigator(s)',
                                                        controller.investigator,
                                                        helper:
                                                            'From login profile',
                                                        readOnly: true,
                                                      ),
                                                    ]),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          )
                                          : _toolPage(wide),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _footer(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
