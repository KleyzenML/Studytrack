/// Календарный день без времени и без часового пояса (например, срок задачи).
/// Все вычисления идут через UTC, поэтому переход на летнее время и смена
/// часового пояса ничего не ломают.
class LocalDate implements Comparable<LocalDate> {
  LocalDate(this.year, this.month, this.day) {
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      throw ArgumentError('Такой даты нет: $year-$month-$day');
    }
  }

  /// Берёт год, месяц и день как есть (время и пояс отбрасываются).
  factory LocalDate.fromDateTime(DateTime value) {
    return LocalDate(value.year, value.month, value.day);
  }

  /// Формат YYYY-MM-DD — так дата хранится в базе.
  factory LocalDate.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match == null) {
      throw FormatException('Ожидалась дата YYYY-MM-DD', iso);
    }
    return LocalDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  final int year;
  final int month;
  final int day;

  static int daysInMonth(int year, int month) {
    // «Нулевой день» следующего месяца — последний день этого.
    return DateTime.utc(year, month + 1, 0).day;
  }

  DateTime get _utc => DateTime.utc(year, month, day);

  /// 1 — понедельник, 7 — воскресенье.
  int get weekday => _utc.weekday;

  LocalDate addDays(int days) {
    return LocalDate.fromDateTime(_utc.add(Duration(days: days)));
  }

  /// Сколько дней от этой даты до [other] (отрицательно, если [other] раньше).
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  /// Полночь этого дня по местному времени — для календарей и форматирования.
  DateTime toDateTime() => DateTime(year, month, day);

  String toIso() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
