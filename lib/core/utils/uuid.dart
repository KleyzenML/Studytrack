import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Новый случайный идентификатор записи (UUID v4).
String newId() => _uuid.v4();
