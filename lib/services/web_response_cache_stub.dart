import 'response_cache.dart';

/// Off the web, SharedPreferences: a file in AppData on Windows, and on
/// Android what its background task shares with the app.
ResponseCache localResponseCache() => PrefsResponseCache();
