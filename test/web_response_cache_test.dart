@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:time_tracker_client/services/response_cache.dart';
import 'package:time_tracker_client/services/web_response_cache.dart';

void main() {
  var n = 0;
  late String database;
  setUp(
    () =>
        database = 'test_cache_${DateTime.now().microsecondsSinceEpoch}_${n++}',
  );

  IndexedDbResponseCache cache() =>
      IndexedDbResponseCache(database: database, forgetOld: () async {});

  test("in a browser, the app's cache is IndexedDB's", () {
    expect(ResponseCache.local(), isA<IndexedDbResponseCache>());
  });

  test('keeps entries across instances, as JSON', () async {
    await cache().write('a', [
      {'x': 1},
    ]);
    expect(await cache().read('a'), [
      {'x': 1},
    ]);
    expect(await cache().read('b'), isNull);
  });

  test('writes land in order; null forgets', () async {
    final kept = cache();
    final writes = [
      kept.write('a', 1),
      kept.write('a', 2),
      kept.write('b', 3),
      kept.write('b', null),
    ];
    expect(await kept.read('a'), 2);
    await Future.wait(writes);
    expect(await cache().read('a'), 2);
    expect(await cache().read('b'), isNull);
  });

  test('clear forgets everything', () async {
    final kept = cache();
    await kept.write('a', 1);
    await kept.write('b', 2);
    await kept.clear();
    expect(await kept.read('a'), isNull);
    expect(await cache().read('b'), isNull);
  });

  test("frees what an older version kept in localStorage", () async {
    await PrefsResponseCache().write('events', ['today']);
    await SharedPreferencesAsync().setString('setting', 'kept');

    await IndexedDbResponseCache(database: database).read('events');

    expect(await PrefsResponseCache().read('events'), isNull);
    expect(await SharedPreferencesAsync().getString('setting'), 'kept');
  });
}
