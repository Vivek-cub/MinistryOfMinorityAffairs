import 'dart:io';

class DmwoField {
  DmwoField({
    this.unitId,
    Map<String, dynamic>? answers,
    this.declarationConfirmed = false,
  }) : answers = answers ?? <String, dynamic>{};

  final String? unitId;
  bool declarationConfirmed;
  final Map<String, dynamic> answers;

  String? answer(String key) => answers[key]?.toString();
  void setAnswer(String key, Object? value) {
    if (value == null || value.toString().isEmpty) {
      answers.remove(key);
    } else {
      answers[key] = value;
    }
  }

  Map<String, dynamic> toJson() => {
    if (unitId != null) 'unitId': unitId,
    'declaration':
        'I have verified the site findings and recorded the action taken or required on all deficiencies.',
    'declarationConfirmed': declarationConfirmed,
    'answers': answers.map((key, value) => MapEntry(key, _jsonValue(value))),
  };

  factory DmwoField.fromJson(Map<String, dynamic> json) => DmwoField(
    unitId: json['unitId']?.toString(),
    declarationConfirmed: json['declarationConfirmed'] == true,
    answers: Map<String, dynamic>.from(json['answers'] as Map? ?? const {}),
  );

  static Object? _jsonValue(Object? value) {
    if (value is File) return value.path;
    if (value is DateTime) return value.toIso8601String();
    if (value is Map)
      return value.map((k, v) => MapEntry(k.toString(), _jsonValue(v)));
    if (value is List) return value.map(_jsonValue).toList();
    return value;
  }
}

class DmwoFieldOption {
  const DmwoFieldOption({this.optionId, this.optionValue, this.displayOrder});
  final int? optionId;
  final String? optionValue;
  final int? displayOrder;
  factory DmwoFieldOption.fromJson(Map<String, dynamic> json) =>
      DmwoFieldOption(
        optionId: int.tryParse('${json['optionId']}'),
        optionValue: json['optionValue']?.toString(),
        displayOrder: int.tryParse('${json['displayOrder']}'),
      );
  Map<String, dynamic> toJson() => {
    'optionId': optionId,
    'optionValue': optionValue,
    'displayOrder': displayOrder,
  };
}

class DmwoFieldCondition {
  const DmwoFieldCondition({required this.key, required this.value});
  final String key;
  final String value;
  factory DmwoFieldCondition.fromJson(Map<String, dynamic> json) =>
      DmwoFieldCondition(
        key: '${json['key'] ?? ''}',
        value: '${json['value'] ?? ''}',
      );
  Map<String, dynamic> toJson() => {'key': key, 'value': value};
}

class DmwoFieldQuestion {
  const DmwoFieldQuestion({
    required this.id,
    required this.questionId,
    required this.questionText,
    required this.questionType,
    required this.displayOrder,
    this.isMandatory = false,
    this.answer,
    this.maxLength,
    this.visibleWhen = const [],
    this.dateFormat,
    this.options = const [],
  });
  final String id;
  final String questionId;
  final String questionText;
  final String questionType;
  final int displayOrder;
  final bool isMandatory;
  final dynamic answer;
  final int? maxLength;
  final List<DmwoFieldCondition> visibleWhen;
  final String? dateFormat;
  final List<DmwoFieldOption> options;

  factory DmwoFieldQuestion.fromJson(
    Map<String, dynamic> json,
  ) => DmwoFieldQuestion(
    id: '${json['id'] ?? json['questionId'] ?? ''}',
    questionId: '${json['questionId'] ?? json['id'] ?? ''}',
    questionText: '${json['questionText'] ?? ''}',
    questionType: '${json['questionType'] ?? 'TEXT'}'.toUpperCase(),
    displayOrder: int.tryParse('${json['displayOrder']}') ?? 0,
    isMandatory: json['isMandatory'] == true,
    answer: json['answer'],
    maxLength: int.tryParse('${json['maxLength']}'),
    visibleWhen:
        (json['visibleWhen'] as List? ?? [])
            .whereType<Map>()
            .map(
              (v) => DmwoFieldCondition.fromJson(Map<String, dynamic>.from(v)),
            )
            .toList(),
    dateFormat: json['dateFormat']?.toString(),
    options:
        (json['options'] as List? ?? [])
            .whereType<Map>()
            .map((v) => DmwoFieldOption.fromJson(Map<String, dynamic>.from(v)))
            .toList()
          ..sort(
            (a, b) => (a.displayOrder ?? 0).compareTo(b.displayOrder ?? 0),
          ),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'questionId': questionId,
    'questionText': questionText,
    'questionType': questionType,
    'isMandatory': isMandatory,
    'answer': answer,
    'displayOrder': displayOrder,
    'maxLength': maxLength,
    'visibleWhen': visibleWhen.map((v) => v.toJson()).toList(),
    'dateFormat': dateFormat,
    'options': options.map((v) => v.toJson()).toList(),
  };
}

class DmwoFieldQuestionnaireResponse {
  const DmwoFieldQuestionnaireResponse({
    required this.fields,
    this.statusCode,
    this.statusMessage,
    this.error,
  });
  final List<DmwoFieldQuestion> fields;
  final int? statusCode;
  final String? statusMessage;
  final String? error;
  factory DmwoFieldQuestionnaireResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    final list =
        raw is List
            ? raw
            : raw is Map
            ? (raw['data'] as List? ?? [])
            : const [];
    return DmwoFieldQuestionnaireResponse(
      fields:
          list
              .whereType<Map>()
              .map(
                (e) => DmwoFieldQuestion.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
            ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder)),
      statusCode: int.tryParse('${json['statusCode'] ?? json['status']}'),
      statusMessage: json['statusMessage']?.toString(),
      error: json['error']?.toString(),
    );
  }
}
