import 'package:flutter_test/flutter_test.dart';
import 'package:swi_core/swi_core.dart';

void main() {
  test('an answer is taken without asking whether the phone is online', () async {
    final network = _Network(online: false);
    final result = await RequestFirstMakeRequest(networkStatus: network).call(
      () async => const APiResponse(statusCode: 200, data: {'id': 7}, msg: ''),
      (data) => data['id'] as int,
    );
    expect(result.data, 7);
    expect(network.asked, 0);
  });

  test('no answer and no network: offline', () async {
    final result = await RequestFirstMakeRequest(networkStatus: _Network(online: false)).call<int>(
      () async => const APiResponseError(code: 0, error: 'x', kind: FailureKind.connection),
      (data) => 0,
    );
    expect((result as Left<int>).kind, FailureKind.offline);
  });

  test('a refusal from the server keeps its own reason', () async {
    final network = _Network(online: false);
    final result = await RequestFirstMakeRequest(networkStatus: network).call<int>(
      () async => const APiResponseError(code: 422, error: 'الاسم مطلوب'),
      (data) => 0,
    );
    expect(result.msg, 'الاسم مطلوب');
    expect(network.asked, 0);
  });
}

class _Network implements NetworkStatus {
  _Network({required this.online});
  final bool online;
  int asked = 0;

  @override
  Future<bool> get isConnected async {
    asked++;
    return online;
  }
}
