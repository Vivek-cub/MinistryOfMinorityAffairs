import 'dart:io';
import 'package:dio/dio.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_model.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

class DmwoFieldRepository {
  DmwoFieldRepository(this.api);
  final ApiService api;

  Future<String> upload(File file) async {
    final data = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });
    final response = await api.post(
      NetworkConstants.nirdFilesUpload,
      query: {'allowAllExt': true},
      data: data,
      options: Options(contentType: 'multipart/form-data'),
    );
    if (response.statusCode != HttpStatus.ok)
      throw Exception('Evidence upload failed.');
    final body = Map<String, dynamic>.from(response.data as Map);
    // Existing file upload response exposes the stored URL/path in its payload.
    final result = body['data'];
    if (result is Map && result['path'] != null)
      return result['path'].toString();
    throw Exception('Upload response did not include the evidence path.');
  }

  Future<void> submit(DmwoField questionnaire) async {
    if (questionnaire.unitId == null || questionnaire.unitId!.isEmpty) {
      throw Exception('Project ID was not provided.');
    }
    final response = await api.post(
      NetworkConstants.dwmoQuestion,
      query: {'unitId': questionnaire.unitId, 'submit': 'true'},
      data: questionnaire.toJson(),
    );
    if (response.statusCode != HttpStatus.ok)
      throw Exception('Submission failed.');
  }
}
