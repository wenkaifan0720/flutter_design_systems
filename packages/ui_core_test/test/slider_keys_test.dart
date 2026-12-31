// testSliderKeys and testSliderEscape on a slider drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/slider_keys.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

void main() {
  testSliderKeys(
    app: _app,
    slider: (value, onChanged) => RawValueHandle(
      value: value,
      max: 100,
      divisions: 20,
      onChanged: onChanged,
      semanticLabel: 'Volume',
      builder: (context, states) => const SizedBox(width: 20, height: 20),
    ),
  );
  testSliderEscape(
    app: _app,
    slider: (value, onChanged, onChangeEnd) => RawSlider(
      value: value,
      max: 100,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      semanticLabel: 'Volume',
      thumbSize: const Size.square(20),
      trackBuilder: (context, details) => const SizedBox.expand(),
    ),
  );
}
