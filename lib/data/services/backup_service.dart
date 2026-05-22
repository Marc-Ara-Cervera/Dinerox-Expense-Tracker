import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class BackupService {
  static const _backupPrefix = 'Dinerox_backup';

  /// Exports the database to a user-chosen location via file picker.
  Future<String?> exportToDirectory() async {
    final dbDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbDir.path, 'dinerox.db'));
    if (!await dbFile.exists()) throw Exception('No hay base de datos que exportar.');

    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final defaultName = '${_backupPrefix}_$dateStr.db';

    final bytes = await dbFile.readAsBytes();

    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'Guardar backup como...',
      fileName: defaultName,
      bytes: bytes,
      type: FileType.any,
    );

    return result;
  }

  /// Exports the database to the Downloads folder (fast path, no picker).
  Future<String> exportToDownloads() async {
    final dbDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbDir.path, 'dinerox.db'));
    if (!await dbFile.exists()) throw Exception('No hay base de datos que exportar.');

    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final downloadsDir = Directory('/storage/emulated/0/Download');
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
    final backupFile = File(p.join(downloadsDir.path, '${_backupPrefix}_$dateStr.db'));
    await dbFile.copy(backupFile.path);
    return backupFile.path;
  }

  /// Lets the user pick a backup file to restore. Returns true on success.
  Future<bool> importFromFile() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Selecciona un archivo de backup (.db)',
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return false;

    final sourcePath = result.files.single.path;
    if (sourcePath == null) return false;

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) return false;

    final dbDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbDir.path, 'dinerox.db'));

    // Backup current DB before overwriting, just in case
    if (await dbFile.exists()) {
      final safetyBackup = File(p.join(dbDir.path, '${_backupPrefix}_pre_restore.db'));
      await dbFile.copy(safetyBackup.path);
    }

    await sourceFile.copy(dbFile.path);
    return true;
  }

  /// Auto-backup: saves a copy to app documents folder.
  Future<void> autoBackup() async {
    final dbDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbDir.path, 'dinerox.db'));
    if (!await dbFile.exists()) return;

    final backupFile = File(p.join(dbDir.path, '${_backupPrefix}_auto.db'));
    await dbFile.copy(backupFile.path);
  }

  /// Prompts user to pick a backup file and restores it. Suitable for onboarding
  /// where the database must be closed before replacing the file.
  /// [onBeforeReplace] is called after the file is picked but before copying.
  /// Returns true if the restore completed successfully.
  Future<bool> restoreForOnboarding({
    Future<void> Function()? onBeforeReplace,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Selecciona un archivo de backup (.db)',
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return false;

    final sourcePath = result.files.single.path;
    if (sourcePath == null) return false;

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) return false;

    await onBeforeReplace?.call();

    final dbDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dbDir.path, 'dinerox.db'));

    // Delete old WAL/SHM to avoid conflicts with restored DB
    final walFile = File('${dbFile.path}-wal');
    final shmFile = File('${dbFile.path}-shm');
    if (await walFile.exists()) await walFile.delete();
    if (await shmFile.exists()) await shmFile.delete();

    // Backup current DB before overwriting
    if (await dbFile.exists()) {
      final safetyBackup = File(p.join(dbDir.path, '${_backupPrefix}_pre_restore.db'));
      await dbFile.copy(safetyBackup.path);
    }

    await sourceFile.copy(dbFile.path);
    return true;
  }
}
