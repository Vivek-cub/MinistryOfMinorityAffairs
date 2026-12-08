import 'dart:io';

/// Answers and evidence for the independent DMWO field questionnaire.
class DmwoField {
  DmwoField({this.unitId, Map<String, dynamic>? answers})
    : answers = answers ?? <String, dynamic>{};

  final String? unitId;
  final Map<String, dynamic> answers;

  String? answer(String key) => answers[key]?.toString();
  void setAnswer(String key, Object? value) => answers[key] = value;

  Map<String, dynamic> toJson() => {
    if (unitId != null) 'unitId': unitId,
    'answers': answers.map((key, value) => MapEntry(key, _jsonValue(value))),
  };

  factory DmwoField.fromJson(Map<String, dynamic> json) => DmwoField(
    unitId: json['unitId']?.toString(),
    answers: Map<String, dynamic>.from(json['answers'] as Map? ?? const {}),
  );

  static Object? _jsonValue(Object? value) {
    if (value is File) return value.path;
    if (value is DateTime) return value.toIso8601String();
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key.toString(), _jsonValue(item)),
      );
    }
    if (value is List) return value.map(_jsonValue).toList();
    return value;
  }
}

class DmwoFieldQuestion {
  const DmwoFieldQuestion({
    required this.key,
    required this.text,
    this.evidenceLabel,
  });
  final String key;
  final String text;
  final String? evidenceLabel;
}

const dmwoFieldQuestions = <DmwoFieldQuestion>[
  DmwoFieldQuestion(
    key: 'q1',
    text:
        'Has the asset been handed over to the User Department and the handover record confirmed?',
    evidenceLabel: 'Handover photograph',
  ),
  DmwoFieldQuestion(
    key: 'q2',
    text:
        'Have you verified that the asset exists and matches the approved PMJVK asset record?',
    evidenceLabel: 'Asset exterior photograph',
  ),
  DmwoFieldQuestion(
    key: 'q3',
    text: 'Is the asset functional and ready to deliver its intended service?',
    evidenceLabel: 'Photograph of operational area',
  ),
  DmwoFieldQuestion(
    key: 'q4',
    text:
        'Are the building and service spaces safe and usable, with any visible civil-work defects addressed?',
    evidenceLabel: 'Photograph of usable area/safety condition',
  ),
  DmwoFieldQuestion(
    key: 'q5',
    text:
        "Is reliable electricity available for the asset's intended operations?",
    evidenceLabel: 'Working electricity supply photograph',
  ),
  DmwoFieldQuestion(
    key: 'q6',
    text: 'Is water available and usable wherever required for the service?',
    evidenceLabel: 'Water point/supply photograph',
  ),
  DmwoFieldQuestion(
    key: 'q7',
    text: 'Are sanitation facilities available, clean and usable?',
    evidenceLabel: 'Sanitation facilities photograph',
  ),
  DmwoFieldQuestion(
    key: 'q8',
    text:
        'Have you ensured that the required furniture and equipment are available and usable for the intended service?',
    evidenceLabel: 'Furniture/equipment photograph',
  ),
  DmwoFieldQuestion(
    key: 'q9',
    text: 'Is a usable ramp or other required PwD access provided?',
    evidenceLabel: 'Ramp or accessible entrance photograph',
  ),
  DmwoFieldQuestion(
    key: 'q10',
    text: 'Are the required safety arrangements in place and usable?',
    evidenceLabel: 'Safety measures photograph',
  ),
  DmwoFieldQuestion(
    key: 'q11',
    text:
        'Is the prescribed PMJVK signage/display board installed and legible?',
    evidenceLabel: 'Installed signage photograph',
  ),
  DmwoFieldQuestion(
    key: 'q12',
    text: 'Has the asset been inaugurated?',
    evidenceLabel: 'Inauguration photograph/evidence',
  ),
  DmwoFieldQuestion(
    key: 'q13',
    text: 'Is the asset being used for the intended public service?',
    evidenceLabel: 'Service and attendance/occupancy evidence',
  ),
  DmwoFieldQuestion(
    key: 'q14',
    text:
        'Is the required staff available for the intended service to operate?',
    evidenceLabel: 'Staff/service record or supporting evidence',
  ),
  DmwoFieldQuestion(
    key: 'q15',
    text:
        'Are maintenance arrangements in place to keep the asset operational?',
    evidenceLabel: 'Maintenance record/supporting evidence',
  ),
];
