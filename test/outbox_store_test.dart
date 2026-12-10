import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:time_tracker_client/outbox/outbox_store.dart';
import 'package:time_tracker_client/services/response_cache.dart';

/// Holds at most [limit] characters of strings, keys and values, throwing
/// as a browser's localStorage does past its quota.
final class _LimitedPrefs extends InMemorySharedPreferencesAsync {
  _LimitedPrefs(this.limit) : super.empty();

  final int limit;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    final kept = await getPreferences(
      const GetPreferencesParameters(filter: PreferencesFilters()),
      options,
    );
    var used = key.length + value.length;
    for (final MapEntry(key: k, value: v) in kept.entries) {
      if (k != key && v is String) used += k.length + v.length;
    }
    if (used > limit) {
      throw Exception(
        "QuotaExceededError: Failed to execute 'setItem' on 'Storage': "
        "Setting the value of '$key' exceeded the quota.",
      );
    }
    return super.setString(key, value, options);
  }
}

PrefsOutboxStore<String> _store({Future<void> Function()? makeRoom}) =>
    PrefsOutboxStore(
      key: 'outbox',
      fromJson: (json) => json['text'] as String,
      toJson: (text) => {'text': text},
      makeRoom: makeRoom,
    );

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = _LimitedPrefs(2000);
  });

  test('a full storage forgets the cache to save a change', () async {
    final cache = PrefsResponseCache();
    await cache.write('events', 'x' * 1500);
    await SharedPreferencesAsync().setString('setting', 'kept');

    await _store().save(['y' * 600]);

    expect(await _store().load(), ['y' * 600]);
    expect(await cache.read('events'), isNull);
    expect(await SharedPreferencesAsync().getString('setting'), 'kept');
  });

  test("with room, the cache isn't touched", () async {
    final cache = PrefsResponseCache();
    await cache.write('events', 'x' * 100);

    await _store().save(['y']);

    expect(await _store().load(), ['y']);
    expect(await cache.read('events'), 'x' * 100);
  });

  test('still full after making room, the save fails', () async {
    var madeRoom = 0;
    final store = _store(makeRoom: () async => madeRoom++);

    await expectLater(store.save(['y' * 3000]), throwsA(isA<Exception>()));
    expect(madeRoom, 1);
  });

  test('another error is not taken for a full storage', () {
    expect(isStorageFull(StateError('closed')), isFalse);
    expect(isStorageFull(Exception('The quota has been exceeded.')), isTrue);
  });
}
