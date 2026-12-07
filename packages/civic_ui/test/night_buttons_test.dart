// By night a solid button keeps its weight: Civic's own face is the action's
// (or the error's) hue at full strength, deep enough to carry white words,
// standing out from the slate page, not the pale tone those colours take for
// words on it (CivicThemeData.buttonFill, destructiveFill). An app's own
// colour stands on a button as given.
// ignore_for_file: avoid_relative_lib_imports
import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/paint.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/kit.dart';

void main() {
  for (final destructive in const [false, true]) {
    testWidgets(
      'a ${destructive ? 'destructive' : 'primary'} button by night is deep, its words white',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          kitApp(
            brightness: Brightness.dark,
            home: Center(
              child: CivicButton(
                isDestructiveAction: destructive,
                onPressed: () {},
                child: const Text('Stop'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final t = CivicTheme.of(tester.element(find.byType(CivicButton)));
        final face = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(CivicButton),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((p) => p.painter)
            .whereType<CivicSurfacePainter>()
            .single;
        final words = DefaultTextStyle.of(tester.element(find.text('Stop')))
            .style
            .color!;
        expect(words, const Color(0xFFFFFFFF));
        expect(face.fill, destructive ? t.destructiveFill : t.buttonFill);
        // Its hue is the colour's own (within 3 of HSL's degrees: the
        // strong hue is set at its tone in Material's colour space).
        final hue = HSLColor.fromColor(destructive ? t.danger : t.action).hue;
        expect(HSLColor.fromColor(face.fill).hue, closeTo(hue, 3));
      },
    );
  }

  test("Civic's own night faces are 1.0's", () {
    final t = CivicThemeData.dark();
    expect(t.buttonFill, const Color(0xFF006FCE));
    expect(t.onButtonFill, const Color(0xFFFFFFFF));
    expect(t.buttonEdge, const Color(0xFF004B8C));
    expect(t.destructiveFill, const Color(0xFFDC1905));
    expect(t.onDestructiveFill, const Color(0xFFFFFFFF));
    expect(t.destructiveEdge, const Color(0xFF961103));
  });

  test("by night an app's colour stands on its button as given", () {
    const teal = Color(0xFF66C8DA);
    final t = CivicThemeData.from(brightness: Brightness.dark, action: teal);
    expect(t.buttonFill, teal);
    expect(t.onButtonFill, const Color(0xFF0A1A2B));
  });
}
