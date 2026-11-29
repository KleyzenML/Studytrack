import 'package:flutter_test/flutter_test.dart';

import 'package:studytrack/core/utils/local_date.dart';
import 'package:studytrack/features/home/domain/home_data.dart';

void main() {
  group('dayPartOf', () {
    DayPart at(int hour, [int minute = 0]) =>
        dayPartOf(DateTime(2026, 11, 15, hour, minute));

    test('утро с 5:00 до 11:59', () {
      expect(at(5), DayPart.morning);
      expect(at(11, 59), DayPart.morning);
    });

    test('день с 12:00 до 17:59', () {
      expect(at(12), DayPart.afternoon);
      expect(at(17, 59), DayPart.afternoon);
    });

    test('вечер с 18:00 до 22:59', () {
      expect(at(18), DayPart.evening);
      expect(at(22, 59), DayPart.evening);
    });

    test('ночь с 23:00 до 4:59', () {
      expect(at(23), DayPart.night);
      expect(at(0), DayPart.night);
      expect(at(4, 59), DayPart.night);
    });
  });

  test('totalToday = невыполненные + выполненные сегодня', () {
    final home = HomeData(
      now: DateTime(2026, 11, 15, 9),
      today: LocalDate(2026, 11, 15),
      userName: '',
      isNewUser: false,
      openTasks: const [
        HomeTask(id: 'a', title: 'A', dueDate: null, dueMinutes: null),
        HomeTask(id: 'b', title: 'B', dueDate: null, dueMinutes: null),
      ],
      doneToday: 3,
    );
    expect(home.totalToday, 5);
  });
}
