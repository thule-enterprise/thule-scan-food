import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'food_scanner.db');
    debugPrint("--- [DATABASE PATH] $path ---");
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // --- 1. STRUTTURA DELLE TABELLE (Senza vincoli castranti) ---
  Future<void> _onCreate(Database db, int version) async {
    // Tabella Prodotti: Ogni scansione è libera di esistere
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barcode TEXT,         -- Rimosso UNIQUE: ora puoi scansionare 100 volte lo stesso pacco
        brand TEXT,
        name TEXT,
        category TEXT,
        image_local_path TEXT,
        notes TEXT,           -- Note dell'utente o messaggi contestuali Gemini
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Tabella Dati Nutrizionali: Legata al prodotto tramite ID
    await db.execute('''
      CREATE TABLE nutritional_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        energy_kcal REAL,
        fat REAL,
        saturated_fat REAL,
        carbohydrates REAL,
        sugars REAL,
        proteins REAL,
        salt REAL,
        nova_group INTEGER,
        verdict TEXT,
        bollini_json TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    // Tabella Ponte Home Assistant
    await db.execute('''
      CREATE TABLE ha_sync_bridge (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        synced_at TEXT,
        last_event_type TEXT,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- 2. LOGICA DI SALVATAGGIO (L'azione di scrivere) ---
  Future<void> saveFullAnalysis({
    required Map<String, dynamic> productMap,
    required Map<String, dynamic> nutritionalMap,
    String? userNotes,
  }) async {
    final db = await database;

    try {
      await db.transaction((txn) async {
        final now = DateTime.now().toIso8601String();

        // A. Salva il Prodotto
        int productId = await txn.insert('products', {
          'barcode': productMap['barcode'],
          'brand': productMap['brand'],
          'name': productMap['prodotto'],
          'category': productMap['category'] ?? 'food',
          'notes': userNotes,
          'created_at': now,
          'updated_at': now,
        });

        // B. Salva i dati nutrizionali (usiamo double.tryParse per sicurezza)
        await txn.insert('nutritional_data', {
          'product_id': productId,
          'energy_kcal': _asDouble(nutritionalMap['energy_kcal']),
          'fat': _asDouble(nutritionalMap['fat']),
          'saturated_fat': _asDouble(nutritionalMap['saturated_fat']),
          'carbohydrates': _asDouble(nutritionalMap['carbohydrates']),
          'sugars': _asDouble(nutritionalMap['sugars']),
          'proteins': _asDouble(nutritionalMap['proteins']),
          'salt': _asDouble(nutritionalMap['salt']),
          'nova_group': productMap['nova'],
          'verdict': productMap['verdict'],
          'bollini_json': jsonEncode(productMap['bollini']),
        });

        // C. Prepara il ponte Home Assistant
        await txn.insert('ha_sync_bridge', {
          'product_id': productId,
          'last_event_type': 'new_scan',
          'synced_at': null,
        });
      });
    } catch (e) {
      debugPrint("--- [DATABASE ERROR] Fallito il salvataggio: $e ---");
    }
  }

  // Funzione helper per evitare crash se i dati non sono numeri perfetti
  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
