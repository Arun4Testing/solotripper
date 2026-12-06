import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:solo_traveller_planner/core/constants/api_constants.dart';
import 'package:solo_traveller_planner/core/error/exceptions.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {'Accept': 'application/json'},
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false),
    );
  }
  return dio;
}

/// Translates a DioException into one of our domain-agnostic exceptions.
Exception mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return ApiTimeoutException();
    case DioExceptionType.connectionError:
      return NetworkException();
    case DioExceptionType.badResponse:
      return ServerException(e.response?.statusCode);
    default:
      return e.error is SocketException
          ? NetworkException()
          : ServerException();
  }
}
