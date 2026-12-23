import 'dart:io';

/// Запускает внешнюю команду и возвращает её код выхода. Вынесено, чтобы
/// в тестах подставлять подделку.
typedef CommandRunner = Future<int> Function(String exe, List<String> args);

Future<int> _runProcess(String exe, List<String> args) async {
  final result = await Process.run(exe, args);
  return result.exitCode;
}

/// Автозапуск вместе с Windows: запись в разделе «Run» текущего
/// пользователя. Права администратора не нужны, ничего не ставится.
class WindowsAutostart {
  WindowsAutostart({
    CommandRunner? run,
    String? executable,
  })  : _run = run ?? _runProcess,
        _executable = executable ?? Platform.resolvedExecutable;

  final CommandRunner _run;
  final String _executable;

  static const String _key =
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
  static const String _name = 'StudyTrack';

  /// Ключ запуска: окно при автозапуске сразу прячется в трей.
  static const String minimizedFlag = '--minimized';

  Future<bool> isEnabled() async {
    try {
      return await _run('reg', ['query', _key, '/v', _name]) == 0;
    } on Object {
      return false;
    }
  }

  Future<void> enable() async {
    await _run('reg', [
      'add',
      _key,
      '/v',
      _name,
      '/t',
      'REG_SZ',
      '/d',
      '"$_executable" $minimizedFlag',
      '/f',
    ]);
  }

  Future<void> disable() async {
    await _run('reg', ['delete', _key, '/v', _name, '/f']);
  }
}
