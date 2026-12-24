import 'dart:convert';

import 'package:app_manager_mobile/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A Play promotion runs on the server for as long as its release gate needs;
/// the app follows it, and still understands a server that answers when done.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    ApiService.promotionPollInterval = Duration.zero;
  });
  tearDown(() => ApiService.promotionPollInterval = const Duration(seconds: 5));

  Future<ApiResult<Map<String, dynamic>>> promote(List<Object> history, {http.Response? answer}) =>
      http.runWithClient(
        () => ApiService.promote(7, store: 'play'),
        () => MockClient((request) async {
          if (request.url.path.endsWith('/promote')) {
            expect((jsonDecode(request.body) as Map)['background'], isTrue);
            return answer ?? http.Response(jsonEncode({'ok': true, 'status': 'running', 'promotion_id': 3}), 202);
          }
          if (request.url.path.endsWith('/refresh')) {
            return http.Response(jsonEncode({'app_id': 7, 'play': {'store': 'play'}}), 200);
          }
          final next = history.removeAt(0);
          if (next is Exception) throw next;
          return http.Response(jsonEncode([{'id': 4, 'status': 'ok', 'version': '9'}, next]), 200);
        }),
      );

  test('waits for the end, also over a lost connection', () async {
    final res = await promote([
      {'id': 3, 'status': 'running'},
      http.ClientException('connection lost'),
      {'id': 3, 'status': 'ok', 'version': '1.2.3'},
    ]);
    expect(res.ok, isTrue, reason: res.error);
    expect((res.data!['result'] as Map)['version'], '1.2.3');
    expect((res.data!['store_status'] as Map)['app_id'], 7);
  });

  test('shows why it failed', () async {
    final res = await promote([{'id': 3, 'status': 'failed', 'error': 'gate said no'}]);
    expect(res.error, 'gate said no');
  });

  test('a second promotion shows the reason of the server', () async {
    final res = await promote([], answer: http.Response(jsonEncode({'detail': 'already running'}), 409));
    expect(res.error, 'already running');
  });

  test('an older server answers with the result itself', () async {
    final res = await promote([], answer: http.Response(jsonEncode({'ok': true, 'result': {'version': '1'}}), 200));
    expect((res.data!['result'] as Map)['version'], '1');
  });
}
