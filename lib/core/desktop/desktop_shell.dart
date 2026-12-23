// Окно и значок в трее для компьютера. Условный экспорт: код с окном и
// треем не попадает в сборку для браузера.
export 'desktop_shell_stub.dart'
    if (dart.library.io) 'desktop_shell_io.dart';
