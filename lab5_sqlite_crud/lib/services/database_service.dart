import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';

/// Singleton SQLite service managing `users.db` and table `Users`.
class DatabaseService {
  DatabaseService._internal();

  static final DatabaseService instance = DatabaseService._internal();

  factory DatabaseService() => instance;

  static const String databaseName = 'users.db';
  static const int databaseVersion = 1;
  static const String usersTable = 'Users';

  Database? _database;

  /// Returns the open database instance, initializing it lazily on first access.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await initDatabase();
    return _database!;
  }

  /// Opens (or creates) `users.db` inside the application documents directory.
  /// Optional [customDirectoryPath] supports isolated persistence unit tests.
  Future<Database> initDatabase({String? customDirectoryPath}) async {
    final directoryPath =
        customDirectoryPath ?? (await getApplicationDocumentsDirectory()).path;
    final dbPath = p.join(directoryPath, databaseName);

    final db = await openDatabase(
      dbPath,
      version: databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $usersTable (
            id TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            age INTEGER
          )
        ''');
      },
    );
    _database = db;
    return db;
  }

  /// Inserts a new user record into the `Users` table.
  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      usersTable,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Retrieves all users ordered alphabetically by name.
  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final rows = await db.query(
      usersTable,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(UserModel.fromJson).toList();
  }

  /// Updates an existing user matching [user.id].
  Future<int> editUser(UserModel user) async {
    final db = await database;
    return db.update(
      usersTable,
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Deletes the user record matching [id].
  Future<int> deleteUser(String id) async {
    final db = await database;
    return db.delete(
      usersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Closes the current database connection (used in tests or cleanup).
  Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
