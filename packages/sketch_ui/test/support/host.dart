// A Sketch control on its own, in a MaterialApp, by day unless asked.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import '../support/plain_page.dart';

/// [child] on Sketch's paper in the middle of a 390 by 844 phone; [settle]
/// false for a part that moves for ever (a spinner); [theme] the day theme
/// in place of Blue's.
Future<void> pumpSketch(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  double width = 390,
  double height = 844,
  TextDirection direction = TextDirection.ltr,
  bool settle = true,
  SketchThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: sketchPages,
      debugShowCheckedModeBanner: false,
      home: SketchHost(
        brightness: brightness,
        theme: theme,
        child: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => ColoredBox(
              color: SketchTheme.of(context).colors.paper,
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
