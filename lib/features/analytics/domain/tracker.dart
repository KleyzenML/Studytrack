import 'package:studytrack/core/utils/local_date.dart';

/// Как измеряется показатель.
enum TrackerType {
  /// Любое число (часы сна, стаканы воды).
  number('number'),

  /// Целая оценка в заданных границах (настроение 1–5).
  scale('scale'),

  /// Длительность; хранится в минутах.
  duration('duration'),

  /// Да / нет; хранится как 1 или 0.
  boolean('boolean');

  const TrackerType(this.code);

  /// Значение в колонке value_type.
  final String code;

  static TrackerType fromCode(String code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    throw ArgumentError('Неизвестный тип показателя: $code');
  }
}

const int kTrackerNameMax = 40;
const int kTrackerUnitMax = 12;

class Tracker {
  const Tracker({
    required this.id,
    required this.key,
    required this.name,
    required this.type,
    required this.unit,
    required this.minValue,
    required this.maxValue,
    required this.isBuiltin,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;

  /// Ключ встроенного показателя (sleep, mood…); у своих — null.
  final String? key;
  final String name;
  final TrackerType type;
  final String? unit;
  final double? minValue;
  final double? maxValue;
  final bool isBuiltin;
  final bool isActive;
  final int sortOrder;
}

/// Одно значение показателя за день.
class TrackerEntry {
  const TrackerEntry({
    required this.id,
    required this.trackerId,
    required this.date,
    required this.value,
    this.note,
  });

  final String id;
  final String trackerId;
  final LocalDate date;
  final double value;
  final String? note;
}

enum TrackerDraftError {
  nameEmpty,

  /// Минимум больше максимума.
  rangeInvalid,

  /// Шкала: нужны целые границы, от 2 до 10 делений.
  scaleRangeInvalid,
}

/// Данные из формы своего показателя.
class TrackerDraft {
  const TrackerDraft({
    required this.name,
    required this.type,
    this.unit,
    this.minValue,
    this.maxValue,
  });

  final String name;
  final TrackerType type;
  final String? unit;
  final double? minValue;
  final double? maxValue;

  /// Название без лишних пробелов и не длиннее [kTrackerNameMax].
  static String cleanName(String raw) {
    final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    return collapsed.length <= kTrackerNameMax
        ? collapsed
        : collapsed.substring(0, kTrackerNameMax).trimRight();
  }

  TrackerDraftError? validate() {
    if (cleanName(name).isEmpty) return TrackerDraftError.nameEmpty;
    final min = minValue;
    final max = maxValue;
    if (type == TrackerType.scale) {
      if (min == null || max == null) return TrackerDraftError.scaleRangeInvalid;
      if (min != min.roundToDouble() || max != max.roundToDouble()) {
        return TrackerDraftError.scaleRangeInvalid;
      }
      final steps = max - min + 1;
      if (steps < 2 || steps > 10) return TrackerDraftError.scaleRangeInvalid;
      return null;
    }
    if (type == TrackerType.number && min != null && max != null && min > max) {
      return TrackerDraftError.rangeInvalid;
    }
    return null;
  }

  /// Единица без пробелов по краям; для «да/нет» и длительности её нет
  /// (длительность всегда в минутах).
  String? cleanUnit() {
    if (type == TrackerType.boolean || type == TrackerType.duration) {
      return null;
    }
    final u = (unit ?? '').trim();
    if (u.isEmpty) return null;
    return u.length <= kTrackerUnitMax ? u : u.substring(0, kTrackerUnitMax);
  }
}

/// Можно ли записать [value] для этого показателя.
bool isValidEntryValue(Tracker tracker, double value) {
  if (value.isNaN || value.isInfinite) return false;
  final min = tracker.minValue;
  final max = tracker.maxValue;
  switch (tracker.type) {
    case TrackerType.boolean:
      return value == 0 || value == 1;
    case TrackerType.scale:
      if (value != value.roundToDouble()) return false;
      return (min == null || value >= min) && (max == null || value <= max);
    case TrackerType.duration:
      if (value != value.roundToDouble() || value < 0) return false;
      return (min == null || value >= min) && (max == null || value <= max);
    case TrackerType.number:
      return (min == null || value >= min) && (max == null || value <= max);
  }
}
