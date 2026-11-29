// A Lacquer control on its own, in a MaterialApp, by night unless asked.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

/// [child] on Lacquer's ground in the middle of a 390 by 844 phone; [settle]
/// false for a part that moves for ever (a spinner).
Future<void> pumpLacquer(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.dark,
  double width = 390,
  double height = 844,
  TextDirection direction = TextDirection.ltr,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LacquerHost(
        brightness: brightness,
        child: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => ColoredBox(
              color: LacquerTheme.of(context).colors.ground,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
