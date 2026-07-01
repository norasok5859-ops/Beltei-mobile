import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  final databasePath = p.join(Directory.current.path, 'mad_books.db');
  final db = sqlite3.open(databasePath);

  db.execute('''
    CREATE TABLE IF NOT EXISTS books (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      author TEXT NOT NULL,
      code TEXT NOT NULL,
      price REAL NOT NULL,
      createdAt TEXT NOT NULL
    )
  ''');

  final count = db.select('SELECT COUNT(*) AS total FROM books').first['total'];
  if (count == 0) {
    final insert = db.prepare('''
      INSERT INTO books (title, author, code, price, createdAt)
      VALUES (?, ?, ?, ?, ?)
    ''');
    final now = DateTime.now().toIso8601String();

    insert.execute([
      'Flutter Cookbook',
      'Simone Alessandria',
      'B001',
      12.50,
      now,
    ]);
    insert.execute(['Dart Programming', 'Jonathan Sande', 'B002', 10.00, now]);
    insert.dispose();
  }

  db.dispose();
  stdout.writeln('SQLite database ready: $databasePath');
}
