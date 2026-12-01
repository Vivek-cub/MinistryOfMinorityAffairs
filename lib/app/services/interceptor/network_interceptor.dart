import 'package:dio/dio.dart';

class NetworkInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Connectivity and DNS probes can report false negatives on iOS even
    // when the API host is reachable. Let Dio make the real request and
    // handle genuine connection failures through its normal error path.
    handler.next(options);
  }
}
