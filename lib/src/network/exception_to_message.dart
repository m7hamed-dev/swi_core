import 'package:dio/dio.dart';
import 'package:swi_core/src/network/general_exceptions.dart';
import 'package:swi_core/src/network/server_error_message.dart';

class ExceptionToMessage {
  static String message(dynamic ex) {
    final msg = ex is DioException ? _handleDioException(ex) : GeneralExceptions.handler(ex);
    return msg;
  }

  static String _handleDioException(DioException ex) {
    final response = ex.response;
    // The server answered: its own reason, wherever it put it.
    if (response != null) return ServerErrorMessage.from(response.data, response.statusCode);
    // A slow server is not a lost connection: the user waits or retries.
    return switch (ex.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'الخادم لم يستجب في الوقت المحدد، حاول مرة أخرى',
      _ => 'حدث خطأ في الاتصال بالخادم',
    };
  }
}
