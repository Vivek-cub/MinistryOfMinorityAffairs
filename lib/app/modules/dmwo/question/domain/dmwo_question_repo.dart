import 'dart:io';

import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/model/dmwo_question_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/model/upload_file_response_model.dart';

abstract class DMWOQuestionRepo {
  Future<DMWOQuestionResponseModel?> getDMWOProjectDetails({
    required String id,
  });

  Future<bool> patchDMWOProjectDetails({
    required String id,
    required String submit,
    required Map<String, dynamic> payload,
  });
  Future<UploadFileResponseModel?> uploadPhotoAndVideo({required File files});
}
