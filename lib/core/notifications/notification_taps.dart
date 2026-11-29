import 'dart:async';

/// Нажатия на уведомления: плагин сообщает о них раньше, чем готов экран,
/// поэтому они проходят через этот переходник.
class NotificationTaps {
  final _controller = StreamController<String>.broadcast();

  Stream<String> get stream => _controller.stream;

  void add(String payload) => _controller.add(payload);
}
