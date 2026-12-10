import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_image_utils.dart';

class DmwoFieldRepository {
  DmwoFieldRepository(this.api);
  final ApiService api;

  Future<List<DmwoFieldQuestion>> getQuestions(String unitId) async {
    final response = await api.get(
      NetworkConstants.dwmoLatestQuestiojn,
      query: {'unitId': unitId},
    );
    if (response.statusCode != HttpStatus.ok || response.data is! Map) {
      throw Exception('Could not load the questionnaire.');
    }
    return DmwoFieldQuestionnaireResponse.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    ).fields;
  }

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
    if (result is String && result.isNotEmpty) return result;
    if (result is Map) {
      final path =
          result['path'] ??
          result['url'] ??
          result['filePath'] ??
          result['imageUrl'];
      if (path != null && path.toString().isNotEmpty) return path.toString();
    }
    throw Exception('Upload response did not include the evidence path.');
  }

  Future<File> downloadAudio(String source) async {
    final url = dmwoImageUrl(source);
    final segments = Uri.parse(url).pathSegments;
    final name = segments.isEmpty ? 'voice-note.m4a' : segments.last;
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/dmwo_audio_${url.hashCode}_$name');
    if (await file.exists() && await file.length() > 0) return file;

    final response = await api.get(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    if (response.statusCode != HttpStatus.ok || response.data == null) {
      throw Exception('Could not load the voice note.');
    }
    await file.writeAsBytes(response.data as List<int>, flush: true);
    return file;
  }

  Future<void> uploadtoDraft(
    DmwoField questionnaire, {
    required DmwoFieldQuestion question,
    required List<DmwoFieldQuestion> relatedQuestions,
  }) async {
    if (questionnaire.unitId == null || questionnaire.unitId!.isEmpty) {
      throw Exception('Project ID was not provided.');
    }
    Map<String, dynamic>? buildEntry(DmwoFieldQuestion question) {
      final questionId = question.questionId;
      final value = questionnaire.answers[questionId];
      if (value == null) return null;
      return <String, dynamic>{'questionId': questionId, 'answer': value};
    }

    final root = buildEntry(question);
    if (root == null) {
      throw Exception('The current Yes/No answer is missing.');
    }
    final assessment = <Map<String, dynamic>>[root];
    for (final related in relatedQuestions) {
      if (related.questionType == 'IMAGE' ||
          related.questionType == 'IMAGES' ||
          related.questionType == 'FILE' ||
          related.questionType == 'AUDIO') {
        final mediaValue = questionnaire.answers[related.questionId];
        if (mediaValue is String && mediaValue.isNotEmpty) {
          if (isLocalDmwoImagePath(mediaValue)) {
            final mediaFile = dmwoImageFile(mediaValue);
            if (!await mediaFile.exists()) {
              throw Exception(
                'The captured file for ${related.questionId} is unavailable. Capture it again.',
              );
            }
            final serverPath = await upload(mediaFile);
            assessment.add({
              'questionId': related.questionId,
              'answer': serverPath,
            });
            continue;
          }
        }
      }
      final entry = buildEntry(related);
      if (entry != null) assessment.add(entry);
    }
    final formData =
        FormData()..fields.add(MapEntry('assessment', jsonEncode(assessment)));

    debugPrint(
      generateCurl(
        url: NetworkConstants.dwmoDraftSave,
        fields: {
          'assessment': jsonEncode(assessment),
          'unitId': questionnaire.unitId,
        },
        files: const [],
      ),
      wrapWidth: 1024,
    );
    final response = await api.post(
      NetworkConstants.dwmoDraftSave,
      query: {'unitId': questionnaire.unitId},
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    debugPrint(
      "response of draft  ${response.statusCode} ${response.statusMessage}",
    );
    if (response.statusCode != HttpStatus.ok) {
      throw Exception('Draft save failed.');
    }
  }

  Future<void> uploadOfficerFieldsToDraft(
    DmwoField questionnaire, {
    required List<DmwoFieldQuestion> officerFields,
  }) async {
    if (questionnaire.unitId == null || questionnaire.unitId!.isEmpty) {
      throw Exception('Project ID was not provided.');
    }
    final assessment = <Map<String, dynamic>>[];
    for (final field in officerFields) {
      final answer = questionnaire.answers[field.questionId];
      if (answer == null || answer.toString().isEmpty) continue;
      var storedAnswer = answer;
      if (answer is String && isLocalDmwoImagePath(answer)) {
        final localFile = dmwoImageFile(answer);
        if (!await localFile.exists()) {
          throw Exception(
            'The captured file for ${field.questionId} is unavailable. Capture it again.',
          );
        }
        storedAnswer = await upload(localFile);
      }
      assessment.add({'questionId': field.questionId, 'answer': storedAnswer});
    }
    if (assessment.isEmpty) return;

    final formData =
        FormData()..fields.add(MapEntry('assessment', jsonEncode(assessment)));
    debugPrint(
      generateCurl(
        url: NetworkConstants.dwmoDraftSave,
        fields: {
          'assessment': jsonEncode(assessment),
          'unitId': questionnaire.unitId,
        },
        files: const [],
      ),
      wrapWidth: 1024,
    );
    final response = await api.post(
      NetworkConstants.dwmoDraftSave,
      query: {'unitId': questionnaire.unitId},
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    if (response.statusCode != HttpStatus.ok) {
      throw Exception('Draft save failed.');
    }
  }

  Future<void> submit(DmwoField questionnaire) async {
    if (questionnaire.unitId == null || questionnaire.unitId!.isEmpty) {
      throw Exception('Project ID was not provided.');
    }
    final response = await api.post(
      NetworkConstants.dwmoSubmit,
      query: {'unitId': questionnaire.unitId},
      data: questionnaire.toJson(),
    );
    if (response.statusCode != HttpStatus.ok)
      throw Exception('Submission failed.');
  }

  String generateCurl({
    required String url,
    required Map<String, dynamic> fields,
    required List<MapEntry<String, MultipartFile>> files,
    Map<String, dynamic>? headers,
  }) {
    final buffer = StringBuffer();

    buffer.write('curl -X POST "$url"');

    headers?.forEach((key, value) {
      buffer.write(' \\\n  -H "$key: $value"');
    });

    fields.forEach((key, value) {
      buffer.write(" \\\n  -F '${key}=${value.toString()}'");
    });

    for (final entry in files) {
      buffer.write(" \\\n  -F '${entry.key}=@${entry.value.filename}'");
    }

    return buffer.toString();
  }
}
