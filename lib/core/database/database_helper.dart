import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expensio.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onConfigure: _onConfigure,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Enable foreign keys constraints
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 2. Payment Methods Table
    await db.execute('''
      CREATE TABLE payment_methods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon_code INTEGER NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 3. Expenses Table
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        amount REAL NOT NULL,
        category_id INTEGER NOT NULL,
        payment_method_id INTEGER NOT NULL,
        expense_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        notes TEXT,
        receipt_image_path TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE,
        FOREIGN KEY (payment_method_id) REFERENCES payment_methods (id) ON DELETE RESTRICT
      )
    ''');

    // 4. Budgets Table
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        month TEXT NOT NULL UNIQUE
      )
    ''');

    // 5. Profile Table
    await db.execute('''
      CREATE TABLE profile (
        id TEXT PRIMARY KEY,
        avatar_path TEXT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone_number TEXT,
        date_of_birth TEXT,
        age INTEGER,
        gender TEXT,
        occupation TEXT,
        company TEXT,
        home_address TEXT,
        city TEXT,
        state TEXT,
        country TEXT,
        postal_code TEXT,
        currency TEXT,
        language TEXT,
        timezone TEXT,
        bio TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create Indexes for performance query optimization
    await db.execute('CREATE INDEX idx_expenses_date ON expenses (expense_date)');
    await db.execute('CREATE INDEX idx_expenses_category ON expenses (category_id)');
    await db.execute('CREATE INDEX idx_expenses_payment ON expenses (payment_method_id)');

    // 6. Notifications History Table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        payload TEXT,
        received_time TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        clicked INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Seed default categories and payment methods
    await _seedInitialData(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE budgets (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          month TEXT NOT NULL UNIQUE
        )
      ''');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE profile (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          avatar_path TEXT,
          full_name TEXT NOT NULL,
          email TEXT NOT NULL,
          phone_number TEXT,
          date_of_birth TEXT,
          age INTEGER,
          gender TEXT,
          occupation TEXT,
          company TEXT,
          home_address TEXT,
          city TEXT,
          state TEXT,
          country TEXT,
          postal_code TEXT,
          currency TEXT,
          language TEXT,
          timezone TEXT,
          bio TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('DROP TABLE IF EXISTS profile');
      await db.execute('''
        CREATE TABLE profile (
          id TEXT PRIMARY KEY,
          avatar_path TEXT,
          full_name TEXT NOT NULL,
          email TEXT NOT NULL,
          phone_number TEXT,
          date_of_birth TEXT,
          age INTEGER,
          gender TEXT,
          occupation TEXT,
          company TEXT,
          home_address TEXT,
          city TEXT,
          state TEXT,
          country TEXT,
          postal_code TEXT,
          currency TEXT,
          language TEXT,
          timezone TEXT,
          bio TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE notifications (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          body TEXT NOT NULL,
          type TEXT NOT NULL,
          payload TEXT,
          received_time TEXT NOT NULL,
          is_read INTEGER NOT NULL DEFAULT 0,
          clicked INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }
  }

  Future<void> _seedInitialData(Database db) async {
    await db.transaction((txn) async {
      // Seed Categories
      final List<Map<String, dynamic>> defaultCategories = [
        {'name': 'Food', 'icon_code': Icons.restaurant.codePoint, 'color_value': 0xFFEF4444, 'is_default': 1},
        {'name': 'Transport', 'icon_code': Icons.directions_car.codePoint, 'color_value': 0xFF3B82F6, 'is_default': 1},
        {'name': 'Shopping', 'icon_code': Icons.shopping_bag.codePoint, 'color_value': 0xFF10B981, 'is_default': 1},
        {'name': 'Medical', 'icon_code': Icons.medical_services.codePoint, 'color_value': 0xFFF59E0B, 'is_default': 1},
        {'name': 'Entertainment', 'icon_code': Icons.sports_esports.codePoint, 'color_value': 0xFF8B5CF6, 'is_default': 1},
        {'name': 'Bills', 'icon_code': Icons.receipt_long.codePoint, 'color_value': 0xFFEC4899, 'is_default': 1},
        {'name': 'Education', 'icon_code': Icons.school.codePoint, 'color_value': 0xFF06B6D4, 'is_default': 1},
        {'name': 'Travel', 'icon_code': Icons.flight.codePoint, 'color_value': 0xFFF97316, 'is_default': 1},
        {'name': 'Salary', 'icon_code': Icons.attach_money.codePoint, 'color_value': 0xFF14B8A6, 'is_default': 1},
        {'name': 'Investment', 'icon_code': Icons.trending_up.codePoint, 'color_value': 0xFF6366F1, 'is_default': 1},
        {'name': 'Other', 'icon_code': Icons.more_horiz.codePoint, 'color_value': 0xFF64748B, 'is_default': 1},
      ];

      for (var cat in defaultCategories) {
        await txn.insert('categories', cat);
      }

      // Seed Payment Methods
      final List<Map<String, dynamic>> defaultPaymentMethods = [
        {'name': 'Cash', 'icon_code': Icons.money.codePoint, 'color_value': 0xFF10B981, 'is_default': 1},
        {'name': 'Credit Card', 'icon_code': Icons.credit_card.codePoint, 'color_value': 0xFF6366F1, 'is_default': 1},
        {'name': 'Debit Card', 'icon_code': Icons.credit_card_outlined.codePoint, 'color_value': 0xFF3B82F6, 'is_default': 1},
        {'name': 'Bank', 'icon_code': Icons.account_balance.codePoint, 'color_value': 0xFFF97316, 'is_default': 1},
        {'name': 'Mobile Banking', 'icon_code': Icons.phone_android.codePoint, 'color_value': 0xFFEC4899, 'is_default': 1},
        {'name': 'Digital Wallet', 'icon_code': Icons.account_balance_wallet.codePoint, 'color_value': 0xFF8B5CF6, 'is_default': 1},
        {'name': 'Other', 'icon_code': Icons.device_unknown.codePoint, 'color_value': 0xFF64748B, 'is_default': 1},
      ];

      for (var pm in defaultPaymentMethods) {
        await txn.insert('payment_methods', pm);
      }
    });
  }

  // Generic methods to run within Transaction if needed
  Future<T> runInTransaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await database;
    return await db.transaction(action);
  }
}
