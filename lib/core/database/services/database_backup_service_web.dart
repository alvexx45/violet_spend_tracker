import '../app_database.dart';
import '../models/financial_models.dart';

class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WebBackupFileRef {
  const WebBackupFileRef(this.path);
  final String path;
}

class DatabaseBackupService {
  const DatabaseBackupService();

  static const String databaseFileName = 'violet_spend_tracker.db';

  Future<DatabaseFileStats> inspectDatabase(AppDatabase db) async {
    final countsRow = await db.customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM incomes) AS incomes_count,
        (SELECT COUNT(*) FROM expenses) AS expenses_count,
        (SELECT COUNT(*) FROM credit_cards) AS cards_count,
        (SELECT COUNT(*) FROM investments) AS investments_count
      ''',
      readsFrom: {
        db.incomes,
        db.expenses,
        db.creditCards,
        db.investments,
      },
    ).getSingle();

    return DatabaseFileStats(
      path: databaseFileName,
      sizeBytes: 0,
      lastModified: DateTime.now(),
      incomesCount: countsRow.read<int>('incomes_count'),
      expensesCount: countsRow.read<int>('expenses_count'),
      cardsCount: countsRow.read<int>('cards_count'),
      investmentsCount: countsRow.read<int>('investments_count'),
    );
  }

  Future<WebBackupFileRef> exportAndShare(AppDatabase db) async {
    throw const BackupException(
      'Exportação direta de arquivo .db está disponível no app Android e desktop.',
    );
  }

  Future<WebBackupFileRef?> pickBackupFile() async {
    throw const BackupException(
      'Restauração de arquivo .db está disponível no app Android e desktop.',
    );
  }

  Future<void> restoreFromFile({
    required WebBackupFileRef sourceFile,
    required Future<void> Function() closeActiveDatabase,
  }) async {
    throw const BackupException(
      'Restauração de arquivo .db está disponível no app Android e desktop.',
    );
  }
}
