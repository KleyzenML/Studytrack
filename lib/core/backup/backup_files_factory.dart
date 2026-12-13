// Выбирает реализацию файлов копии по платформе. Условный экспорт нужен,
// чтобы код для браузера не попадал в сборку для телефона и наоборот.
export 'backup_files_stub.dart'
    if (dart.library.js_interop) 'backup_files_web.dart';
