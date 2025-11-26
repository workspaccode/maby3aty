import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
// Minimal definition of Users table to read it
part 'debug_users.g.dart';
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text().withLength(min: 3, max: 50).unique()();
  TextColumn get passwordHash => text()();
  TextColumn get fullName => text().withLength(min: 3, max: 100)();
  TextColumn get role => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

@DriftDatabase(tables: [Users])
class DebugDatabase extends _$DebugDatabase {
  DebugDatabase(super.e);

  @override
  int get schemaVersion => 1;
}

Future<void> main() async {
  // On Windows, getApplicationDocumentsDirectory usually points to Documents
  // We need to find where the app actually stores the DB.
  // In the app code: getApplicationDocumentsDirectory()

  // Since we are running this as a script, we might not have access to getApplicationDocumentsDirectory correctly
  // or it might be different for a standalone script vs the app.
  // However, on Windows, it's usually %USERPROFILE%\Documents.

  final userProfile = Platform.environment['USERPROFILE'];
  if (userProfile == null) {
    print('Could not find USERPROFILE');
    return;
  }

  final dbPath = p.join(userProfile, 'Documents', 'pharmacy_pos.db');
  final file = File(dbPath);

  if (!await file.exists()) {
    print('Database file not found at: $dbPath');
    return;
  }

  print('Opening database at: $dbPath');

  final db = DebugDatabase(NativeDatabase(file));

  try {
    final users = await db.select(db.users).get();
    print('Found ${users.length} users:');
    for (final user in users) {
      print(
        'ID: ${user.id}, Username: "${user.username}", Password: "${user.passwordHash}", Role: ${user.role}, Active: ${user.isActive}',
      );
    }
  } catch (e) {
    print('Error reading users: $e');
  } finally {
    await db.close();
  }
}
