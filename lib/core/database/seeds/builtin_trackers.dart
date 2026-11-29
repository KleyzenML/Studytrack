/// Описание встроенного трекера. Названия для пользователя берутся из
/// локализации по [key]; поле name в базе — запасное английское имя.
class BuiltinTrackerDef {
  const BuiltinTrackerDef({
    required this.key,
    required this.name,
    required this.valueType,
    this.unit,
    this.minValue,
    this.maxValue,
  });

  final String key;
  final String name;
  final String valueType;
  final String? unit;
  final double? minValue;
  final double? maxValue;
}

/// Начальные показатели из ТЗ. Все создаются НЕактивными: пользователь сам
/// выбирает, что отслеживать. Длительности хранятся в минутах.
const builtinTrackerDefs = <BuiltinTrackerDef>[
  BuiltinTrackerDef(
    key: 'sleep',
    name: 'Sleep',
    valueType: 'number',
    unit: 'h',
    minValue: 0,
    maxValue: 24,
  ),
  BuiltinTrackerDef(
    key: 'mood',
    name: 'Mood',
    valueType: 'scale',
    minValue: 1,
    maxValue: 5,
  ),
  BuiltinTrackerDef(
    key: 'energy',
    name: 'Energy',
    valueType: 'scale',
    minValue: 1,
    maxValue: 5,
  ),
  BuiltinTrackerDef(
    key: 'water',
    name: 'Water',
    valueType: 'number',
    unit: 'glasses',
    minValue: 0,
    maxValue: 50,
  ),
  BuiltinTrackerDef(
    key: 'activity',
    name: 'Physical activity',
    valueType: 'duration',
    unit: 'min',
    minValue: 0,
    maxValue: 1440,
  ),
  BuiltinTrackerDef(
    key: 'social_media',
    name: 'Social media time',
    valueType: 'duration',
    unit: 'min',
    minValue: 0,
    maxValue: 1440,
  ),
  BuiltinTrackerDef(
    key: 'study',
    name: 'Study',
    valueType: 'duration',
    unit: 'min',
    minValue: 0,
    maxValue: 1440,
  ),
];
