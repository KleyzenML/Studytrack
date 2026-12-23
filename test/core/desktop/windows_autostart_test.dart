import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/desktop/windows_autostart.dart';

void main() {
  late List<List<String>> calls;
  late int exitCode;
  late WindowsAutostart autostart;

  setUp(() {
    calls = [];
    exitCode = 0;
    autostart = WindowsAutostart(
      executable: r'C:\Program Files\StudyTrack\studytrack.exe',
      run: (exe, args) async {
        calls.add([exe, ...args]);
        return exitCode;
      },
    );
  });

  test('включение пишет путь программы с ключом --minimized', () async {
    await autostart.enable();

    expect(calls, hasLength(1));
    expect(calls.single.first, 'reg');
    expect(calls.single, containsAll(['add', '/f', 'REG_SZ']));
    expect(
      calls.single,
      contains(r'"C:\Program Files\StudyTrack\studytrack.exe" --minimized'),
    );
  });

  test('выключение удаляет запись', () async {
    await autostart.disable();

    expect(calls.single, containsAll(['reg', 'delete', '/f']));
  });

  test('isEnabled: запись есть, если reg вернул 0', () async {
    expect(await autostart.isEnabled(), isTrue);
    exitCode = 1;
    expect(await autostart.isEnabled(), isFalse);
  });

  test('isEnabled: если запуск reg упал, считаем, что выключено', () async {
    final broken = WindowsAutostart(
      executable: 'x.exe',
      run: (exe, args) async => throw Exception('нет reg'),
    );
    expect(await broken.isEnabled(), isFalse);
  });
}
