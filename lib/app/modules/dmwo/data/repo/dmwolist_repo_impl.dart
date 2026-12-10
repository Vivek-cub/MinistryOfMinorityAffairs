import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/data/model/dmwolist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/domain/dmwolist_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

class DMWOListRepoImpl extends DMWOListRepo with PopupMixin, SnackBarMixin {
  final ApiService apiService;
  DMWOListRepoImpl(this.apiService);

  @override
  Future<DMWOListResponseModel?> getDMWOList({
    required int page,
    required int limit,
  }) async {
    try {
      final resp = await apiService.get(
        NetworkConstants.dwmoList,
        query: {
          'page': page,
          'limit': limit,
          'dmwoCostFilter': true,
          // 'minUnitCost': 500,
          //'isPmjvk': true,
        },
        // query: {'minUnitCost': 500, 'isPmjvk': true},
      );

      if (resp.statusCode == HttpStatus.ok) {
        return DMWOListResponseModel.fromJson(resp.data);
      } else {
        DMWOListResponseModel modelData = DMWOListResponseModel();
        showErrorDialog(
          Get.context!,
          title: "Error",
          message: modelData.statusMessage ?? "Something Went Wrong",
        );
        return modelData;
      }
    } catch (e) {
      debugPrint(e.toString());
      throw Exception(e);
    }
  }
}
