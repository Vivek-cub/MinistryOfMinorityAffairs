class UploadFileResponseModel {
  String? statusCode;
  String? statusMessage;
  UploadFileData? data;

  UploadFileResponseModel({this.statusCode, this.statusMessage, this.data});

  UploadFileResponseModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode']?.toString();
    statusMessage = json['statusMessage'];
    data = json['data'] != null ? UploadFileData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'statusMessage': statusMessage,
      'data': data?.toJson(),
    };
  }
}

class UploadFileData {
  String? path;

  UploadFileData({this.path});

  UploadFileData.fromJson(Map<String, dynamic> json) {
    path = json['path'];
  }

  Map<String, dynamic> toJson() {
    return {'path': path};
  }
}
