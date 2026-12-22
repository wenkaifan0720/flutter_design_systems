import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A screen reader finds what is on moving glass where it is drawn: a popover once it has grown, glass while it is pressed and once it is let go.
void main() {
  const button = Key('button'), body = Key('body'), pane = Key('pane');
  Widget page(Widget child) => MediaQuery(
    data: const MediaQueryData(),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(child: Center(child: child)),
      ),
    ),
  );

  // Where the node of [key] is for a screen reader, in the page's points (the semantics tree ends in the device's pixels).
  Rect heard(WidgetTester t, Key key) {
    var r = t.getSemantics(find.byKey(key)).rect;
    for (
      SemanticsNode? x = t.getSemantics(find.byKey(key));
      x != null;
      x = x.parent
    ) {
      if (x.transform != null) r = MatrixUtils.transformRect(x.transform!, r);
    }
    final k = 1 / t.view.devicePixelRatio;
    return Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
  }

  testWidgets('a popover that has grown is heard where it is drawn', (t) async {
    final s = t.ensureSemantics();
    Widget popover(bool open) => page(
      GlassPopover(
        open: open,
        content: (context) => Semantics(
          button: true,
          label: 'Body',
          child: const SizedBox(key: body, width: 144, height: 100),
        ),
        child: const SizedBox(key: button, width: 66, height: 34),
      ),
    );
    await t.pumpWidget(popover(false));
    await t.pumpWidget(popover(true));
    await t.pumpAndSettle();
    expect(
      heard(t, body),
      rectMoreOrLessEquals(t.getRect(find.byKey(body)), epsilon: .5),
    );
    s.dispose();
  });

  testWidgets(
    'pressed glass is heard where it is drawn, and back at rest once let go',
    (t) async {
      final s = t.ensureSemantics();
      await t.pumpWidget(
        page(
          Glass(
            touch: const GlassTouch(),
            child: Semantics(
              button: true,
              label: 'Pane',
              child: const SizedBox(key: pane, width: 120, height: 60),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final rest = t.getRect(find.byKey(pane));
      final g = await t.startGesture(rest.center);
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      final drawn = t.getRect(find.byKey(pane));
      expect(
        (drawn.topLeft - rest.topLeft).distance +
            (drawn.bottomRight - rest.bottomRight).distance,
        greaterThan(.5),
        reason: 'the press should change the glass',
      );
      expect(heard(t, pane), rectMoreOrLessEquals(drawn, epsilon: .5));
      await g.up();
      await t.pumpAndSettle();
      expect(heard(t, pane), rectMoreOrLessEquals(rest, epsilon: .5));
      s.dispose();
    },
  );
}
