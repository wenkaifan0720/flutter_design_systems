// A Carbon control on its own, in a MaterialApp, by day unless asked.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

/// [child] on Carbon's paper in the middle of a 390 by 844 phone; [settle]
/// false for a part that moves for ever (a spinner); [theme] the day theme
/// in place of Blue's.
Future<void> pumpCarbon(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  double width = 390,
  double height = 844,
  TextDirection direction = TextDirection.ltr,
  bool settle = true,
  CarbonThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CarbonHost(
        brightness: brightness,
        theme: theme,
        child: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => ColoredBox(
              color: CarbonTheme.of(context).colors.background,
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
