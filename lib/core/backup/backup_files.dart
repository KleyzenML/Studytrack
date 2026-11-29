/// Работа с файлами копии: отправить и выбрать. Реальная реализация —
/// platform_backup_files.dart (системное меню и системный выбор файла).
abstract interface class BackupFiles {
  /// Открывает системное меню «Поделиться» с файлом копии. Куда отправить —
  /// решает пользователь; приложение само никуда ничего не передаёт.
  Future<void> shareBackup({required String json, required String fileName});

  /// Просит выбрать файл копии. null — пользователь отказался.
  Future<String?> pickBackup();
}
