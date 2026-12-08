import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdlist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdpr_summary_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/domain/nirdlist_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

class NirdlistRepoImpl extends NirdlistRepo with PopupMixin, SnackBarMixin {
  final ApiService apiService;
  NirdlistRepoImpl(this.apiService);

  @override
  Future<NirdListResponseModel?> getNirdList({
    required int page,
    required int limit,
  }) async {
    try {
      final resp = await apiService.get(
        NetworkConstants.nirdList,
        query: {'assigned': true, 'page': page, 'limit': limit},
      );
      if (resp.statusCode == HttpStatus.ok) {
        return NirdListResponseModel.fromJson(resp.data);
      } else {
        NirdListResponseModel modelData = NirdListResponseModel();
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

  @override
  Future<NirdprSummaryResponseModel?> getNirdSummary() async {
    try {
      final resp = await apiService.get(NetworkConstants.nirdUserSummary);
      if (resp.statusCode == HttpStatus.ok) {
        return NirdprSummaryResponseModel.fromJson(resp.data);
      } else {
        NirdprSummaryResponseModel modelData = NirdprSummaryResponseModel();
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
