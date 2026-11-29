import 'package:studytrack/core/utils/local_date.dart';

/// «Стеновое» время: дата и время на часах, без часового пояса.
/// «Завтра в 08:00» остаётся «08:00» и после смены пояса: в момент
/// планирования оно переводится в реальный момент по текущему поясу.
class WallTime implements Comparable<WallTime> {
  WallTime(this.date, this.minutes) {
    if (minutes < 0 || minutes >= 24 * 60) {
      throw ArgumentError('Минуты суток вне диапазона: $minutes');
    }
  }

  /// Берёт часы и минуты как есть (пояс отбрасывается).
  factory WallTime.fromDateTime(DateTime value) {
    return WallTime(
      LocalDate.fromDateTime(value),
      value.hour * 60 + value.minute,
    );
  }

  /// Формат YYYY-MM-DDTHH:mm — так время хранится в базе.
  factory WallTime.parse(String iso) {
    final match = RegExp(r'^(\d{4}-\d{2}-\d{2})T(\d{2}):(\d{2})$').firstMatch(iso);
    if (match == null) {
      throw FormatException('Ожидалось YYYY-MM-DDTHH:mm', iso);
    }
    final hour = int.parse(match.group(2)!);
    final minute = int.parse(match.group(3)!);
    if (hour > 23 || minute > 59) {
      throw FormatException('Время вне диапазона', iso);
    }
    return WallTime(LocalDate.parse(match.group(1)!), hour * 60 + minute);
  }

  final LocalDate date;

  /// Минуты от полуночи.
  final int minutes;

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  /// Момент по часам устройства (местное время).
  /// В «пропавший» час перехода на летнее время Dart сдвигает вперёд.
  DateTime toDateTime() => DateTime(date.year, date.month, date.day, hour, minute);

  String toIso() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '${date.toIso()}T$h:$m';
  }

  WallTime withDate(LocalDate value) => WallTime(value, minutes);

  @override
  int compareTo(WallTime other) {
    final byDate = date.compareTo(other.date);
    return byDate != 0 ? byDate : minutes.compareTo(other.minutes);
  }

  @override
  bool operator ==(Object other) =>
      other is WallTime && other.date == date && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(date, minutes);

  @override
  String toString() => toIso();
}
