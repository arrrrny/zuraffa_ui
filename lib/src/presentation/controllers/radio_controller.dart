part of '../../components/radio.dart';

class ShadRadioController<T> extends ValueNotifier<T?> {
  ShadRadioController({T? value, bool enabled = true})
    : _enabled = enabled,
      super(value);

  late bool _enabled;
  bool get enabled => _enabled;
  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    notifyListeners();
  }
}
