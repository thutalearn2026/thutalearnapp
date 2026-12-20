import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:thuta_learn/features/authentication/data/data_sources/box/auth_session_box.dart';

class TokenInterceptor extends Interceptor {
  final Dio dio;

  TokenInterceptor(this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    options.headers['Accept'] = Headers.jsonContentType;
    options.contentType ??= options.data is FormData
        ? Headers.multipartFormDataContentType
        : Headers.jsonContentType;

    options.connectTimeout = const Duration(seconds: 20);
    options.receiveTimeout = const Duration(seconds: 20);
    options.sendTimeout = const Duration(seconds: 20);

    final path = options.path;
    final isPublicEndpoint =
        path.contains('register/initiate') ||
        path.contains('register/verify') ||
        path.contains('register/complete') ||
        path.endsWith('/login') ||
        path.contains('forgot-password') ||
        path.contains('reset-password') ||
        path.contains('onboarding-options');

    final token = AuthSessionBox.token;

    if (!isPublicEndpoint && token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    if (kDebugMode) {
      debugPrint('${options.method} $path');
    }

    handler.next(options);
  }
}
