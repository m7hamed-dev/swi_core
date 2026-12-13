import 'dart:async';

/// One permission dialog at a time.
///
/// Android drops a permission asked for while another one's dialog is open,
/// and the location plugins then never answer: the app waited, its button
/// spinning, until it was closed. The notifications' permission is asked for
/// as the app opens, when the map asks for the location.
abstract final class PermissionQueue {
  static Future<void>? _open;

  /// Runs [ask] once no other dialog is open.
  static Future<T> run<T>(Future<T> Function() ask) async {
    while (_open != null) {
      await _open;
    }
    final closed = Completer<void>();
    _open = closed.future;
    try {
      return await ask();
    } finally {
      _open = null;
      closed.complete();
    }
  }
}
