class NirdListResponseModel {
  String? statusCode;
  String? statusMessage;
  List<NirdData>? data;
  NirdPagination? paginate;
  Meta? meta;

  NirdListResponseModel({
    this.statusCode,
    this.statusMessage,
    this.data,
    this.paginate,
    this.meta,
  });

  factory NirdListResponseModel.fromJson(Map<String, dynamic> json) {
    return NirdListResponseModel(
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage'],
      data: (json['data'] as List?)?.map((e) => NirdData.fromJson(e)).toList(),
      paginate:
          json['paginate'] != null
              ? NirdPagination.fromJson(json['paginate'])
              : null,
      meta: json['meta'] != null ? Meta.fromJson(json['meta']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'statusCode': statusCode,
    'statusMessage': statusMessage,
    'data': data?.map((e) => e.toJson()).toList(),
    'paginate': paginate?.toJson(),
  };
}

class Meta {
  String? username;
  Meta({this.username});
  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(username: json['username']);
  }
}

class NirdData {
  String? id;
  String? unitCode;
  String? titleOrProjectName;
  String? projectId;
  String? unitCost;
  String? nigraniCurrentStatus;
  String? nirdprResponseId;
  NirdNameModel? block;
  NirdNameModel? district;
  NirdResponseModel? nirdprResponse;
  NirdProjectModel? project;

  NirdData({
    this.id,
    this.unitCode,
    this.titleOrProjectName,
    this.projectId,
    this.unitCost,
    this.nigraniCurrentStatus,
    this.nirdprResponseId,
    this.block,
    this.district,
    this.nirdprResponse,
    this.project,
  });

  factory NirdData.fromJson(Map<String, dynamic> json) {
    return NirdData(
      id: json['Id'],
      unitCode: json['unitCode'],
      titleOrProjectName: json['titleOrProjectName'],
      projectId: json['projectId'],
      unitCost: json['unitCost']?.toString(),
      nigraniCurrentStatus: json['nigraniCurrentStatus'],
      nirdprResponseId: json['nirdprResponseId'],
      block:
          json['block'] != null ? NirdNameModel.fromJson(json['block']) : null,
      district:
          json['district'] != null
              ? NirdNameModel.fromJson(json['district'])
              : null,
      nirdprResponse:
          json['nirdprResponse'] != null
              ? NirdResponseModel.fromJson(json['nirdprResponse'])
              : null,
      project:
          json['project'] != null
              ? NirdProjectModel.fromJson(json['project'])
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'Id': id,
    'unitCode': unitCode,
    'titleOrProjectName': titleOrProjectName,
    'projectId': projectId,
    'unitCost': unitCost,
    'nigraniCurrentStatus': nigraniCurrentStatus,
    'nirdprResponseId': nirdprResponseId,
    'block': block?.toJson(),
    'district': district?.toJson(),
    'nirdprResponse': nirdprResponse?.toJson(),
    'project': project?.toJson(),
  };
}

class NirdNameModel {
  String? name;

  NirdNameModel({this.name});

  factory NirdNameModel.fromJson(Map<String, dynamic> json) {
    return NirdNameModel(name: json['name']);
  }

  Map<String, dynamic> toJson() => {'name': name};
}

class NirdResponseModel {
  String? status;

  NirdResponseModel({this.status});

  factory NirdResponseModel.fromJson(Map<String, dynamic> json) {
    return NirdResponseModel(status: json['status']);
  }

  Map<String, dynamic> toJson() => {'status': status};
}

class NirdProjectModel {
  String? projectCode;
  String? projectUniqueId;
  String? projectName;
  String? totalProjectCost;
  NirdNameModel? state;
  NirdYearApprovalModel? yearApproval;
  NirdNameModel? projectType;

  NirdProjectModel({
    this.projectCode,
    this.projectUniqueId,
    this.projectName,
    this.totalProjectCost,
    this.state,
    this.yearApproval,
    this.projectType,
  });

  factory NirdProjectModel.fromJson(Map<String, dynamic> json) {
    return NirdProjectModel(
      projectCode: json['projectCode'],
      projectUniqueId: json['projectUniqueId'],
      projectName: json['projectName'],
      totalProjectCost: json['totalProjectCost']?.toString(),
      state:
          json['state'] != null ? NirdNameModel.fromJson(json['state']) : null,
      yearApproval:
          json['yearApproval'] != null
              ? NirdYearApprovalModel.fromJson(json['yearApproval'])
              : null,
      projectType:
          json['projectType'] != null
              ? NirdNameModel.fromJson(json['projectType'])
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'projectCode': projectCode,
    'projectUniqueId': projectUniqueId,
    'projectName': projectName,
    'totalProjectCost': totalProjectCost,
    'state': state?.toJson(),
    'yearApproval': yearApproval?.toJson(),
    'projectType': projectType?.toJson(),
  };
}

class NirdYearApprovalModel {
  String? value;

  NirdYearApprovalModel({this.value});

  factory NirdYearApprovalModel.fromJson(Map<String, dynamic> json) {
    return NirdYearApprovalModel(value: json['value']);
  }

  Map<String, dynamic> toJson() => {'value': value};
}

class NirdPagination {
  int? total;
  int? page;
  int? limit;
  int? totalPages;

  NirdPagination({this.total, this.page, this.limit, this.totalPages});

  factory NirdPagination.fromJson(Map<String, dynamic> json) {
    return NirdPagination(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
  }

  Map<String, dynamic> toJson() => {
    'total': total,
    'page': page,
    'limit': limit,
    'totalPages': totalPages,
  };
}
