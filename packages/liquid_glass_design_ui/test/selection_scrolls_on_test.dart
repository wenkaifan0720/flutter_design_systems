import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kSecondaryMouseButton;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Words longer than their page are marked past its edge: the page scrolls on while the finger, a knob or the mouse rests there, and marks what comes.
void main() {
  const touch = TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
      mac = TargetPlatformVariant({TargetPlatform.macOS});
  const bar = 100.0, foot = 800.0;
  late ScrollController page;
  String? marked;

  setUp(() {
    page = ScrollController();
    marked = null;
  });
  tearDown(() => page.dispose());

  // Lines 40 high under a bar of 100, on a screen 400 by 800, the area in their list or round it.
  Future<void> show(
    WidgetTester t, {
    double above = 0,
    bool round = false,
  }) async {
    t.view
      ..physicalSize = const Size(400, foot)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: bar, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: bar, bottom: 34);
    addTearDown(t.view.reset);
    Widget area(Widget child) => GlassSelectionArea(
      onSelectionChanged: (now) => marked = now?.plainText,
      child: child,
    );
    final lines = [
      for (var i = 0; i < 200; i++)
        Container(
          height: 40,
          alignment: Alignment.topLeft,
          child: Text('line $i of the moor'),
        ),
    ];
    await t.pumpWidget(
      GlassApp(
        home: round
            ? area(ListView(controller: page, children: lines))
            : ListView(
                controller: page,
                children: [
                  SizedBox(height: above),
                  area(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: lines,
                    ),
                  ),
                ],
              ),
      ),
    );
    // The words tell the area of themselves after the first frame.
    await t.pump();
  }

  // The place of a word in line [i].
  Rect box(WidgetTester t, int i, String word) {
    final line = find.text('line $i of the moor');
    final text = t.renderObject<RenderParagraph>(
      find.descendant(of: line, matching: find.byType(RichText)),
    );
    final from = text.text.toPlainText().indexOf(word);
    final place = text
        .getBoxesForSelection(
          TextSelection(baseOffset: from, extentOffset: from + word.length),
        )
        .first
        .toRect();
    return MatrixUtils.transformRect(text.getTransformTo(null), place);
  }

  // Its middle.
  Offset at(WidgetTester t, int i, String word) => box(t, i, word).center;

  Future<void> rest(WidgetTester t, int milliseconds) async {
    for (var i = 0; i < milliseconds ~/ 10; i++) {
      await t.pump(const Duration(milliseconds: 10));
    }
  }

  // How fast the page goes now, in points a second.
  Future<double> speed(WidgetTester t) async {
    await rest(t, 100);
    final was = page.offset;
    await rest(t, 500);
    return (page.offset - was) * 2;
  }

  // Nothing between the first line and the last is left out.
  void whole() {
    final lines = marked!.split('\n'),
        first = int.parse(RegExp(r'\d+').firstMatch(lines[1])![0]!);
    for (var i = 1; i < lines.length - 1; i++) {
      expect(lines[i], 'line ${first + i - 1} of the moor');
    }
  }

  for (final round in [false, true]) {
    final where = round ? ', the area round its list' : '';
    testWidgets('a held finger that pulls on to the foot$where', (t) async {
      await show(t, round: round);
      final finger = await t.startGesture(at(t, 10, 'moor'));
      await t.pump(const Duration(milliseconds: 600));
      await finger.moveTo(const Offset(150, foot - 60));
      await rest(t, 100);
      expect(page.offset, 0);
      for (final (far, fast) in [(40.0, 120.0), (24.0, 320.0), (6.0, 600.0)]) {
        await finger.moveTo(Offset(150, foot - far));
        expect(await speed(t), moreOrLessEquals(fast, epsilon: fast * .1));
      }
      expect(marked, startsWith('moor\nline 11 of the moor\n'));
      whole();
      final was = page.offset;
      await rest(t, 400);
      expect(page.offset, greaterThan(was + 160));
      await finger.up();
      await t.pumpAndSettle();
      // The first word has gone out of sight; the menu is there all the same.
      expect(find.text('Copy').hitTestable(), findsOne);
      // To the line that was under the finger.
      final end = page.offset, last = (end + foot - 6 - bar) ~/ 40;
      expect(marked, contains('\nline ${last - 1} of the moor\nline $last'));
      expect(marked, isNot(contains('line ${last + 1}')));
      await rest(t, 300);
      expect(page.offset, end);
      whole();
    }, variant: touch);

    testWidgets('a held finger that pulls up under the bar$where', (t) async {
      await show(t, round: round);
      page.jumpTo(3000);
      await t.pump();
      final finger = await t.startGesture(at(t, 80, 'moor'));
      await t.pump(const Duration(milliseconds: 600));
      await finger.moveTo(const Offset(150, bar + 60));
      await rest(t, 100);
      expect(page.offset, 3000);
      await finger.moveTo(const Offset(150, bar + 30));
      expect(await speed(t), moreOrLessEquals(-240, epsilon: 24));
      await finger.moveTo(const Offset(150, bar + 6));
      expect(await speed(t), moreOrLessEquals(-600, epsilon: 60));
      whole();
      expect(marked, endsWith('\nline 80 of the moor'));
      await finger.cancel();
      await t.pumpAndSettle();
      final end = page.offset;
      await rest(t, 300);
      expect(page.offset, end);
    }, variant: touch);

    testWidgets('a knob$where', (t) async {
      await show(t, round: round);
      await t.longPressAt(at(t, 10, 'moor'));
      await t.pumpAndSettle();
      expect(marked, 'moor');
      final knob = box(t, 10, 'moor').bottomRight + const Offset(0, 6);
      final finger = await t.startGesture(knob);
      await rest(t, 50);
      await finger.moveTo(knob + const Offset(0, 30));
      await rest(t, 50);
      await finger.moveTo(knob + const Offset(0, 90));
      await rest(t, 50);
      expect(marked, startsWith('moor\nline 11'));
      await finger.moveTo(Offset(knob.dx, foot - 10));
      expect(await speed(t), greaterThan(100));
      await finger.up();
      await t.pumpAndSettle();
      expect(marked, startsWith('moor\nline 11 of the moor\n'));
      whole();
      final end = page.offset;
      await rest(t, 300);
      expect(page.offset, end);
    }, variant: touch);
  }

  testWidgets('a mouse past the foot, and past the top', (t) async {
    await show(t);
    final mouse = await t.startGesture(
      at(t, 10, 'moor'),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(const Offset(150, 600));
    await t.pump();
    await mouse.moveTo(const Offset(150, foot - 40));
    await rest(t, 200);
    expect(page.offset, 0);
    await mouse.moveTo(const Offset(150, foot + 6));
    expect(await speed(t), moreOrLessEquals(400, epsilon: 20));
    await mouse.moveTo(const Offset(150, foot + 66));
    expect(await speed(t), moreOrLessEquals(1000, epsilon: 50));
    expect(marked, contains('\nline 11 of the moor\n'));
    whole();
    await mouse.moveTo(const Offset(150, bar - 50));
    expect(await speed(t), moreOrLessEquals(-500, epsilon: 25));
    await mouse.up();
    await t.pumpAndSettle();
    final end = page.offset;
    await rest(t, 300);
    expect(page.offset, end);
  }, variant: mac);

  testWidgets(
    "a right click on marked words opens their menu while their first is out of sight",
    (t) async {
      await show(t, round: true);
      final mouse = await t.startGesture(
        at(t, 5, 'moor'),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveTo(const Offset(150, 600));
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
      page.jumpTo(345);
      await t.pumpAndSettle();
      final click = at(t, 12, 'line');
      await t.tapAt(
        click,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await t.pumpAndSettle();
      expect(marked, startsWith('or\nline 6 of the moor\n'));
      final copy = t.getRect(find.text('Copy').hitTestable());
      expect(copy.inflate(40).contains(click), isTrue);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('a tap near the foot moves nothing', (t) async {
    await show(t);
    await t.longPressAt(at(t, 10, 'moor'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(60, foot - 12));
    await rest(t, 300);
    expect(page.offset, 0);
    await t.tapAt(const Offset(60, foot - 12), kind: PointerDeviceKind.mouse);
    await rest(t, 300);
    expect(page.offset, 0);
  }, variant: touch);
}
