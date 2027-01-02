import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

import 'app.dart';

void main() {
  testWidgets('the stripes stay on whole device pixels while they scroll', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          controller: scroll,
          child: const MacOsXGround(child: SizedBox(width: 200, height: 900)),
        ),
      ),
    );
    final ground = find.byType(MacOsXGround);
    for (final (at, off) in const [(0.0, 0.0), (10.5, 0.0), (10.25, -0.25)]) {
      scroll.jumpTo(at);
      await tester.pump();
      expect(
        tester.renderObject(ground),
        paints
          ..clipRect(rect: Offset(0, off) & const Size(200, 900))
          ..translate(x: 0.0, y: off),
        reason: 'at $at',
      );
    }
  });
}
