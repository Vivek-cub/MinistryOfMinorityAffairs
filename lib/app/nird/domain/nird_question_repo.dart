import 'dart:io';

import 'package:ministry_of_minority_affairs/app/nird/data/model/NirdQuestionResponseModel.dart';
import 'package:ministry_of_minority_affairs/app/nird/data/model/upload_file_response_model.dart';

abstract class NirdQuestionRepo {
  Future<NirdQuestionResponseModel?> getNirdProjectDetails({
    required String id,
  });

  Future<bool> patchNirdProjectDetails({
    required String id,
    required String submit,
    required Map<String, dynamic> payload,
  });
  Future<UploadFileResponseModel?> uploadPhotoAndVideo({required File files});
}
