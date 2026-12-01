import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:ministry_of_minority_affairs/app/nird/data/model/NirdQuestionResponseModel.dart';
import 'package:ministry_of_minority_affairs/app/nird/data/model/upload_file_response_model.dart';
import 'package:ministry_of_minority_affairs/app/nird/domain/nird_question_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

class NirdQuestionRepoImpl extends NirdQuestionRepo {
  NirdQuestionRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<NirdQuestionResponseModel?> getNirdProjectDetails({
    required String id,
  }) async {
    try {
      final response = await apiService.get(
        NetworkConstants.nirdQuestionDetails,
        query: {"Id": id},
        //query: {"Id": "5ep7is9ngoebccw"},
      );
      debugPrint(response.toString());
      if (response.statusCode == HttpStatus.ok) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          return NirdQuestionResponseModel.fromJson(responseData);
        }
        if (responseData is Map) {
          return NirdQuestionResponseModel.fromJson(
            Map<String, dynamic>.from(responseData),
          );
        }
        throw const FormatException('Unexpected NIRD details response format.');
      }

      debugPrint(
        'getNirdProjectDetails failed. HTTP status: ${response.statusCode}',
      );
      return null;
    } catch (error, stackTrace) {
      debugPrint('getNirdProjectDetails error: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<bool> patchNirdProjectDetails({
    required String id,
    required String submit,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await apiService.post(
        NetworkConstants.nirdQuestionDetails,
        query: {'Id': id, 'submit': submit},
        data: payload,
      );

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
