import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:studytrack/features/home/domain/home_data.dart';

/// Данные главного экрана. Собираются из нескольких модулей, а модули не
/// импортируют друг друга, поэтому настоящая реализация подключается в
/// приложении (lib/app/home_wiring.dart) через overrideWith.
final homeDataProvider = Provider<AsyncValue<HomeData>>((ref) {
  throw UnimplementedError('homeDataProvider не подключён');
});

final homeActionsProvider = Provider<HomeActions>((ref) {
  throw UnimplementedError('homeActionsProvider не подключён');
});

/// «Сейчас» для главного экрана: приветствие и ближайшее напоминание.
/// Обновляется при возвращении в приложение.
final homeNowProvider = NotifierProvider<HomeNowController, DateTime>(
  HomeNowController.new,
);

class HomeNowController extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void refresh() => state = DateTime.now();
}
