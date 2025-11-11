import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/quote.dart';

class QuotesDatabase {
  QuotesDatabase._();

  static final QuotesDatabase instance = QuotesDatabase._();

  static const _dbName = 'quotes.db';
  static const _dbVersion = 1;
  static const tableQuotes = 'quotes';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) {
      return _db!;
    }

    final directory = await getApplicationDocumentsDirectory();
    final path = p.join(directory.path, _dbName);
    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createTables(db);
        await _seedDatabase(db);
      },
    );
    return _db!;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE $tableQuotes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        source TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedDatabase(Database db) async {
    final jsonString = await rootBundle.loadString('assets/quotes.json');
    final List<dynamic> data = jsonDecode(jsonString) as List<dynamic>;
    final batch = db.batch();

    for (final entry in data) {
      final map = entry as Map<String, dynamic>;
      batch.insert(
        tableQuotes,
        {
          'text': map['text'],
          'source': map['source'],
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<Quote> getRandomQuote() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT * FROM $tableQuotes ORDER BY RANDOM() LIMIT 1',
    );
    if (rows.isEmpty) {
      throw const FormatException('Quotes table is empty.');
    }
    return Quote.fromMap(rows.first);
  }

  Future<void> insertQuotes(List<Quote> quotes) async {
    final db = await database;
    final batch = db.batch();
    for (final quote in quotes) {
      batch.insert(
        tableQuotes,
        quote.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
