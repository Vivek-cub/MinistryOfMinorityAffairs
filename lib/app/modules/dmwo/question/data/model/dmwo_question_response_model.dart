class DMWOQuestionResponseModel {
  String? statusCode;
  String? statusMessage;
  String? error;
  DMWOQuestionDataModel? data;

  DMWOQuestionResponseModel({
    this.statusCode,
    this.statusMessage,
    this.error,
    this.data,
  });

  factory DMWOQuestionResponseModel.fromJson(Map<String, dynamic> json) {
    return DMWOQuestionResponseModel(
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage']?.toString(),
      error: json['error']?.toString(),
      data:
          json['data'] is Map<String, dynamic>
              ? DMWOQuestionDataModel.fromJson(
                json['data'] as Map<String, dynamic>,
              )
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'statusMessage': statusMessage,
      'error': error,
      'data': data?.toJson(),
    };
  }
}

class DMWOQuestionDataModel {
  /// Keeps questionnaire fields that are present in the API response but are
  /// not represented by this legacy typed model (the DMWO form shares the
  /// NIRD questionnaire field names).
  Map<String, dynamic> extraFields = <String, dynamic>{};
  String? id;
  String? unitId;
  String? sanctionedPurpose;
  String? responsibleDepartment;
  String? locationSourceDocumentsChecked;
  String? handoverDate;
  String? operationalStatus;

  String? structureServiceSpaceUsable;
  String? structureServiceSpaceUsableRemarks;
  String? structureServciceSpaceUsablePhotoPath;

  String? electricityAvailable;
  String? electricityAvailableRemarks;
  String? electricityAvailablePhotoPath;

  String? requiredFurniture;
  String? requiredFurnitureRemarks;
  String? requiredFurniturePhotoPath;

  String? safeBarrierFree;
  String? safeBarrierFreeRemarks;
  String? safeBarrierFreePhotoPath;

  String? permanentBilingual;
  String? permanentBilingualRemarks;
  String? permanentBilingualPhotoPath;

  String? enroachmentUnauthorizedUse;
  String? enroachmentUnauthorizedUseRemarks;
  String? enroachmentUnauthorizedUsePhotoPath;

  String? observedQuality;
  String? observedQualityRemarks;

  double? latitude;
  double? longitude;

  String? currentStatus;
  String? responseOrEvidence;
  String? actualUseValue;
  String? actualUseSource;
  String? actualUsePhotoPath;
  String? overallUtilisation;

  List<DMWOGapModel>? gapsArray;

  bool? tool1Submitted;
  bool? tool2Submitted;

  DateTime? createdAt;
  DateTime? updatedAt;

  DMWOQuestionDataModel({
    this.id,
    this.unitId,
    this.sanctionedPurpose,
    this.responsibleDepartment,
    this.locationSourceDocumentsChecked,
    this.handoverDate,
    this.operationalStatus,
    this.structureServiceSpaceUsable,
    this.structureServiceSpaceUsableRemarks,
    this.structureServciceSpaceUsablePhotoPath,
    this.electricityAvailable,
    this.electricityAvailableRemarks,
    this.electricityAvailablePhotoPath,
    this.requiredFurniture,
    this.requiredFurnitureRemarks,
    this.requiredFurniturePhotoPath,
    this.safeBarrierFree,
    this.safeBarrierFreeRemarks,
    this.safeBarrierFreePhotoPath,
    this.permanentBilingual,
    this.permanentBilingualRemarks,
    this.permanentBilingualPhotoPath,
    this.enroachmentUnauthorizedUse,
    this.enroachmentUnauthorizedUseRemarks,
    this.enroachmentUnauthorizedUsePhotoPath,
    this.observedQuality,
    this.observedQualityRemarks,
    this.latitude,
    this.longitude,
    this.currentStatus,
    this.responseOrEvidence,
    this.actualUseValue,
    this.actualUseSource,
    this.actualUsePhotoPath,
    this.overallUtilisation,
    this.gapsArray,
    this.tool1Submitted,
    this.tool2Submitted,
    this.createdAt,
    this.updatedAt,
  });

  factory DMWOQuestionDataModel.fromJson(Map<String, dynamic> json) {
    final model = DMWOQuestionDataModel(
      id: json['Id']?.toString(),
      unitId: json['unitId']?.toString(),
      sanctionedPurpose: json['sanctionedPurpose']?.toString(),
      responsibleDepartment: json['responsibleDepartment']?.toString(),
      locationSourceDocumentsChecked:
          json['locationSourceDocumentsChecked']?.toString(),
      handoverDate: json['handoverDate']?.toString(),
      operationalStatus: json['operationalStatus']?.toString(),

      structureServiceSpaceUsable:
          json['structureServiceSpaceUsable']?.toString(),
      structureServiceSpaceUsableRemarks:
          json['structureServiceSpaceUsableRemarks']?.toString(),
      structureServciceSpaceUsablePhotoPath:
          json['structureServciceSpaceUsablePhotoPath']?.toString(),

      electricityAvailable: json['electricityAvailable']?.toString(),
      electricityAvailableRemarks:
          json['electricityAvailableRemarks']?.toString(),
      electricityAvailablePhotoPath:
          json['electricityAvailablePhotoPath']?.toString(),

      requiredFurniture: json['requiredFurniture']?.toString(),
      requiredFurnitureRemarks: json['requiredFurnitureRemarks']?.toString(),
      requiredFurniturePhotoPath:
          json['requiredFurniturePhotoPath']?.toString(),

      safeBarrierFree: json['safeBarrierFree']?.toString(),
      safeBarrierFreeRemarks: json['safeBarrierFreeRemarks']?.toString(),
      safeBarrierFreePhotoPath: json['safeBarrierFreePhotoPath']?.toString(),

      permanentBilingual: json['permanentBilingual']?.toString(),
      permanentBilingualRemarks: json['permanentBilingualRemarks']?.toString(),
      permanentBilingualPhotoPath:
          json['permanentBilingualPhotoPath']?.toString(),

      enroachmentUnauthorizedUse:
          json['enroachmentUnauthorizedUse']?.toString(),
      enroachmentUnauthorizedUseRemarks:
          json['enroachmentUnauthorizedUseRemarks']?.toString(),
      enroachmentUnauthorizedUsePhotoPath:
          json['enroachmentUnauthorizedUsePhotoPath']?.toString(),

      observedQuality: json['observedQuality']?.toString(),
      observedQualityRemarks: json['observedQualityRemarks']?.toString(),

      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),

      currentStatus: json['currentStatus']?.toString(),
      responseOrEvidence: json['responseOrEvidence']?.toString(),
      actualUseValue: json['actualUseValue']?.toString(),
      actualUseSource: json['actualUseSource']?.toString(),
      actualUsePhotoPath: json['actualUsePhotoPath']?.toString(),
      overallUtilisation: json['overallUtilisation']?.toString(),

      gapsArray: (json['gapsArray'] as List<dynamic>?)
          ?.map((e) {
            if (e is DMWOGapModel) return e;
            if (e is Map<String, dynamic>) return DMWOGapModel.fromJson(e);
            if (e is Map) {
              return DMWOGapModel.fromJson(Map<String, dynamic>.from(e));
            }
            return null;
          })
          .whereType<DMWOGapModel>()
          .toList(),

      tool1Submitted: json['tool1Submitted'],
      tool2Submitted: json['tool2Submitted'],

      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    );
    final modeledKeys = model.toJson().keys.toSet();
    model.extraFields = Map<String, dynamic>.fromEntries(
      json.entries.where((entry) => !modeledKeys.contains(entry.key)),
    );
    return model;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      ...extraFields,
      'Id': id,
      'unitId': unitId,
      'sanctionedPurpose': sanctionedPurpose,
      'responsibleDepartment': responsibleDepartment,
      'locationSourceDocumentsChecked': locationSourceDocumentsChecked,
      'handoverDate': handoverDate,
      'operationalStatus': operationalStatus,
      'structureServiceSpaceUsable': structureServiceSpaceUsable,
      'structureServiceSpaceUsableRemarks': structureServiceSpaceUsableRemarks,
      'structureServciceSpaceUsablePhotoPath':
          structureServciceSpaceUsablePhotoPath,
      'electricityAvailable': electricityAvailable,
      'electricityAvailableRemarks': electricityAvailableRemarks,
      'electricityAvailablePhotoPath': electricityAvailablePhotoPath,
      'requiredFurniture': requiredFurniture,
      'requiredFurnitureRemarks': requiredFurnitureRemarks,
      'requiredFurniturePhotoPath': requiredFurniturePhotoPath,
      'safeBarrierFree': safeBarrierFree,
      'safeBarrierFreeRemarks': safeBarrierFreeRemarks,
      'safeBarrierFreePhotoPath': safeBarrierFreePhotoPath,
      'permanentBilingual': permanentBilingual,
      'permanentBilingualRemarks': permanentBilingualRemarks,
      'permanentBilingualPhotoPath': permanentBilingualPhotoPath,
      'enroachmentUnauthorizedUse': enroachmentUnauthorizedUse,
      'enroachmentUnauthorizedUseRemarks': enroachmentUnauthorizedUseRemarks,
      'enroachmentUnauthorizedUsePhotoPath':
          enroachmentUnauthorizedUsePhotoPath,
      'observedQuality': observedQuality,
      'observedQualityRemarks': observedQualityRemarks,
      'latitude': latitude,
      'longitude': longitude,
      'currentStatus': currentStatus,
      'responseOrEvidence': responseOrEvidence,
      'actualUseValue': actualUseValue,
      'actualUseSource': actualUseSource,
      'actualUsePhotoPath': actualUsePhotoPath,
      'overallUtilisation': overallUtilisation,
      'gapsArray': gapsArray?.map((gap) => gap.toJson()).toList(),
      'tool1Submitted': tool1Submitted,
      'tool2Submitted': tool2Submitted,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class DMWOGapModel {
  DMWOGapModel({this.gap, this.key, this.remark});

  final String? gap;
  final String? key;
  final String? remark;

  factory DMWOGapModel.fromJson(Map<String, dynamic> json) => DMWOGapModel(
    gap: json['gap']?.toString(),
    key: json['key']?.toString(),
    remark: json['remark']?.toString(),
  );

  Map<String, dynamic> toJson() => {'gap': gap, 'key': key, 'remark': remark};
}
