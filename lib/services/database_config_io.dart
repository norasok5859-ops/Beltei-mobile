import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

bool _desktopDatabaseConfigured = false;

Future<String> resolveDatabasePath(String databaseName) async {
  if (_isDesktop) {
    _configureDesktopDatabase();
    return p.join(Directory.current.path, databaseName);
  }

  final databasePath = await getDatabasesPath();
  return p.join(databasePath, databaseName);
}

bool get supportsBookDatabase {
  return Platform.isAndroid ||
      Platform.isIOS ||
      Platform.isWindows ||
      Platform.isMacOS ||
      Platform.isLinux;
}

String get databaseUnavailableMessage =>
    'SQLite CRUD is available on Android, iOS, Windows, macOS, and Linux. '
    'Run this project on one of those platforms to use the database.';

bool get _isDesktop =>
    Platform.isWindows || Platform.isMacOS || Platform.isLinux;

void _configureDesktopDatabase() {
  if (_desktopDatabaseConfigured) {
    return;
  }

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  _desktopDatabaseConfigured = true;
}
