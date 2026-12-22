import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// GlassSheet.grabber: shown or hidden whatever the heights. Pressed on a sheet of a single height, the grabber closes it, as Apple's
// (.presentationDragIndicator(.visible) with one detent).
void main() {
  late bool open;
  late List<bool> asked;
  setUp(() {
    open = true;
    asked = [];
  });
  Finder grabber() => find.bySemanticsLabel('Drag handle');

  Widget page(List<double>? heights, bool? shown) => MediaQuery(
    data: const MediaQueryData(
      size: Size(440, 956),
      padding: EdgeInsets.only(top: 62, bottom: 34),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: Overlay.wrap(
          child: StatefulBuilder(
            builder: (context, set) => GlassSheet(
              open: open,
              heights: heights,
              grabber: shown,
              onOpenChanged: (on) {
                asked.add(on);
                set(() => open = on);
              },
              content: (context) => const SizedBox(height: 300),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> show(WidgetTester t, List<double>? heights, bool? shown) async {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(page(heights, shown));
    await t.pumpAndSettle();
  }

  testWidgets('shown on a sheet of one height, it closes it when pressed', (
    t,
  ) async {
    final s = t.ensureSemantics();
    for (final heights in [
      null,
      const [.5],
    ]) {
      open = true;
      asked = [];
      await show(t, heights, true);
      expect(grabber(), findsOneWidget, reason: '$heights');
      expect(
        t.getSemantics(grabber()).value,
        isEmpty,
        reason: '$heights: no sizes to tell',
      );
      await t.tap(grabber());
      await t.pumpAndSettle();
      expect(asked, [false], reason: '$heights');
      await t.pumpWidget(const SizedBox());
    }
    s.dispose();
  });

  testWidgets('hidden, a sheet of two heights has none', (t) async {
    final s = t.ensureSemantics();
    await show(t, const [.5, 1], false);
    expect(grabber(), findsNothing);
    s.dispose();
  });
}
