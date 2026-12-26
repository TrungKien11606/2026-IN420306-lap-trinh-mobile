import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab5_sqlite_crud/models/user_model.dart';
import 'package:lab5_sqlite_crud/services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('UserModel serialization', () {
    test('toMap and fromJson preserve all fields', () {
      const user = UserModel(
        id: 'u-001',
        name: 'Trung Kiên',
        email: 'trungkien@example.com',
        age: 21,
      );
      final restored = UserModel.fromJson(user.toMap());
      expect(restored.id, user.id);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.age, user.age);
    });
  });

  group('DatabaseService real SQLite CRUD + persistence', () {
    late Directory tempDir;
    final dbService = DatabaseService.instance;
    const uuid = Uuid();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('lab5_sqlite_test_');
      await dbService.closeDatabase();
      await dbService.initDatabase(customDirectoryPath: tempDir.path);
    });

    tearDown(() async {
      await dbService.closeDatabase();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('inserts, reads, persists across reopen, edits, and deletes user',
        () async {
      final userId = uuid.v4();
      final user = UserModel(
        id: userId,
        name: 'Trần Văn Bình',
        email: 'binh@example.com',
        age: 22,
      );

      await dbService.insertUser(user);
      var users = await dbService.getUsers();
      expect(users.length, 1);
      expect(users.first.name, 'Trần Văn Bình');

      // Close and reopen database to verify disk persistence.
      await dbService.closeDatabase();
      await dbService.initDatabase(customDirectoryPath: tempDir.path);
      users = await dbService.getUsers();
      expect(users.length, 1);
      expect(users.first.id, userId);

      // Update record.
      await dbService.editUser(
        user.copyWith(name: 'Trần Văn Bình Updated', age: 23),
      );
      users = await dbService.getUsers();
      expect(users.first.name, 'Trần Văn Bình Updated');
      expect(users.first.age, 23);

      // Delete record.
      final deletedCount = await dbService.deleteUser(userId);
      expect(deletedCount, 1);
      users = await dbService.getUsers();
      expect(users, isEmpty);
    });
  });
}
