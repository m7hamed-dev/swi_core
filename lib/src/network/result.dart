import 'package:swi_core/src/network/failure_kind.dart';

/// The outcome of one call: a value, or a message saying why there is none.
///
/// Consumed with [fold] so neither branch can be forgotten.
abstract class Result<T> {
  const Result({this.data, this.msg = '', this.code = 0});

  final T? data;
  final String msg;

  /// HTTP status the call came back with, or 0 when it never reached the wire.
  final int code;

  /// Why it failed, for the screen to offer the right way out; null when it
  /// did not.
  FailureKind? get failure => null;

  R fold<R>({required R Function(T data) onRight, required R Function(String msg) onLeft});
}

/// The call succeeded and carried [result] back.
class Right<T> extends Result<T> {
  const Right({required this.result, this.statusCode = 0}) : super(data: result, code: statusCode);

  final T result;
  final int statusCode;

  @override
  R fold<R>({required R Function(T data) onRight, required R Function(String msg) onLeft}) => onRight(result);
}

/// The call failed; [msg] is already fit to show a user, and [kind] says
/// why, for the screen to offer the right way out.
class Left<T> extends Result<T> {
  const Left({this.statusCode = 0, String message = '', FailureKind? kind})
    : _kind = kind,
      super(msg: message, code: statusCode);

  final int statusCode;
  final FailureKind? _kind;

  /// Why it failed: as given, else read from the status.
  FailureKind get kind => _kind ?? FailureKind.fromStatus(statusCode);

  @override
  FailureKind get failure => kind;

  @override
  R fold<R>({required R Function(T data) onRight, required R Function(String msg) onLeft}) => onLeft(msg);
}
