import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/auth/login/data/model/send_mobile_otp_resp_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/auth/login/data/model/verify_mobile_otp_resp_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/auth/login/domain/repo/send_mobile_otp_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';
import 'package:dio/dio.dart' as dio;

class SendMobileOtpRepoImpl extends SendMobileOtpRepo
    with PopupMixin, SnackBarMixin {
  final ApiService apiService;
  SendMobileOtpRepoImpl(this.apiService);

  @override
  Future<SendMobileOtpRespModel?> sendMobileOtp({
    required String mobileNo,
  }) async {
    try {
      final cancelToken = dio.CancelToken();

      final resp = await apiService
          .post(
            NetworkConstants.login,
            data: {"phoneNumber": mobileNo},
            cancelToken: cancelToken,
            options: dio.Options(
              sendTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 30),
              extra: {'noRetry': true, 'noAuth': true},
            ),
          )
          .timeout(
            const Duration(seconds: 25),
            onTimeout: () {
              cancelToken.cancel("login timeout");
              throw TimeoutException("Login request timed out");
            },
          );
      debugPrint("LOGIN STATUS: ${resp.statusCode}");
      debugPrint("LOGIN RESPONSE: ${resp.data}");
      if (resp.statusCode == HttpStatus.ok) {
        return SendMobileOtpRespModel.fromJson(resp.data);
      } else {
        SendMobileOtpRespModel modelData = SendMobileOtpRespModel();
        showErrorDialog(
          Get.context!,
          title: "Error",
          message: modelData.statusMessage ?? "Something Went Wrong",
        );
        return modelData;
      }
    } on dio.DioException catch (e) {
      debugPrint("DIO ERROR TYPE: ${e.type}");
      debugPrint("DIO ERROR MESSAGE: ${e.message}");
      debugPrint("DIO ERROR: ${e.error}");
      debugPrint("DIO RESPONSE: ${e.response?.data}");
      debugPrint("DIO STATUS: ${e.response?.statusCode}");
      debugPrint("REQUEST URI: ${e.requestOptions.uri}");
      debugPrint("REQUEST METHOD: ${e.requestOptions.method}");
      debugPrint("REQUEST HEADERS: ${e.requestOptions.headers}");

      if (e.error is SocketException) {
        final socketError = e.error as SocketException;
        debugPrint("SOCKET ERROR: ${socketError.message}");
        debugPrint("SOCKET ADDRESS: ${socketError.address}");
      }

      rethrow;
    }
  }

  @override
  Future<VerifyMobileOtpRespModel?> verifyOTP({
    required String mobileNo,
    required String otp,
    required String fcmToken,
  }) async {
    try {
      final resp = await apiService.post(
        NetworkConstants.verifyOtp,
        data: {"phoneNumber": mobileNo, "otp": otp, "fcmToken": fcmToken},
      );
      if (resp.statusCode == HttpStatus.ok && resp.data != null) {
        return VerifyMobileOtpRespModel.fromJson(resp.data);
      } else {
        VerifyMobileOtpRespModel modelData = VerifyMobileOtpRespModel();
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
