import 'package:flutter/rendering.dart' show RenderOpacity, RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A knob of marked words goes under a bar of the page with its line, as on an iPhone. It is drawn over everything, and lay on the bar.
void main() {
  const bar = 116.0;
  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  const words = 'Heather moor in August';
  final top = find.byWidgetPredicate(
    (w) =>
        w is CustomPaint && w.painter.runtimeType.toString() == '_KnobPainter',
  );

  // How much of a knob shows.
  double shows(WidgetTester t, Finder knob) {
    var much = 1.0;
    for (var at = t.renderObject(knob).parent; at != null; at = at.parent) {
      if (at case RenderOpacity(:final opacity)) much *= opacity;
    }
    return much;
  }

  Future<ScrollController> show(
    WidgetTester t,
    Widget Function(Widget words) round, {
    bool hides = false,
    double above = 10,
  }) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    final page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      GlassApp(
        home: GlassBarRoom(
          bar: GlassNavigationBar(
            title: const Text('Walks'),
            hidesOnScroll: hides,
          ),
          builder: (context, top) => ListView(
            controller: page,
            padding: EdgeInsets.only(top: top + above),
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: round(const Text(words)),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return page;
  }

  // The middle of the word that is marked.
  Offset moor(WidgetTester t) {
    final text = t.renderObject<RenderParagraph>(
      find.descendant(of: find.text(words), matching: find.byType(RichText)),
    );
    return text.localToGlobal(
      text
          .getBoxesForSelection(
            const TextSelection(baseOffset: 8, extentOffset: 12),
          )
          .first
          .toRect()
          .center,
    );
  }

  testWidgets('with words of a page', (t) async {
    final page = await show(t, (words) => GlassSelectionArea(child: words));
    await t.longPressAt(moor(t));
    await t.pumpAndSettle();
    expect(top, findsNWidgets(2));
    // The dot of the first stands over its line and may touch the bar.
    expect([shows(t, top.first), shows(t, top.last)], [1, 1]);
    final line = t.getSize(find.text(words)).height;
    page.jumpTo(10 + line / 2);
    await t.pump();
    await t.pump();
    expect(shows(t, top.first), moreOrLessEquals(.5, epsilon: .1));
    expect(shows(t, top.last), moreOrLessEquals(.5, epsilon: .1));
    page.jumpTo(10 + line + 2);
    await t.pump();
    await t.pump();
    expect([shows(t, top.first), shows(t, top.last)], [0, 0]);
    // And back with it.
    page.jumpTo(0);
    await t.pump();
    await t.pump();
    expect([shows(t, top.first), shows(t, top.last)], [1, 1]);
  }, variant: phones);

  testWidgets('with words of a field', (t) async {
    final text = TextEditingController(text: words);
    addTearDown(text.dispose);
    final page = await show(
      t,
      (_) => GlassTextField(semanticLabel: 'Walk', controller: text),
    );
    final field = t.getRect(find.byType(GlassTextField));
    final word = field.centerLeft + const Offset(60, 0);
    await t.tapAt(word);
    await t.pump(const Duration(milliseconds: 60));
    await t.tapAt(word);
    await t.pumpAndSettle();
    expect(top, findsNWidgets(2));
    expect([shows(t, top.first), shows(t, top.last)], [1, 1]);
    page.jumpTo(10 + field.height);
    await t.pump();
    await t.pump();
    expect([shows(t, top.first), shows(t, top.last)], [0, 0]);
  }, variant: phones);

  testWidgets('not once the bar is away, nor for the clock alone', (t) async {
    final page = await show(
      t,
      (words) => GlassSelectionArea(child: words),
      hides: true,
      above: 200,
    );
    await t.longPressAt(moor(t));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView), const Offset(0, -240));
    await t.pumpAndSettle();
    final line = t.getRect(find.text(words));
    expect(line.bottom, lessThan(bar), reason: '${page.offset}');
    expect([shows(t, top.first), shows(t, top.last)], [1, 1]);
  }, variant: phones);
}
