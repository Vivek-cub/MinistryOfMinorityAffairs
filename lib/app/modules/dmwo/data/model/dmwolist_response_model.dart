class DMWOListResponseModel {
  final String? statusCode;
  final String? statusMessage;
  final DMWOListDataModel? data;

  const DMWOListResponseModel({this.statusCode, this.statusMessage, this.data});

  factory DMWOListResponseModel.fromJson(Map<String, dynamic> json) {
    return DMWOListResponseModel(
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage']?.toString(),
      data:
          json['data'] is Map<String, dynamic>
              ? DMWOListDataModel.fromJson(
                Map<String, dynamic>.from(json['data']),
              )
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'statusMessage': statusMessage,
    'data': data?.toJson(),
  };
}

class DMWOListDataModel {
  final List<DMWOProjectModel> data;
  final int? page;
  final int? limit;
  final int? total;
  final int? totalPages;

  const DMWOListDataModel({
    this.data = const [],
    this.page,
    this.limit,
    this.total,
    this.totalPages,
  });

  factory DMWOListDataModel.fromJson(Map<String, dynamic> json) {
    return DMWOListDataModel(
      data:
          (json['data'] as List? ?? [])
              .whereType<Map>()
              .map(
                (item) =>
                    DMWOProjectModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
      page: _toInt(json['page']),
      limit: _toInt(json['limit']),
      total: _toInt(json['total']),
      totalPages: _toInt(json['totalPages']),
    );
  }

  Map<String, dynamic> toJson() => {
    'data': data.map((item) => item.toJson()).toList(),
    'page': page,
    'limit': limit,
    'total': total,
    'totalPages': totalPages,
  };
}

class DMWOProjectModel {
  final String? id;
  final String? unitCode;
  final String? titleOrProjectName;
  final int? isPmjvk;
  final String? pqProjectTypeName;
  final String? projectState;
  final String? projectBlock;
  final String? projectDistrict;
  final String? unitState;
  final String? unitBlock;
  final String? unitDistrict;
  final double? unitCost;
  final int? isGeotagged;
  final String? cgoId;
  final DMWOCgoModel? cgo;
  final String? dmwoAssetVerificationStatus;

  const DMWOProjectModel({
    this.id,
    this.unitCode,
    this.titleOrProjectName,
    this.isPmjvk,
    this.pqProjectTypeName,
    this.projectState,
    this.projectBlock,
    this.projectDistrict,
    this.unitState,
    this.unitBlock,
    this.unitDistrict,
    this.unitCost,
    this.isGeotagged,
    this.cgoId,
    this.cgo,
    this.dmwoAssetVerificationStatus,
  });

  factory DMWOProjectModel.fromJson(Map<String, dynamic> json) {
    return DMWOProjectModel(
      id: json['Id']?.toString(),
      unitCode: json['unitCode']?.toString(),
      titleOrProjectName: json['titleOrProjectName']?.toString(),
      isPmjvk: _toInt(json['isPmjvk']),
      pqProjectTypeName: json['pqProjectTypeName']?.toString(),
      projectState: json['projectState']?.toString(),
      projectBlock: json['projectBlock']?.toString(),
      projectDistrict: json['projectDistrict']?.toString(),
      unitState: json['unitState']?.toString(),
      unitBlock: json['unitBlock']?.toString(),
      unitDistrict: json['unitDistrict']?.toString(),
      unitCost: _toDouble(json['unitCost']),
      isGeotagged: _toInt(json['isGeotagged']),
      cgoId: json['cgoId']?.toString(),
      cgo:
          json['cgo'] is Map
              ? DMWOCgoModel.fromJson(Map<String, dynamic>.from(json['cgo']))
              : null,

      dmwoAssetVerificationStatus:
          json['dmwoAssetVerificationStatus']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'Id': id,
    'unitCode': unitCode,
    'titleOrProjectName': titleOrProjectName,
    'isPmjvk': isPmjvk,
    'pqProjectTypeName': pqProjectTypeName,
    'projectState': projectState,
    'projectBlock': projectBlock,
    'projectDistrict': projectDistrict,
    'unitState': unitState,
    'unitBlock': unitBlock,
    'unitDistrict': unitDistrict,
    'unitCost': unitCost,
    'isGeotagged': isGeotagged,
    'cgoId': cgoId,
    'cgo': cgo?.toJson(),
    'dmwoAssetVerificationStatus': dmwoAssetVerificationStatus,
  };
}

class DMWOCgoModel {
  final String? id;
  final String? name;

  const DMWOCgoModel({this.id, this.name});

  factory DMWOCgoModel.fromJson(Map<String, dynamic> json) {
    return DMWOCgoModel(
      id: json['Id']?.toString(),
      name: json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {'Id': id, 'name': name};
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
