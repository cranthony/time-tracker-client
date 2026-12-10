import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'response_cache.dart';

/// In a browser, the app's cache is kept in IndexedDB, which a site may
/// fill far more of than localStorage's 5 MB or so -- where the outbox
/// keeps changes waiting to be saved, which the cache, kept there too,
/// once crowded out.
ResponseCache localResponseCache() => IndexedDbResponseCache();

/// Keeps each entry, as JSON, in an IndexedDB object store of its own,
/// shared by every tab of the app. Best effort, as [ResponseCache] says:
/// where IndexedDB can't be opened (some private windows), nothing is
/// cached. Changes land in the order they're made: IndexedDB runs
/// transactions on one store in the order they're begun.
class IndexedDbResponseCache implements ResponseCache {
  IndexedDbResponseCache({
    this.database = 'time_tracker_cache',
    Future<void> Function()? forgetOld,
  }) : _forgetOld = forgetOld ?? PrefsResponseCache().clear;

  final String database;

  /// Forgets what an older version kept in localStorage, freeing it.
  final Future<void> Function() _forgetOld;

  static const _store = 'entries';

  late final Future<web.IDBDatabase?> _db = _open();

  Future<web.IDBDatabase?> _open() async {
    try {
      await _forgetOld();
    } catch (_) {
      // Left for next time.
    }
    try {
      final request = web.window.indexedDB.open(database, 1);
      request.onupgradeneeded = ((web.Event _) {
        (request.result as web.IDBDatabase).createObjectStore(_store);
      }).toJS;
      return await _result<web.IDBDatabase>(request);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Object?> read(String key) async {
    try {
      final db = await _db;
      if (db == null) return null;
      final json = await _result<JSString>(
        db
            .transaction(_store.toJS, 'readonly')
            .objectStore(_store)
            .get(key.toJS),
      );
      return json == null ? null : jsonDecode(json.toDart);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, Object? value) => _change(
    (store) => value == null
        ? store.delete(key.toJS)
        : store.put(jsonEncode(value).toJS, key.toJS),
  );

  @override
  Future<void> clear() => _change((store) => store.clear());

  /// Makes [change] in a transaction of its own, done once it's committed.
  Future<void> _change(void Function(web.IDBObjectStore store) change) async {
    try {
      final db = await _db;
      if (db == null) return;
      final transaction = db.transaction(_store.toJS, 'readwrite');
      final done = Completer<void>();
      transaction.oncomplete = ((web.Event _) => done.complete()).toJS;
      void failed(web.Event _) {
        if (!done.isCompleted) done.completeError(_error(transaction.error));
      }

      transaction.onerror = failed.toJS;
      transaction.onabort = failed.toJS;
      change(transaction.objectStore(_store));
      await done.future;
    } catch (_) {
      // Not kept: nothing worse than a cache miss.
    }
  }

  /// What [request] gives once it succeeds.
  static Future<T?> _result<T extends JSAny?>(web.IDBRequest request) {
    final result = Completer<T?>();
    request.onsuccess = ((web.Event _) {
      result.complete(request.result as T?);
    }).toJS;
    request.onerror = ((web.Event _) {
      result.completeError(_error(request.error));
    }).toJS;
    return result.future;
  }

  static Object _error(web.DOMException? error) =>
      StateError('IndexedDB: ${error?.name ?? 'failed'} ${error?.message}');
}
