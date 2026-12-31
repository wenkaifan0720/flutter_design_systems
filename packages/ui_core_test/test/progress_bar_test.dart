// testProgressBars on a ring drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/progress_bar.dart';

void main() => testProgressBars(
  app: (home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  ),
  bars: {
    'a ring of its own': (value, label) => RawProgressSemantics(
      value: value,
      semanticLabel: label,
      child: const SizedBox.square(dimension: 40),
    ),
    'a RawProgress': (value, label) => RawProgress(
      value: value,
      semanticLabel: label,
      builder: (context, details) => const SizedBox(height: 4),
    ),
  },
);
