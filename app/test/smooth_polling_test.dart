import "dart:convert";

import "package:app_manager_mobile/services/api_service.dart";
import "package:flutter_test/flutter_test.dart";

/// The Dashboard and Issues tabs poll every 5 s. Polls that bring nothing new
/// must stay cheap: a 304 is flagged so the screen skips its redraw, and big
/// bodies are decoded off the UI thread (2026-12-18, "freezes a little").
void main() {
  test("a 304 result is flagged as not modified; normal results are not", () {
    const cached = ApiResult<List<dynamic>>.success([1, 2], notModified: true);
    const fresh = ApiResult<List<dynamic>>.success([1, 2]);
    const failed = ApiResult<List<dynamic>>.failure("x");
    expect(cached.notModified, isTrue);
    expect(cached.ok, isTrue);
    expect(fresh.notModified, isFalse);
    expect(failed.notModified, isFalse);
  });

  test("small and big bodies decode to the same data", () async {
    final small = jsonEncode([
      {"id": 1, "title": "a"},
    ]);
    final big = jsonEncode(List.generate(
        3000, (i) => {"id": i, "title": "task $i", "response": "x" * 20}));
    expect(big.length, greaterThan(50000));
    expect(await decodeJsonOffThread(small), jsonDecode(small));
    expect(await decodeJsonOffThread(big), jsonDecode(big));
  });
}
