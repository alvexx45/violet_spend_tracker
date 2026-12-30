import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../services/database_backup_service_native.dart';

QueryExecutor openDefaultConnection() {
  return LazyDatabase(() async {
    final dbFile = await DatabaseBackupService.resolveMainDatabaseFile();
    return NativeDatabase.createInBackground(dbFile);
  });
}

QueryExecutor openInMemoryConnection() {
  return NativeDatabase.memory();
}
