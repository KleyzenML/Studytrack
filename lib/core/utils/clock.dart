/// Текущий момент в UTC, миллисекунды с 1970-01-01.
/// Все моменты времени в базе хранятся в таком виде.
int nowUtcMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
