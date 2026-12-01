import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/model/dmwo_question_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/model/upload_file_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/domain/dmwo_question_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

class DMWOQuestionRepoImpl extends DMWOQuestionRepo {
  DMWOQuestionRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<DMWOQuestionResponseModel?> getDMWOProjectDetails({
    required String id,
  }) async {
    try {
      final response = await apiService.get(
        NetworkConstants.dwmoQuestion,
        query: {"unitId": id},
        //query: {"Id": "5ep7is9ngoebccw"},
      );
      debugPrint(response.toString());
      if (response.statusCode == HttpStatus.ok) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          return DMWOQuestionResponseModel.fromJson(responseData);
        }
        if (responseData is Map) {
          return DMWOQuestionResponseModel.fromJson(
            Map<String, dynamic>.from(responseData),
          );
        }
        throw const FormatException('Unexpected NIRD details response format.');
      }

      debugPrint(
        'getDMWOProjectDetails failed. HTTP status: ${response.statusCode}',
      );
      return null;
    } catch (error, stackTrace) {
      debugPrint('getDMWOProjectDetails error: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<bool> patchDMWOProjectDetails({
    required String id,
    required String submit,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await apiService.post(
        NetworkConstants.dwmoQuestion,
        query: {'unitId': id, 'submit': submit},
        data: payload,
      );

      debugPrint("payload :- ${payload.toString()}");

      if (response.statusCode != HttpStatus.ok) {
        debugPrint(
          'NIRD PATCH failed: HTTP ${response.statusCode}; '
          'submit=$submit; response=${response.data}',
        );
        return false;
      }

      final responseData = response.data;
      if (responseData is Map && responseData['statusCode'] != null) {
        return responseData['statusCode'].toString() == '200';
      }
      return true;
    } catch (error, stackTrace) {
      debugPrint('NIRD PATCH error (submit=$submit): $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<UploadFileResponseModel?> uploadPhotoAndVideo({
    required File files,
  }) async {
    try {
      final formData = FormData();

      formData.files.add(
        MapEntry(
          'file', // Confirm the multipart field name with your API
          await MultipartFile.fromFile(
            files.path,
            filename: files.path.split('/').last,
          ),
        ),
      );

      final response = await apiService.post(
        NetworkConstants.nirdFilesUpload,
        query: {'allowAllExt': true},
        data: formData,

        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.statusCode == HttpStatus.ok) {
        return UploadFileResponseModel.fromJson(
          Map<String, dynamic>.from(response.data),
        );
      }

      return null;
    } catch (e) {
      debugPrint('uploadPhotoAndVideo error: $e');
      rethrow;
    }
  }
}
