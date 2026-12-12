import 'package:swi_core/src/network/api_response.dart';
import 'package:swi_core/src/network/dio_make_request.dart';
import 'package:swi_core/src/network/failure_kind.dart';
import 'package:swi_core/src/network/make_request.dart';
import 'package:swi_core/src/network/network_status.dart';
import 'package:swi_core/src/network/result.dart';

/// Sends the request first, and asks whether the phone is online only
/// after it failed without an answer from the server.
///
/// [DioMakeRequest] asked first, by reaching for outside hosts; when that
/// check was slow or blocked (on opening the app, on some networks) the
/// screens said "لا يوجد اتصال بالإنترنت" without trying the server at all.
class RequestFirstMakeRequest implements MakeRequest {
  RequestFirstMakeRequest({required this.networkStatus, this.offlineMessage = 'لا يوجد اتصال بالإنترنت'})
    : _inner = const DioMakeRequest(networkStatus: _Online());

  final NetworkStatus networkStatus;
  final String offlineMessage;
  final DioMakeRequest _inner;

  @override
  Future<Result<T>> call<T>(
    Future<APiResponse> Function() request,
    T Function(Map<String, dynamic> data) parser,
  ) async {
    final result = await _inner.call(request, parser);
    // No status: no answer from the server, or one the app could not read.
    if (result is Left<T> && result.statusCode == 0 && !await networkStatus.isConnected) {
      return Left(message: offlineMessage, kind: FailureKind.offline);
    }
    return result;
  }
}

/// For [DioMakeRequest]: never stops a request from being sent.
class _Online implements NetworkStatus {
  const _Online();

  @override
  Future<bool> get isConnected async => true;
}
