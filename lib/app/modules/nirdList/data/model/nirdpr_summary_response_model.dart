class NirdprSummaryResponseModel {
  final String? statusCode;
  final String? statusMessage;
  final NirdprSummaryData? data;

  NirdprSummaryResponseModel({this.statusCode, this.statusMessage, this.data});

  factory NirdprSummaryResponseModel.fromJson(Map<String, dynamic> json) {
    return NirdprSummaryResponseModel(
      statusCode: json['statusCode']?.toString(),
      statusMessage: json['statusMessage'],
      data:
          json['data'] != null
              ? NirdprSummaryData.fromJson(json['data'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'statusMessage': statusMessage,
      'data': data?.toJson(),
    };
  }
}

class NirdprSummaryData {
  final TotalUnits? totalUnits;
  final Allotted? allotted;
  final NotAllotted? notAllotted;
  final Officers? officers;
  final FormsSubmitted? formsSubmitted;
  final YetToSubmit? yetToSubmit;
  final NirdprUserDetails? userDetails;

  NirdprSummaryData({
    this.totalUnits,
    this.allotted,
    this.notAllotted,
    this.officers,
    this.formsSubmitted,
    this.yetToSubmit,
    this.userDetails,
  });

  factory NirdprSummaryData.fromJson(Map<String, dynamic> json) {
    return NirdprSummaryData(
      totalUnits:
          json['totalUnits'] != null
              ? TotalUnits.fromJson(json['totalUnits'])
              : null,
      allotted:
          (json['allotted'] ?? json['alloted']) != null
              ? Allotted.fromJson(json['allotted'] ?? json['alloted'])
              : null,
      notAllotted:
          json['notAllotted'] != null
              ? NotAllotted.fromJson(json['notAllotted'])
              : null,
      officers:
          json['officers'] != null ? Officers.fromJson(json['officers']) : null,
      formsSubmitted:
          json['formsSubmitted'] != null
              ? FormsSubmitted.fromJson(json['formsSubmitted'])
              : null,
      yetToSubmit:
          json['yetToSubmit'] != null
              ? YetToSubmit.fromJson(json['yetToSubmit'])
              : null,
      userDetails:
          json['userDetails'] != null
              ? NirdprUserDetails.fromJson(json['userDetails'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUnits': totalUnits?.toJson(),
      'allotted': allotted?.toJson(),
      'notAllotted': notAllotted?.toJson(),
      'officers': officers?.toJson(),
      'formsSubmitted': formsSubmitted?.toJson(),
      'yetToSubmit': yetToSubmit?.toJson(),
      'userDetails': userDetails?.toJson(),
    };
  }
}

class TotalUnits {
  final int? count;
  final int? states;
  final int? assetTypes;

  TotalUnits({this.count, this.states, this.assetTypes});

  factory TotalUnits.fromJson(Map<String, dynamic> json) {
    return TotalUnits(
      count: json['count'],
      states: json['states'],
      assetTypes: json['assetTypes'],
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'states': states,
    'assetTypes': assetTypes,
  };
}

class Allotted {
  final int? count;
  final double? percentOfUnits;

  Allotted({this.count, this.percentOfUnits});

  factory Allotted.fromJson(Map<String, dynamic> json) {
    return Allotted(
      count: json['count'],
      percentOfUnits: (json['percentOfUnits'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'percentOfUnits': percentOfUnits,
  };
}

class NotAllotted {
  final int? count;

  NotAllotted({this.count});

  factory NotAllotted.fromJson(Map<String, dynamic> json) {
    return NotAllotted(count: json['count']);
  }

  Map<String, dynamic> toJson() => {'count': count};
}

class Officers {
  final int? count;
  final int? active;
  final int? withUnits;

  Officers({this.count, this.active, this.withUnits});

  factory Officers.fromJson(Map<String, dynamic> json) {
    return Officers(
      count: json['count'],
      active: json['active'],
      withUnits: json['withUnits'],
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'active': active,
    'withUnits': withUnits,
  };
}

class FormsSubmitted {
  final int? count;
  final double? percentOfAllotted;

  FormsSubmitted({this.count, this.percentOfAllotted});

  factory FormsSubmitted.fromJson(Map<String, dynamic> json) {
    return FormsSubmitted(
      count: json['count'],
      percentOfAllotted: (json['percentOfAllotted'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'percentOfAllotted': percentOfAllotted,
  };
}

class YetToSubmit {
  final int? count;
  final int? inDraft;
  final int? notStarted;

  YetToSubmit({this.count, this.inDraft, this.notStarted});

  factory YetToSubmit.fromJson(Map<String, dynamic> json) {
    return YetToSubmit(
      count: json['count'],
      inDraft: json['inDraft'],
      notStarted: json['notStarted'],
    );
  }

  Map<String, dynamic> toJson() => {
    'count': count,
    'inDraft': inDraft,
    'notStarted': notStarted,
  };
}

class NirdprUserDetails {
  final String? id;
  final String? name;
  final String? firstName;
  final String? lastName;
  final String? username;
  final String? email;
  final String? designation;
  final bool? isActive;
  final NirdprRole? role;
  final NirdprLocation? state;
  final NirdprLocation? district;

  NirdprUserDetails({
    this.id,
    this.name,
    this.firstName,
    this.lastName,
    this.username,
    this.email,
    this.designation,
    this.isActive,
    this.role,
    this.state,
    this.district,
  });

  factory NirdprUserDetails.fromJson(Map<String, dynamic> json) {
    return NirdprUserDetails(
      id: json['Id'],
      name: json['name'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      username: json['username'],
      email: json['email'],
      designation: json['designation'],
      isActive: json['isActive'],
      role: json['role'] != null ? NirdprRole.fromJson(json['role']) : null,
      state:
          json['state'] != null ? NirdprLocation.fromJson(json['state']) : null,
      district:
          json['district'] != null
              ? NirdprLocation.fromJson(json['district'])
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'Id': id,
    'name': name,
    'firstName': firstName,
    'lastName': lastName,
    'username': username,
    'email': email,
    'designation': designation,
    'isActive': isActive,
    'role': role?.toJson(),
    'state': state?.toJson(),
    'district': district?.toJson(),
  };
}

class NirdprRole {
  final String? id;
  final String? name;
  final String? label;

  NirdprRole({this.id, this.name, this.label});

  factory NirdprRole.fromJson(Map<String, dynamic> json) {
    return NirdprRole(id: json['Id'], name: json['name'], label: json['label']);
  }

  Map<String, dynamic> toJson() => {'Id': id, 'name': name, 'label': label};
}

class NirdprLocation {
  final String? id;
  final String? name;

  NirdprLocation({this.id, this.name});

  factory NirdprLocation.fromJson(Map<String, dynamic> json) {
    return NirdprLocation(id: json['Id'], name: json['name']);
  }

  Map<String, dynamic> toJson() => {'Id': id, 'name': name};
}
