import 'package:mad/models/book_record.dart';
import 'package:mad/services/database_config.dart';
import 'package:sqflite/sqflite.dart';

class BookDatabase {
  BookDatabase._();

  static final BookDatabase instance = BookDatabase._();

  static const _databaseName = 'mad_books.db';
  static const _databaseVersion = 1;
  static const tableBooks = 'books';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final path = await resolveDatabasePath(_databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
    return _database!;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableBooks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        code TEXT NOT NULL,
        price REAL NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    final now = DateTime.now();
    await db.insert(
      tableBooks,
      BookRecord(
        title: 'Flutter Cookbook',
        author: 'Simone Alessandria',
        code: 'B001',
        price: 12.50,
        createdAt: now,
      ).toMap(),
    );
    await db.insert(
      tableBooks,
      BookRecord(
        title: 'Dart Programming',
        author: 'Jonathan Sande',
        code: 'B002',
        price: 10.00,
        createdAt: now,
      ).toMap(),
    );
  }

  Future<int> addBook(BookRecord book) async {
    final db = await database;
    return db.insert(
      tableBooks,
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> insertBook(BookRecord book) {
    return addBook(book);
  }

  Future<List<BookRecord>> getBooks() async {
    final db = await database;
    final rows = await db.query(tableBooks, orderBy: 'id DESC');
    return rows.map(BookRecord.fromMap).toList();
  }

  Future<BookRecord?> getBookById(int id) async {
    final db = await database;
    final rows = await db.query(
      tableBooks,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    return BookRecord.fromMap(rows.first);
  }

  Future<BookRecord?> getBookByCode(String code) async {
    final db = await database;
    final rows = await db.query(
      tableBooks,
      where: 'code = ?',
      whereArgs: [code],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }
    return BookRecord.fromMap(rows.first);
  }

  Future<int> saveBook(BookRecord book) async {
    final existingBook = await getBookByCode(book.code);
    if (existingBook == null) {
      return addBook(book);
    }

    return updateBook(
      book.copyWith(id: existingBook.id, createdAt: existingBook.createdAt),
    );
  }

  Future<int> updateBook(BookRecord book) async {
    final id = book.id;
    if (id == null) {
      throw ArgumentError('Cannot update a book without an id.');
    }

    final db = await database;
    return db.update(
      tableBooks,
      book.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteBook(int id) async {
    final db = await database;
    return db.delete(tableBooks, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) {
      return;
    }
    await db.close();
    _database = null;
  }
}
