import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

/// Why a call failed, for a screen to say so and offer the right way out:
/// no network (wait and retry), a slow server (retry), a refused input
/// (fix it; keep what was typed), a lost session (sign in), a server fault.
///
/// The message alone could not tell them apart: a timeout and a dropped
/// connection both read "حدث خطأ في الاتصال بالخادم".
enum FailureKind {
  /// The phone has no internet.
  offline,

  /// The server did not answer in time.
  timeout,

  /// The server could not be reached, though the phone may be online.
  connection,

  /// The input was refused (400, 422): the user can fix it.
  validation,

  /// The session is over (401).
  unauthorized,

  /// The user may not do this (403).
  forbidden,

  /// The thing asked for is not there (404).
  notFound,

  /// The server failed (5xx).
  server,

  /// Anything else, such as a reply the app could not read.
  unknown;

  /// Worth trying again as it is: the network or the server, not the input.
  bool get isTransient => this == offline || this == timeout || this == connection || this == server;

  /// The kind for an HTTP status; [unknown] when there was none.
  static FailureKind fromStatus(int? statusCode) => switch (statusCode) {
    400 || 422 => validation,
    401 => unauthorized,
    403 => forbidden,
    404 => notFound,
    final code? when code >= 500 && code < 600 => server,
    _ => unknown,
  };

  /// The kind for what a call threw.
  static FailureKind fromException(Object error) => switch (error) {
    DioException(type: DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout) =>
      timeout,
    DioException(type: DioExceptionType.connectionError) => connection,
    DioException(:final response?) => fromStatus(response.statusCode),
    DioException(error: final SocketException _) => connection,
    TimeoutException() => timeout,
    SocketException() => connection,
    _ => unknown,
  };
}
