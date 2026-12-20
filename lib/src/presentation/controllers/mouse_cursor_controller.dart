part of '../../utils/mouse_cursor_provider.dart';

class ShadMouseCursorController extends ChangeNotifier {
  ShadMouseCursorController({MouseCursor cursor = MouseCursor.defer})
    : _cursor = cursor;

  late MouseCursor _cursor;

  MouseCursor get cursor => _cursor;

  set cursor(MouseCursor cursor) {
    if (cursor == _cursor) return;
    _cursor = cursor;
    notifyListeners();
  }
}
