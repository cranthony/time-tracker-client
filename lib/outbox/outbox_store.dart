import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/response_cache.dart';
import 'legacy_writes.dart';
import 'pending_event_write.dart';
import 'pending_write.dart';
import 'store_lock.dart';

/// Keeps unsaved changes, of type [T], across app restarts.
abstract class OutboxStore<T> {
  Future<List<T>> load();
  Future<void> save(List<T> items);

  /// What keeps changes to it one at a time ([update]); none, by default.
  StoreLock get lock => const NoStoreLock();

  /// Reads what's kept, changes it with [change], and writes it back, if
  /// [change] changed it -- holding [lock] throughout, so no other
  /// change, from this isolate or another, comes in between. Gives what
  /// was kept, and what is. Each step gives up after [timeout], throwing
  /// a [TimeoutException]; a write that does is still waited for before
  /// another change can begin.
  Future<(List<T> before, List<T> after)> update(
    List<T> Function(List<T> items) change, {
    required Duration timeout,
  }) => lock.hold((keepUntil) async {
    final before = await load().timeout(timeout);
    final after = change(before);
    if (!identical(after, before)) {
      final saving = save(after);
      keepUntil(saving);
      await saving.timeout(timeout);
    }
    return (before, after);
  }, wait: timeout);
}

/// SharedPreferences on Android, a file in AppData on Windows, and
/// localStorage on the web. The async API doesn't cache, so the app and its
/// Android background task (which may run in another isolate) always see
/// each other's latest writes.
///
/// Storage is limited -- localStorage to about 5 MB a site, shared by all
/// the app keeps there -- so if it's full, [save] makes room by forgetting
/// what [makeRoom] says (by default the server's last answers, which can be
/// fetched again) and tries once more: a change waiting to be saved counts
/// for more than a copy.
class PrefsOutboxStore<T> extends OutboxStore<T> {
  PrefsOutboxStore({
    required this.key,
    required this._fromJson,
    required this._toJson,
    SharedPreferencesAsync? prefs,
    this._makeRoom,
  }) : _prefs = prefs ?? SharedPreferencesAsync();

  /// Where the [WriteQueue]'s writes waiting to be saved are kept.
  /// With what older versions left waiting in the outboxes they had
  /// before (see [WriteQueueStore]).
  static PrefsOutboxStore<PendingWrite> writes({
    SharedPreferencesAsync? prefs,
  }) => WriteQueueStore(prefs: prefs);

  /// Where changes to events, and the proposal, waiting to be saved are
  /// kept.
  static PrefsOutboxStore<PendingEventWrite> events({
    SharedPreferencesAsync? prefs,
  }) => PrefsOutboxStore(
    key: 'event_outbox',
    fromJson: PendingEventWrite.fromJson,
    toJson: (write) => write.toJson(),
    prefs: prefs,
  );

  final String key;

  /// Shared by every outbox of [key], in every isolate.
  @override
  late final StoreLock lock = IsolateStoreLock.forKey(key);

  final T Function(Map<String, dynamic> json) _fromJson;
  final Map<String, dynamic> Function(T item) _toJson;
  final SharedPreferencesAsync _prefs;
  final Future<void> Function()? _makeRoom;

  @override
  Future<List<T>> load() async {
    final json = await _prefs.getString(key);
    if (json == null) return [];
    return (jsonDecode(json) as List)
        .map((n) => _fromJson((n as Map).cast<String, dynamic>()))
        .toList();
  }

  @override
  Future<void> save(List<T> items) async {
    if (items.isEmpty) return _prefs.remove(key);
    final json = jsonEncode(items.map(_toJson).toList());
    try {
      await _prefs.setString(key, json);
    } catch (e) {
      if (!isStorageFull(e)) rethrow;
      await (_makeRoom ?? PrefsResponseCache(prefs: _prefs).clear)();
      await _prefs.setString(key, json);
    }
  }
}

/// Whether [error] says storage is full: a browser's QuotaExceededError,
/// whose name or message says "quota" in each of them.
bool isStorageFull(Object error) =>
    error.toString().toLowerCase().contains('quota');

/// Keeps them in memory: for the offline demo, and tests -- where two
/// outboxes may share one, as the app's and its background task's share
/// what's on the device, so its changes are made one at a time too.
class InMemoryOutboxStore<T> extends OutboxStore<T> {
  List<T> items = [];

  @override
  final StoreLock lock = SerialStoreLock();

  @override
  Future<List<T>> load() async => [...items];

  @override
  Future<void> save(List<T> items) async => this.items = [...items];
}
