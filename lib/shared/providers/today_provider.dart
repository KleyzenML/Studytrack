import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/core/utils/local_date.dart';

/// Сегодняшний день. Таймера нет (он мешает тестам): экран вызывает
/// [TodayController.refresh], когда приложение возвращается из фона.
/// Общий для задач, дневника и других модулей.
final todayProvider = NotifierProvider<TodayController, LocalDate>(
  TodayController.new,
);

class TodayController extends Notifier<LocalDate> {
  @override
  LocalDate build() => LocalDate.fromDateTime(DateTime.now());

  void refresh() {
    final now = LocalDate.fromDateTime(DateTime.now());
    if (now != state) state = now;
  }
}
