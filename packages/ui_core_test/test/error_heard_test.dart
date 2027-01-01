// testErrorHeard on fields drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/error_heard.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

Widget _button(String label, VoidCallback onPressed) => RawButton(
  onPressed: onPressed,
  minimumSize: const Size(80, 40),
  builder: (context, states, _) => Text(label),
);

void main() => testErrorHeard(
  app: _app,
  fields: {
    'a text field': (error) => RawInputDecorator(
      labelText: 'City',
      errorText: error,
      builder: (context, parts) =>
          Column(children: [?parts.label, parts.control, ?parts.error]),
      child: const RawTextField(),
    ),
    'a button': (error) => RawErrorBelow(
      errorText: error,
      errorBuilder: (context, error) => error,
      child: _button('City', () {}),
    ),
  },
);
