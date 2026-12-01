import 'dart:io';

import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/cpo/cpoProjects/domain/repo/cpo_project_list_repo.dart';
import 'package:ministry_of_minority_affairs/app/modules/projectList/data/model/project_response.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

class CpoProjectListRepoImpl extends CpoProjectListRepo
    with SnackBarMixin, PopupMixin {
  final ApiService apiService;
  CpoProjectListRepoImpl(this.apiService);
  @override
  Future<ProjectResponse?> getCpoProjectList({
    required String status,
    required String paramName,
    required String sectorId,
    required String year,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final resp = await apiService.get(
        NetworkConstants.projectList,
        query: {paramName: status, "sectorId": sectorId, "yearId": year},
      );
      if (resp.statusCode == HttpStatus.ok) {
        return ProjectResponse.fromJson(resp.data);
      } else {
        ProjectResponse modelData = ProjectResponse();
        showErrorDialog(
          Get.context!,
          title: "Error",
          message: modelData.statusMessage ?? "Something Went Wrong",
        );
        return modelData;
      }
    } catch (e) {
      throw Exception(e);
    }
  }
}
