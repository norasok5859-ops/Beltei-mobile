Future<String> resolveDatabasePath(String databaseName) async {
  throw UnsupportedError('SQLite is not available on this platform.');
}

bool get supportsBookDatabase => false;

String get databaseUnavailableMessage =>
    'SQLite CRUD is available on Android, iOS, Windows, macOS, and Linux. '
    'VS Code SQLite Explorer cannot connect to Flutter web storage.';
