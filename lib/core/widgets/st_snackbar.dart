import 'package:material_ui/material_ui.dart';

/// Сообщение с кнопкой «Отменить». Принимает messenger, а не context, чтобы
/// его можно было показать после закрытия экрана.
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required String actionLabel,
  required VoidCallback onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: actionLabel, onPressed: onUndo),
      ),
    );
}

/// Простое сообщение без действия.
void showMessageSnackBar(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
