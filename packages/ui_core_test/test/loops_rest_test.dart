// testLoopsRest on a loop of ui_core, and on one that has a round in steps.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/loops_rest.dart';

void main() {
  Widget bar(double turn) => Align(
    alignment: Alignment.centerLeft,
    child: SizedBox(
      width: 20 + 200 * turn,
      height: 16,
      child: const ColoredBox(color: Color(0xFF204080)),
    ),
  );

  testLoopsRest(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    parts: {
      'a smooth loop': () => RawLoopBuilder(
        time: const Duration(seconds: 1),
        builder: (context, turn, _) => bar(turn),
      ),
      'a loop with steps': () => RawLoopBuilder(
        time: const Duration(seconds: 1),
        steps: 12,
        builder: (context, turn, _) => bar(turn),
      ),
    },
  );
}
