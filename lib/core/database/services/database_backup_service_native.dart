import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sqlite;

import '../app_database.dart';
import '../models/financial_models.dart';

class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DatabaseBackupService {
  const DatabaseBackupService();

  static const String databaseFileName = 'violet_spend_tracker.db';

  static const List<String> _requiredTables = [
    'users',
    'incomes',
    'investments',
    'expenses',
    'credit_cards',
    'invoices',
  ];

  static Future<File> resolveMainDatabaseFile() async {
    final docsDir = await getApplicationDocumentsDirectory();
    await docsDir.create(recursive: true);
    return File(p.join(docsDir.path, databaseFileName));
  }

  /// Coleta caminho, tamanho em disco e contagens atuais do arquivo `.db`.
  Future<DatabaseFileStats> inspectDatabase(
    AppDatabase db, {
    File? overrideFile,
  }) async {
    final file = overrideFile ?? await resolveMainDatabaseFile();
    final exists = file.existsSync();
    final sizeBytes = exists ? await file.length() : 0;
    final lastModified = exists ? await file.lastModified() : null;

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
      path: file.path,
      sizeBytes: sizeBytes,
      lastModified: lastModified,
      incomesCount: countsRow.read<int>('incomes_count'),
      expensesCount: countsRow.read<int>('expenses_count'),
      cardsCount: countsRow.read<int>('cards_count'),
      investmentsCount: countsRow.read<int>('investments_count'),
    );
  }

  /// Gera um snapshot único, consistente e independente de `-wal`/`-shm`
  /// usando `VACUUM INTO ?` diretamente no SQLite.
  Future<File> createVacuumSnapshot(
    AppDatabase db, {
    Directory? destinationDirectory,
    String? customFileName,
  }) async {
    final targetDir = destinationDirectory ?? await getTemporaryDirectory();
    await targetDir.create(recursive: true);

    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = customFileName ?? 'violet_spend_backup_$stamp.db';
    final snapshotFile = File(p.join(targetDir.path, fileName));

    if (snapshotFile.existsSync()) {
      await snapshotFile.delete();
    }

    await db.customStatement('VACUUM INTO ?', [snapshotFile.path]);

    if (!snapshotFile.existsSync()) {
      throw const BackupException(
        'Não foi possível gerar o snapshot .db via VACUUM INTO.',
      );
    }

    return snapshotFile;
  }

  /// Exporta o snapshot `.db` gerado por `VACUUM INTO` através da folha de compartilhamento do sistema.
  Future<File> exportAndShare(AppDatabase db) async {
    final snapshot = await createVacuumSnapshot(db);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(snapshot.path)],
        subject: 'Backup Violet Spend (.db)',
        text: 'Backup portátil SQLite do Violet Spend.',
      ),
    );
    return snapshot;
  }

  /// Abre o seletor de arquivos para o usuário escolher um backup `.db`.
  Future<File?> pickBackupFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.any,
    );
    final selectedPath = picked?.path;
    if (selectedPath == null || selectedPath.isEmpty) {
      return null;
    }
    return File(selectedPath);
  }

  /// Valida cabeçalho binário, integridade SQLite e presença das tabelas exigidas.
  Future<void> validateBackupFile(File sourceFile) async {
    if (!sourceFile.existsSync()) {
      throw const BackupException('O arquivo selecionado não existe.');
    }

    final length = await sourceFile.length();
    if (length < 100) {
      throw const BackupException(
        'O arquivo selecionado não é um banco SQLite válido.',
      );
    }

    final headerBytes =
        await sourceFile.openRead(0, 16).expand((b) => b).toList();
    final magicHeader =
        ascii.decode(headerBytes.sublist(0, 15), allowInvalid: true);
    if (magicHeader != 'SQLite format 3') {
      throw const BackupException(
        'Assinatura inválida. Selecione um arquivo SQLite (.db).',
      );
    }

    raw_sqlite.Database? probeDb;
    try {
      probeDb = raw_sqlite.sqlite3.open(
        sourceFile.path,
        mode: raw_sqlite.OpenMode.readOnly,
      );

      final integrity = probeDb.select('PRAGMA integrity_check;');
      final status = integrity.isNotEmpty
          ? integrity.first.values.first?.toString()
          : null;
      if (status != 'ok') {
        throw const BackupException(
          'O arquivo .db falhou na verificação de integridade do SQLite.',
        );
      }

      final tableRows = probeDb.select(
        "SELECT name FROM sqlite_master WHERE type = 'table';",
      );
      final existingTables =
          tableRows.map((row) => row['name'].toString()).toSet();

      for (final requiredTable in _requiredTables) {
        if (!existingTables.contains(requiredTable)) {
          throw BackupException(
            'Schema incompatível. Tabela obrigatória ausente: $requiredTable.',
          );
        }
      }
    } on BackupException {
      rethrow;
    } catch (error) {
      throw BackupException('Falha ao ler arquivo SQLite: $error');
    } finally {
      probeDb?.close();
    }
  }

  /// Fecha a conexão ativa do Drift, remove arquivos `-wal` e `-shm` residuais
  /// e substitui atomicamente o arquivo `.db` principal.
  Future<void> restoreFromFile({
    required File sourceFile,
    required Future<void> Function() closeActiveDatabase,
    File? targetDatabaseFile,
  }) async {
    await validateBackupFile(sourceFile);

    final targetFile = targetDatabaseFile ?? await resolveMainDatabaseFile();
    if (p.canonicalize(sourceFile.path) == p.canonicalize(targetFile.path)) {
      throw const BackupException(
        'O arquivo selecionado já é o banco de dados em uso.',
      );
    }

    await targetFile.parent.create(recursive: true);

    final tempCopy = File('${targetFile.path}.restore_tmp');
    if (tempCopy.existsSync()) {
      await tempCopy.delete();
    }
    await sourceFile.copy(tempCopy.path);

    await closeActiveDatabase();

    final walFile = File('${targetFile.path}-wal');
    final shmFile = File('${targetFile.path}-shm');
    if (walFile.existsSync()) {
      await walFile.delete();
    }
    if (shmFile.existsSync()) {
      await shmFile.delete();
    }

    if (targetFile.existsSync()) {
      await targetFile.delete();
    }
    await tempCopy.rename(targetFile.path);
  }
}
