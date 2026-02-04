import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('journal.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Initialize FFI for Windows/Linux/macOS
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    // Get the application documents directory
    final Directory appDocumentsDir = await getApplicationDocumentsDirectory();
    final String dbPath = join(appDocumentsDir.path, filePath);

    return await openDatabase(
      dbPath,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
      CREATE TABLE journal_entries (
        id $idType,
        date $textType,
        mood $textType,
        habits $textType,
        reflection $textType,
        photos TEXT DEFAULT '[]',
        tags TEXT DEFAULT '[]'
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add photos and tags columns for existing databases
      await db.execute(
        'ALTER TABLE journal_entries ADD COLUMN photos TEXT DEFAULT "[]"',
      );
      await db.execute(
        'ALTER TABLE journal_entries ADD COLUMN tags TEXT DEFAULT "[]"',
      );
    }
  }

  // Create a new journal entry
  Future<JournalEntry> create(JournalEntry entry) async {
    final db = await instance.database;
    final id = await db.insert('journal_entries', entry.toMap());
    return entry.copyWith(id: id);
  }

  // Read a journal entry by ID
  Future<JournalEntry?> readEntry(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'journal_entries',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return JournalEntry.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // Read entry by date
  Future<JournalEntry?> readEntryByDate(DateTime date) async {
    final db = await instance.database;
    final dateStr = DateTime(date.year, date.month, date.day).toIso8601String();

    final maps = await db.query(
      'journal_entries',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'],
    );

    if (maps.isNotEmpty) {
      return JournalEntry.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // Read all journal entries
  Future<List<JournalEntry>> readAllEntries() async {
    final db = await instance.database;
    const orderBy = 'date DESC';
    final result = await db.query('journal_entries', orderBy: orderBy);
    return result.map((json) => JournalEntry.fromMap(json)).toList();
  }

  // Read entries for a specific month
  Future<List<JournalEntry>> readEntriesForMonth(int year, int month) async {
    final db = await instance.database;
    final startDate = DateTime(year, month, 1).toIso8601String();
    final endDate = DateTime(year, month + 1, 1).toIso8601String();

    final result = await db.query(
      'journal_entries',
      where: 'date >= ? AND date < ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date DESC',
    );

    return result.map((json) => JournalEntry.fromMap(json)).toList();
  }

  // Update a journal entry
  Future<int> update(JournalEntry entry) async {
    final db = await instance.database;
    return db.update(
      'journal_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  // Delete a journal entry
  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete('journal_entries', where: 'id = ?', whereArgs: [id]);
  }

  // Close the database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
