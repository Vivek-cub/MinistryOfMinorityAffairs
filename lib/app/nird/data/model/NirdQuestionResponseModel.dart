int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

bool? _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    switch (value.trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
        return true;
      case 'false':
      case '0':
      case 'no':
        return false;
    }
  }
  return null;
}

class NirdQuestionResponseModel {
  NirdQuestionResponseModel({this.statusCode, this.statusMessage, this.data});

  final String? statusCode;
  final String? statusMessage;
  final NirdQuestionDataModel? data;

  factory NirdQuestionResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];
    final Map<String, dynamic>? dataJson;
    if (rawData is Map<String, dynamic>) {
      dataJson = rawData;
    } else if (rawData is Map) {
      dataJson = Map<String, dynamic>.from(rawData);
    } else if (rawData is List) {
      // The units endpoint wraps its matching record in a list, even when
      // the request is filtered by Id. The questionnaire edits one record.
      if (rawData.isEmpty) {
        dataJson = null;
      } else if (rawData.first is Map<String, dynamic>) {
        dataJson = rawData.first as Map<String, dynamic>;
      } else if (rawData.first is Map) {
        dataJson = Map<String, dynamic>.from(rawData.first as Map);
      } else {
        throw const FormatException(
          'Unexpected NIRD details item format in response data list.',
        );
      }
    } else if (rawData == null) {
      dataJson = null;
    } else {
      throw const FormatException('Unexpected NIRD details response format.');
    }

    return NirdQuestionResponseModel(
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage']?.toString(),
      data: dataJson == null ? null : NirdQuestionDataModel.fromJson(dataJson),
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'statusMessage': statusMessage,
    'data': data?.toJson(),
  };
}

class NirdQuestionDataModel {
  NirdQuestionDataModel({
    this.Id,
    this.interviewAgreedConsent,
    this.quoteAnonymousConsent,
    this.photoVideoTaken,
    this.pmjvkProjectOrAssetId,
    this.typeOfProjectOrAsset,
    this.nameOfProjectOrAsset,
    this.locationConfirmedInField,
    this.locationDiffersValue,
    this.implementingUserDepartmentOfficial,
    this.implementingUserDepartmentOfficialConfirmed,
    this.dateOfVisit,
    this.timeOfVisit,
    this.investigator,
    this.sanctionedPurpose,
    this.matchesSanctionedPurpose,
    this.sanctionedPurposeSourceDocumentsChecked,
    this.responsibleDepartmentOfficialRecord,
    this.responsibleDepartmentconfirmedDepartmentOfficialRecord,
    this.responsibleDepartmentStatusSourceDocumentsChecked,
    this.completionHandoverDateFieldConfirmation,
    this.completionHandoverDateSourceDocumentsChecked,
    this.operationalFunctionalStatusSourceDocumentsChecked,
    this.assetExistsAndMatchesPortalDetails,
    this.assetExistsAndMatchesPortalDetailsRemark,
    this.handover,
    this.handoverRamark,
    this.handoverEvidenceFilePath,
    this.completedForSanctionedPurpose,
    this.completedForSanctionedPurposeRemark,
    this.structureServiceSpacesUsable,
    this.structureServiceSpacesUsableRemark,
    this.structureServiceSpacesUsablePhotoPath,
    this.electricityWaterSanitationAvailable,
    this.electricityWaterSanitationAvailableRemark,
    this.electricityWaterSanitationAvailablePhotoPath,
    this.requiredFurniture,
    this.requiredFurnitureRemark,
    this.requiredFurniturePhotoPath,
    this.safeBarrierFreeApplicable,
    this.safeBarrierFreeApplicableRemark,
    this.safeBarrierFreeApplicablePhotoPath,
    this.permanentBilingualBoard,
    this.permanentBilingualRemarks,
    this.permanentBilingualPhotoPath,
    this.enroachmentUnauthorizedUse,
    this.enroachmentUnauthorizedUseRemarks,
    this.enroachmentUnauthorizedUsePhotoPath,
    this.observedQuality,
    this.observedQualityMajorVisibleDefect,
    this.geoCoordinatesLat,
    this.geoCoordinatesLng,
    this.photographExteriorPath,
    this.photographSignagePath,
    this.photographFunctionalAreaPath,
    this.photographUtilitiesPath,
    this.shortVideoPath,
    this.functionalityCurrentStatus,
    this.functionalityCurrentStatusResponseOrEvidence,
    this.actualUseValue,
    this.actualUseSource,
    this.actualUseEvidencePhotoPath,
    this.frequencyUseValue,
    this.frequencyUseSource,
    this.frequenceUseEvidencePhotoPath,
    this.utiliazationAgainstCapacity,
    this.utilizationAgainstCapacitySource,
    this.overallUtilization,
    this.overallUtilizationRemarks,
    this.gapsArray,
    this.beneficiaryFeedback,
    this.catchment,
    this.groupsFacingBarriers,
    this.overallBeneficiaryCoverage,
    this.institutionalHead,
    this.implementingOfficial,
    this.localBody,
    this.assetRelevantToLocalNeed,
    this.workingWell,
    this.limitsAccess,
    this.managementAdequate,
    this.managementAdequateRemark,
    this.actionTaken,
    this.actionRequired,
    this.outcomeContribution,
    this.stakeholderAssesment,
    this.portalToGroundMatch,
    this.sustainability,
    this.overallFinding,
    this.investigatorConsent,
    this.reviewerName,
    this.reviewerDate,
    this.fgdAsset,
    this.fgdDate,
    this.fgdPlace,
    this.fgdFacilitator,
    this.participantsTotal,
    this.participantsWomen,
    this.participantsMen,
    this.participantsMinority,
    this.participantsNonMinority,
    this.groupsRepresented,
    this.consent,
    this.assetRelevantAccessibleToCommunity,
    this.whoUsesRegularly,
    this.functionalAndUsedIntendedPurpose,
    this.changeMadeToAccessQualityTimeOrCost,
    this.managementOrMaintainenceGaps,
    this.correctiveActions,
    this.fgdMainAreaAgreement,
    this.differentOrOpposingViews,
    this.mostImportantReportedOutcome,
    this.mostImportantBarrier,
    this.priorityAction1,
    this.priorityAction2,
    this.fgdConducted,
    this.facilitatorSignature,
    this.status,
    this.tool1Submitted,
    this.tool2Submitted,
    this.createdAt,
    this.updatedAt,
    this.operationalFunctionalOfficialRecord,
    this.completeHandoverOfficialRecord,
    this.completeHandoverCompletionDate,
  });

  final String? Id;
  final bool? interviewAgreedConsent;
  final bool? quoteAnonymousConsent;
  final String? photoVideoTaken;
  final String? pmjvkProjectOrAssetId;
  final String? typeOfProjectOrAsset;
  final String? nameOfProjectOrAsset;
  final bool? locationConfirmedInField;
  final String? locationDiffersValue;
  final String? implementingUserDepartmentOfficial;
  final bool? implementingUserDepartmentOfficialConfirmed;
  final String? dateOfVisit;
  final String? timeOfVisit;
  final String? investigator;
  final String? sanctionedPurpose;
  final String? matchesSanctionedPurpose;
  final String? sanctionedPurposeSourceDocumentsChecked;
  final String? responsibleDepartmentOfficialRecord;
  final String? responsibleDepartmentconfirmedDepartmentOfficialRecord;
  final String? responsibleDepartmentStatusSourceDocumentsChecked;
  final String? completionHandoverDateFieldConfirmation;
  final String? completionHandoverDateSourceDocumentsChecked;
  final String? operationalFunctionalStatusSourceDocumentsChecked;
  final String? assetExistsAndMatchesPortalDetails;
  final String? assetExistsAndMatchesPortalDetailsRemark;
  final String? handover;
  final String? handoverRamark;
  final String? handoverEvidenceFilePath;
  final String? completedForSanctionedPurpose;
  final String? completedForSanctionedPurposeRemark;
  final String? structureServiceSpacesUsable;
  final String? structureServiceSpacesUsableRemark;
  final String? structureServiceSpacesUsablePhotoPath;
  final String? electricityWaterSanitationAvailable;
  final String? electricityWaterSanitationAvailableRemark;
  final String? electricityWaterSanitationAvailablePhotoPath;
  final String? requiredFurniture;
  final String? requiredFurnitureRemark;
  final String? requiredFurniturePhotoPath;
  final String? safeBarrierFreeApplicable;
  final String? safeBarrierFreeApplicableRemark;
  final String? safeBarrierFreeApplicablePhotoPath;
  final String? permanentBilingualBoard;
  final String? permanentBilingualRemarks;
  final String? permanentBilingualPhotoPath;
  final String? enroachmentUnauthorizedUse;
  final String? enroachmentUnauthorizedUseRemarks;
  final String? enroachmentUnauthorizedUsePhotoPath;
  final String? observedQuality;
  final String? observedQualityMajorVisibleDefect;
  final String? geoCoordinatesLat;
  final String? geoCoordinatesLng;
  final String? photographExteriorPath;
  final String? photographSignagePath;
  final String? photographFunctionalAreaPath;
  final String? photographUtilitiesPath;
  final String? shortVideoPath;
  final String? functionalityCurrentStatus;
  final String? functionalityCurrentStatusResponseOrEvidence;
  final String? actualUseValue;
  final String? actualUseSource;
  final String? actualUseEvidencePhotoPath;
  final String? frequencyUseValue;
  final String? frequencyUseSource;
  final String? frequenceUseEvidencePhotoPath;
  final String? utiliazationAgainstCapacity;
  final String? utilizationAgainstCapacitySource;
  final String? overallUtilization;
  final String? overallUtilizationRemarks;
  final List<NirdGapModel>? gapsArray;
  final List<NirdBeneficiaryFeedbackModel>? beneficiaryFeedback;
  final String? catchment;
  final String? groupsFacingBarriers;
  final String? overallBeneficiaryCoverage;
  final String? institutionalHead;
  final String? implementingOfficial;
  final String? localBody;
  final String? assetRelevantToLocalNeed;
  final String? workingWell;
  final String? limitsAccess;
  final String? managementAdequate;
  final String? managementAdequateRemark;
  final String? actionTaken;
  final String? actionRequired;
  final String? outcomeContribution;
  final String? stakeholderAssesment;
  final String? portalToGroundMatch;
  final String? sustainability;
  final String? overallFinding;
  final bool? investigatorConsent;
  final String? reviewerName;
  final String? reviewerDate;
  final String? fgdAsset;
  final String? fgdDate;
  final String? fgdPlace;
  final String? fgdFacilitator;
  final int? participantsTotal;
  final int? participantsWomen;
  final int? participantsMen;
  final int? participantsMinority;
  final int? participantsNonMinority;
  final String? groupsRepresented;
  final String? consent;
  final String? assetRelevantAccessibleToCommunity;
  final String? whoUsesRegularly;
  final String? functionalAndUsedIntendedPurpose;
  final String? changeMadeToAccessQualityTimeOrCost;
  final String? managementOrMaintainenceGaps;
  final String? correctiveActions;
  final String? fgdMainAreaAgreement;
  final String? differentOrOpposingViews;
  final String? mostImportantReportedOutcome;
  final String? mostImportantBarrier;
  final String? priorityAction1;
  final String? priorityAction2;
  final bool? fgdConducted;
  final bool? facilitatorSignature;
  final String? status;
  final bool? tool1Submitted;
  final bool? tool2Submitted;
  final String? createdAt;
  final String? updatedAt;
  final String? operationalFunctionalOfficialRecord;
  final String? completeHandoverOfficialRecord;
  final String? completeHandoverCompletionDate;

  factory NirdQuestionDataModel.fromJson(Map<String, dynamic> json) {
    return NirdQuestionDataModel(
      Id: json['Id']?.toString(),
      interviewAgreedConsent: _asBool(json['interviewAgreedConsent']),
      quoteAnonymousConsent: _asBool(json['quoteAnonymousConsent']),
      photoVideoTaken: json['photoVideoTaken']?.toString(),
      pmjvkProjectOrAssetId: json['pmjvkProjectOrAssetId']?.toString(),
      typeOfProjectOrAsset: json['typeOfProjectOrAsset']?.toString(),
      nameOfProjectOrAsset: json['nameOfProjectOrAsset']?.toString(),
      locationConfirmedInField: _asBool(json['locationConfirmedInField']),
      locationDiffersValue: json['locationDiffersValue']?.toString(),
      implementingUserDepartmentOfficial:
          json['implementingUserDepartmentOfficial']?.toString(),
      implementingUserDepartmentOfficialConfirmed: _asBool(
        json['implementingUserDepartmentOfficialConfirmed'],
      ),
      dateOfVisit: json['dateOfVisit']?.toString(),
      timeOfVisit: json['timeOfVisit']?.toString(),
      investigator: json['investigator']?.toString(),
      sanctionedPurpose: json['sanctionedPurpose']?.toString(),
      matchesSanctionedPurpose: json['matchesSanctionedPurpose']?.toString(),
      sanctionedPurposeSourceDocumentsChecked:
          json['sanctionedPurposeSourceDocumentsChecked']?.toString(),
      responsibleDepartmentOfficialRecord:
          json['responsibleDepartmentOfficialRecord']?.toString(),
      responsibleDepartmentconfirmedDepartmentOfficialRecord:
          json['responsibleDepartmentconfirmedDepartmentOfficialRecord']
              ?.toString(),
      responsibleDepartmentStatusSourceDocumentsChecked:
          json['responsibleDepartmentStatusSourceDocumentsChecked']?.toString(),
      completionHandoverDateFieldConfirmation:
          json['completionHandoverDateFieldConfirmation']?.toString(),
      completionHandoverDateSourceDocumentsChecked:
          json['completionHandoverDateSourceDocumentsChecked']?.toString(),
      operationalFunctionalStatusSourceDocumentsChecked:
          json['operationalFunctionalStatusSourceDocumentsChecked']?.toString(),
      assetExistsAndMatchesPortalDetails:
          json['assetExistsAndMatchesPortalDetails']?.toString(),
      assetExistsAndMatchesPortalDetailsRemark:
          json['assetExistsAndMatchesPortalDetailsRemark']?.toString(),
      handover: json['handover']?.toString(),
      handoverRamark: json['handoverRamark']?.toString(),
      handoverEvidenceFilePath: json['handoverEvidenceFilePath']?.toString(),
      completedForSanctionedPurpose:
          json['completedForSanctionedPurpose']?.toString(),
      completedForSanctionedPurposeRemark:
          json['completedForSanctionedPurposeRemark']?.toString(),
      structureServiceSpacesUsable:
          json['structureServiceSpacesUsable']?.toString(),
      structureServiceSpacesUsableRemark:
          json['structureServiceSpacesUsableRemark']?.toString(),
      structureServiceSpacesUsablePhotoPath:
          json['structureServiceSpacesUsablePhotoPath']?.toString(),
      electricityWaterSanitationAvailable:
          json['electricityWaterSanitationAvailable']?.toString(),
      electricityWaterSanitationAvailableRemark:
          json['electricityWaterSanitationAvailableRemark']?.toString(),
      electricityWaterSanitationAvailablePhotoPath:
          json['electricityWaterSanitationAvailablePhotoPath']?.toString(),
      requiredFurniture: json['requiredFurniture']?.toString(),
      requiredFurnitureRemark: json['requiredFurnitureRemark']?.toString(),
      requiredFurniturePhotoPath:
          json['requiredFurniturePhotoPath']?.toString(),
      safeBarrierFreeApplicable: json['safeBarrierFreeApplicable']?.toString(),
      safeBarrierFreeApplicableRemark:
          json['safeBarrierFreeApplicableRemark']?.toString(),
      safeBarrierFreeApplicablePhotoPath:
          json['safeBarrierFreeApplicablePhotoPath']?.toString(),
      permanentBilingualBoard: json['permanentBilingualBoard']?.toString(),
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
      observedQualityMajorVisibleDefect:
          json['observedQualityMajorVisibleDefect']?.toString(),
      geoCoordinatesLat: json['geoCoordinatesLat']?.toString(),
      geoCoordinatesLng: json['geoCoordinatesLng']?.toString(),
      photographExteriorPath: json['photographExteriorPath']?.toString(),
      photographSignagePath: json['photographSignagePath']?.toString(),
      photographFunctionalAreaPath:
          json['photographFunctionalAreaPath']?.toString(),
      photographUtilitiesPath: json['photographUtilitiesPath']?.toString(),
      shortVideoPath: json['shortVideoPath']?.toString(),
      functionalityCurrentStatus:
          json['functionalityCurrentStatus']?.toString(),
      functionalityCurrentStatusResponseOrEvidence:
          json['functionalityCurrentStatusResponseOrEvidence']?.toString(),
      actualUseValue: json['actualUseValue']?.toString(),
      actualUseSource: json['actualUseSource']?.toString(),
      actualUseEvidencePhotoPath:
          json['actualUseEvidencePhotoPath']?.toString(),
      frequencyUseValue: json['frequencyUseValue']?.toString(),
      frequencyUseSource: json['frequencyUseSource']?.toString(),
      frequenceUseEvidencePhotoPath:
          json['frequenceUseEvidencePhotoPath']?.toString(),
      utiliazationAgainstCapacity:
          json['utiliazationAgainstCapacity']?.toString(),
      utilizationAgainstCapacitySource:
          json['utilizationAgainstCapacitySource']?.toString(),
      overallUtilization: json['overallUtilization']?.toString(),
      overallUtilizationRemarks: json['overallUtilizationRemarks']?.toString(),
      gapsArray:
          (json['gapsArray'] as List<dynamic>?)
              ?.map((e) => NirdGapModel.fromJson(e as Map<String, dynamic>))
              .toList(),
      beneficiaryFeedback:
          (json['beneficiaryFeedback'] as List<dynamic>?)
              ?.map(
                (e) => NirdBeneficiaryFeedbackModel.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
      catchment: json['catchment']?.toString(),
      groupsFacingBarriers: json['groupsFacingBarriers']?.toString(),
      overallBeneficiaryCoverage:
          json['overallBeneficiaryCoverage']?.toString(),
      institutionalHead: json['institutionalHead']?.toString(),
      implementingOfficial: json['implementingOfficial']?.toString(),
      localBody: json['localBody']?.toString(),
      assetRelevantToLocalNeed: json['assetRelevantToLocalNeed']?.toString(),
      workingWell: json['workingWell']?.toString(),
      limitsAccess: json['limitsAccess']?.toString(),
      managementAdequate: json['managementAdequate']?.toString(),
      managementAdequateRemark: json['managementAdequateRemark']?.toString(),
      actionTaken: json['actionTaken']?.toString(),
      actionRequired: json['actionRequired']?.toString(),
      outcomeContribution: json['outcomeContribution']?.toString(),
      stakeholderAssesment: json['stakeholderAssesment']?.toString(),
      portalToGroundMatch: json['portalToGroundMatch']?.toString(),
      sustainability: json['sustainability']?.toString(),
      overallFinding: json['overallFinding']?.toString(),
      investigatorConsent: _asBool(json['investigatorConsent']),
      reviewerName: json['reviewerName']?.toString(),
      reviewerDate: json['reviewerDate']?.toString(),
      fgdAsset: json['fgdAsset']?.toString(),
      fgdDate: json['fgdDate']?.toString(),
      fgdPlace: json['fgdPlace']?.toString(),
      fgdFacilitator: json['fgdFacilitator']?.toString(),
      participantsTotal: _asInt(json['participantsTotal']),
      participantsWomen: _asInt(json['participantsWomen']),
      participantsMen: _asInt(json['participantsMen']),
      participantsMinority: _asInt(json['participantsMinority']),
      participantsNonMinority: _asInt(json['participantsNonMinority']),
      groupsRepresented: json['groupsRepresented']?.toString(),
      consent: json['consent']?.toString(),
      assetRelevantAccessibleToCommunity:
          json['assetRelevantAccessibleToCommunity']?.toString(),
      whoUsesRegularly: json['whoUsesRegularly']?.toString(),
      functionalAndUsedIntendedPurpose:
          json['functionalAndUsedIntendedPurpose']?.toString(),
      changeMadeToAccessQualityTimeOrCost:
          json['changeMadeToAccessQualityTimeOrCost']?.toString(),
      managementOrMaintainenceGaps:
          json['managementOrMaintainenceGaps']?.toString(),
      correctiveActions: json['correctiveActions']?.toString(),
      fgdMainAreaAgreement: json['fgdMainAreaAgreement']?.toString(),
      differentOrOpposingViews: json['differentOrOpposingViews']?.toString(),
      mostImportantReportedOutcome:
          json['mostImportantReportedOutcome']?.toString(),
      mostImportantBarrier: json['mostImportantBarrier']?.toString(),
      priorityAction1: json['priorityAction1']?.toString(),
      priorityAction2: json['priorityAction2']?.toString(),
      fgdConducted: _asBool(json['fgdConducted']),
      facilitatorSignature: _asBool(json['facilitatorSignature']),
      status: json['status']?.toString(),
      tool1Submitted: _asBool(json['tool1Submitted']),
      tool2Submitted: _asBool(json['tool2Submitted']),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      operationalFunctionalOfficialRecord:
          json['operationalFunctionalOfficialRecord']?.toString(),

      completeHandoverOfficialRecord:
          json['completeHandoverOfficialRecord']?.toString(),

      completeHandoverCompletionDate:
          json['completeHandoverCompletionDate']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'Id': Id,
    'interviewAgreedConsent': interviewAgreedConsent,
    'quoteAnonymousConsent': quoteAnonymousConsent,
    'photoVideoTaken': photoVideoTaken,
    'pmjvkProjectOrAssetId': pmjvkProjectOrAssetId,
    'typeOfProjectOrAsset': typeOfProjectOrAsset,
    'nameOfProjectOrAsset': nameOfProjectOrAsset,
    'locationConfirmedInField': locationConfirmedInField,
    'locationDiffersValue': locationDiffersValue,
    'implementingUserDepartmentOfficial': implementingUserDepartmentOfficial,
    'implementingUserDepartmentOfficialConfirmed':
        implementingUserDepartmentOfficialConfirmed,
    'dateOfVisit': dateOfVisit,
    'timeOfVisit': timeOfVisit,
    'investigator': investigator,
    'sanctionedPurpose': sanctionedPurpose,
    'matchesSanctionedPurpose': matchesSanctionedPurpose,
    'sanctionedPurposeSourceDocumentsChecked':
        sanctionedPurposeSourceDocumentsChecked,
    'responsibleDepartmentOfficialRecord': responsibleDepartmentOfficialRecord,
    'responsibleDepartmentconfirmedDepartmentOfficialRecord':
        responsibleDepartmentconfirmedDepartmentOfficialRecord,
    'responsibleDepartmentStatusSourceDocumentsChecked':
        responsibleDepartmentStatusSourceDocumentsChecked,
    'completionHandoverDateFieldConfirmation':
        completionHandoverDateFieldConfirmation,
    'completionHandoverDateSourceDocumentsChecked':
        completionHandoverDateSourceDocumentsChecked,
    'operationalFunctionalStatusSourceDocumentsChecked':
        operationalFunctionalStatusSourceDocumentsChecked,
    'assetExistsAndMatchesPortalDetails': assetExistsAndMatchesPortalDetails,
    'assetExistsAndMatchesPortalDetailsRemark':
        assetExistsAndMatchesPortalDetailsRemark,
    'handover': handover,
    'handoverRamark': handoverRamark,
    'handoverEvidenceFilePath': handoverEvidenceFilePath,
    'completedForSanctionedPurpose': completedForSanctionedPurpose,
    'completedForSanctionedPurposeRemark': completedForSanctionedPurposeRemark,
    'structureServiceSpacesUsable': structureServiceSpacesUsable,
    'structureServiceSpacesUsableRemark': structureServiceSpacesUsableRemark,
    'structureServiceSpacesUsablePhotoPath':
        structureServiceSpacesUsablePhotoPath,
    'electricityWaterSanitationAvailable': electricityWaterSanitationAvailable,
    'electricityWaterSanitationAvailableRemark':
        electricityWaterSanitationAvailableRemark,
    'electricityWaterSanitationAvailablePhotoPath':
        electricityWaterSanitationAvailablePhotoPath,
    'requiredFurniture': requiredFurniture,
    'requiredFurnitureRemark': requiredFurnitureRemark,
    'requiredFurniturePhotoPath': requiredFurniturePhotoPath,
    'safeBarrierFreeApplicable': safeBarrierFreeApplicable,
    'safeBarrierFreeApplicableRemark': safeBarrierFreeApplicableRemark,
    'safeBarrierFreeApplicablePhotoPath': safeBarrierFreeApplicablePhotoPath,
    'permanentBilingualBoard': permanentBilingualBoard,
    'permanentBilingualRemarks': permanentBilingualRemarks,
    'permanentBilingualPhotoPath': permanentBilingualPhotoPath,
    'enroachmentUnauthorizedUse': enroachmentUnauthorizedUse,
    'enroachmentUnauthorizedUseRemarks': enroachmentUnauthorizedUseRemarks,
    'enroachmentUnauthorizedUsePhotoPath': enroachmentUnauthorizedUsePhotoPath,
    'observedQuality': observedQuality,
    'observedQualityMajorVisibleDefect': observedQualityMajorVisibleDefect,
    'geoCoordinatesLat': geoCoordinatesLat,
    'geoCoordinatesLng': geoCoordinatesLng,
    'photographExteriorPath': photographExteriorPath,
    'photographSignagePath': photographSignagePath,
    'photographFunctionalAreaPath': photographFunctionalAreaPath,
    'photographUtilitiesPath': photographUtilitiesPath,
    'shortVideoPath': shortVideoPath,
    'functionalityCurrentStatus': functionalityCurrentStatus,
    'functionalityCurrentStatusResponseOrEvidence':
        functionalityCurrentStatusResponseOrEvidence,
    'actualUseValue': actualUseValue,
    'actualUseSource': actualUseSource,
    'actualUseEvidencePhotoPath': actualUseEvidencePhotoPath,
    'frequencyUseValue': frequencyUseValue,
    'frequencyUseSource': frequencyUseSource,
    'frequenceUseEvidencePhotoPath': frequenceUseEvidencePhotoPath,
    'utiliazationAgainstCapacity': utiliazationAgainstCapacity,
    'utilizationAgainstCapacitySource': utilizationAgainstCapacitySource,
    'overallUtilization': overallUtilization,
    'overallUtilizationRemarks': overallUtilizationRemarks,
    'gapsArray': gapsArray?.map((e) => e.toJson()).toList(),
    'beneficiaryFeedback': beneficiaryFeedback?.map((e) => e.toJson()).toList(),
    'catchment': catchment,
    'groupsFacingBarriers': groupsFacingBarriers,
    'overallBeneficiaryCoverage': overallBeneficiaryCoverage,
    'institutionalHead': institutionalHead,
    'implementingOfficial': implementingOfficial,
    'localBody': localBody,
    'assetRelevantToLocalNeed': assetRelevantToLocalNeed,
    'workingWell': workingWell,
    'limitsAccess': limitsAccess,
    'managementAdequate': managementAdequate,
    'managementAdequateRemark': managementAdequateRemark,
    'actionTaken': actionTaken,
    'actionRequired': actionRequired,
    'outcomeContribution': outcomeContribution,
    'stakeholderAssesment': stakeholderAssesment,
    'portalToGroundMatch': portalToGroundMatch,
    'sustainability': sustainability,
    'overallFinding': overallFinding,
    'investigatorConsent': investigatorConsent,
    'reviewerName': reviewerName,
    'reviewerDate': reviewerDate,
    'fgdAsset': fgdAsset,
    'fgdDate': fgdDate,
    'fgdPlace': fgdPlace,
    'fgdFacilitator': fgdFacilitator,
    'participantsTotal': participantsTotal,
    'participantsWomen': participantsWomen,
    'participantsMen': participantsMen,
    'participantsMinority': participantsMinority,
    'participantsNonMinority': participantsNonMinority,
    'groupsRepresented': groupsRepresented,
    'consent': consent,
    'assetRelevantAccessibleToCommunity': assetRelevantAccessibleToCommunity,
    'whoUsesRegularly': whoUsesRegularly,
    'functionalAndUsedIntendedPurpose': functionalAndUsedIntendedPurpose,
    'changeMadeToAccessQualityTimeOrCost': changeMadeToAccessQualityTimeOrCost,
    'managementOrMaintainenceGaps': managementOrMaintainenceGaps,
    'correctiveActions': correctiveActions,
    'fgdMainAreaAgreement': fgdMainAreaAgreement,
    'differentOrOpposingViews': differentOrOpposingViews,
    'mostImportantReportedOutcome': mostImportantReportedOutcome,
    'mostImportantBarrier': mostImportantBarrier,
    'priorityAction1': priorityAction1,
    'priorityAction2': priorityAction2,
    'fgdConducted': fgdConducted,
    'facilitatorSignature': facilitatorSignature,
    'status': status,
    'tool1Submitted': tool1Submitted,
    'tool2Submitted': tool2Submitted,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'operationalFunctionalOfficialRecord': operationalFunctionalOfficialRecord,

    'completeHandoverOfficialRecord': completeHandoverOfficialRecord,

    'completeHandoverCompletionDate': completeHandoverCompletionDate,
  };
}

class NirdGapModel {
  NirdGapModel({this.gap, this.key, this.remark});

  final String? gap;
  final String? key;
  final String? remark;

  factory NirdGapModel.fromJson(Map<String, dynamic> json) => NirdGapModel(
    gap: json['gap']?.toString(),
    key: json['key']?.toString(),
    remark: json['remark']?.toString(),
  );

  Map<String, dynamic> toJson() => {'gap': gap, 'key': key, 'remark': remark};
}

class NirdBeneficiaryFeedbackModel {
  NirdBeneficiaryFeedbackModel({
    this.code,
    this.before,
    this.gender,
    this.rating,
    this.service,
    this.ageGroup,
    this.improved,
    this.minority,
    this.frequency,
    this.difficulty,
    this.disability,
    this.improvement,
    this.reducedCost,
    this.distanceUnit,
    this.difficultyWhy,
    this.distanceValue,
    this.ifUnavailable,
    this.reducedDetail,
    this.statementPath,
    this.improvedDetail,
    this.difficultyOther,
  });

  final String? code;
  final String? before;
  final String? gender;
  final String? rating;
  final String? service;
  final String? ageGroup;
  final String? improved;
  final String? minority;
  final String? frequency;
  final List<String>? difficulty;
  final String? disability;
  final String? improvement;
  final String? reducedCost;
  final String? distanceUnit;
  final String? difficultyWhy;
  final String? distanceValue;
  final String? ifUnavailable;
  final String? reducedDetail;
  final String? statementPath;
  final String? improvedDetail;
  final String? difficultyOther;

  factory NirdBeneficiaryFeedbackModel.fromJson(Map<String, dynamic> json) =>
      NirdBeneficiaryFeedbackModel(
        code: json['code']?.toString(),
        before: json['before']?.toString(),
        gender: json['gender']?.toString(),
        rating: json['rating']?.toString(),
        service: json['service']?.toString(),
        ageGroup: json['ageGroup']?.toString(),
        improved: json['improved']?.toString(),
        minority: json['minority']?.toString(),
        frequency: json['frequency']?.toString(),
        difficulty:
            (json['difficulty'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList(),
        disability: json['disability']?.toString(),
        improvement: json['improvement']?.toString(),
        reducedCost: json['reducedCost']?.toString(),
        distanceUnit: json['distanceUnit']?.toString(),
        difficultyWhy: json['difficultyWhy']?.toString(),
        distanceValue: json['distanceValue']?.toString(),
        ifUnavailable: json['ifUnavailable']?.toString(),
        reducedDetail: json['reducedDetail']?.toString(),
        statementPath: json['statementPath']?.toString(),
        improvedDetail: json['improvedDetail']?.toString(),
        difficultyOther: json['difficultyOther']?.toString(),
      );

  Map<String, dynamic> toJson() => {
    'code': code,
    'before': before,
    'gender': gender,
    'rating': rating,
    'service': service,
    'ageGroup': ageGroup,
    'improved': improved,
    'minority': minority,
    'frequency': frequency,
    'difficulty': difficulty,
    'disability': disability,
    'improvement': improvement,
    'reducedCost': reducedCost,
    'distanceUnit': distanceUnit,
    'difficultyWhy': difficultyWhy,
    'distanceValue': distanceValue,
    'ifUnavailable': ifUnavailable,
    'reducedDetail': reducedDetail,
    'statementPath': statementPath,
    'improvedDetail': improvedDetail,
    'difficultyOther': difficultyOther,
  };
}
