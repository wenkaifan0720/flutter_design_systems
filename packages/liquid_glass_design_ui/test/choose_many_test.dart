import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/check_circle.dart' show CheckFace;
import 'package:ui_core/ui_core.dart';

// Several rows of a list chosen by drawing along their circles, as in Mail on an iPhone.
void main() {
  const dpr = 3.0;
  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);
  late ScrollController scroll;
  late Set<int> chosen;
  late bool editing;
  late List<String> done;
  late StateSetter change;
  setUp(() {
    scroll = ScrollController();
    chosen = {};
    editing = false;
    done = [];
  });
  tearDown(() => scroll.dispose());

  Future<void> page(
    WidgetTester t, {
    bool desktop = false,
    bool swipes = false,
    TextDirection way = TextDirection.ltr,
    Widget? trailing,
    double text = 1,
  }) async {
    t.view
      ..devicePixelRatio = dpr
      ..physicalSize = const Size(402, 874) * dpr
      ..viewPadding = const FakeViewPadding(top: 62 * dpr, bottom: 34 * dpr)
      ..padding = const FakeViewPadding(top: 62 * dpr, bottom: 34 * dpr);
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    Widget sized(Widget child) => desktop
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    Widget row(int i, RawListSelectionItemDetails item) {
      final row = GlassListRow(
        title: Text('Row $i'),
        focusNode: item.focusNode,
        trailing: i == 1 ? trailing : null,
        onTap: item.editing ? item.press : () => done.add('open $i'),
      );
      return swipes
          ? GlassSwipeRow(
              endActions: [
                GlassSwipeAction(
                  label: 'Flag',
                  icon: const SizedBox(width: 20, height: 20),
                  onPressed: () => done.add('flag $i'),
                ),
              ],
              child: row,
            )
          : row;
    }

    await t.pumpWidget(
      sized(
        GlassApp(
          home: Directionality(
            textDirection: way,
            child: StatefulBuilder(
              builder: (context, set) {
                change = set;
                return RawListSelection<int>(
                  values: [for (var i = 0; i < 40; i++) i],
                  selected: chosen,
                  multiple: true,
                  editing: editing,
                  onEditingChanged: (on) => set(() => editing = on),
                  onChanged: (now) => set(() => chosen = now),
                  child: GlassBarRoom(
                    bar: const GlassNavigationBar(title: Text('Many')),
                    builder: (context, top) => GlassList(
                      controller: scroll,
                      padding: EdgeInsets.only(top: top, bottom: 34),
                      children: [
                        GlassListSection(
                          children: [
                            for (var i = 0; i < 40; i++)
                              RawListSelectionItem<int>(
                                key: ValueKey(i),
                                value: i,
                                builder: (context, item) => row(i, item),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder rowOf(int i) => find.byKey(ValueKey(i));
  Finder circle(int i) =>
      find.descendant(of: rowOf(i), matching: find.byType(CheckFace));
  double words(WidgetTester t, int i) => t.getTopLeft(find.text('Row $i')).dx;
  Offset on(WidgetTester t, int i, {double x = 40}) =>
      Offset(x, t.getCenter(rowOf(i)).dy);

  testWidgets('a chosen row keeps its check while the circle goes', (t) async {
    await page(t);
    change(() => (editing, chosen) = (true, {1}));
    await t.pumpAndSettle();
    bool checked(int i) => t.widget<CheckFace>(circle(i)).value;
    expect((checked(0), checked(1)), (false, true));
    change(() => (editing, chosen) = (false, {}));
    await t.pump();
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 30));
      expect((checked(0), checked(1)), (false, true));
    }
    await t.pumpAndSettle();
    expect(find.byType(CheckFace), findsNothing);
    // Begun again it shows what is chosen now.
    change(() => editing = true);
    await t.pumpAndSettle();
    expect((checked(0), checked(1)), (false, false));
  }, variant: iPhone);

  testWidgets('while it is edited its rows make room for a circle', (t) async {
    await page(t);
    expect(find.byType(CheckFace), findsNothing);
    final at = words(t, 3), high = t.getSize(rowOf(3)).height;
    change(() => editing = true);
    await t.pump();
    final steps = <double>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      steps.add(words(t, 3) - at);
    }
    // Apple's: 40 points further in, on a spring without a bounce, half the way after .08 s.
    expect(steps.last, closeTo(40, .1));
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i], greaterThanOrEqualTo(steps[i - 1] - .001));
    }
    expect(steps[4], closeTo(20, 4));
    final face = t.getRect(circle(3)), card = t.getRect(rowOf(3));
    expect(face.size, const Size(22, 22));
    expect(face.left - card.left, 21);
    expect(face.center.dy, card.center.dy);
    expect(card.height, high);
    change(() => editing = false);
    await t.pumpAndSettle();
    expect(words(t, 3), at);
    expect(find.byType(CheckFace), findsNothing);
  }, variant: iPhone);

  testWidgets('a finger along the circles chooses, on the words it scrolls', (
    t,
  ) async {
    editing = true;
    await page(t);
    final finger = await t.startGesture(on(t, 2, x: 79));
    await finger.moveTo(on(t, 3));
    await t.pump();
    expect(chosen, {2, 3});
    await finger.moveTo(on(t, 6, x: 300));
    await t.pump();
    expect(chosen, {2, 3, 4, 5, 6});
    expect(scroll.offset, 0);
    await finger.up();
    await t.pumpAndSettle();
    final other = await t.startGesture(on(t, 9, x: 90));
    await other.moveBy(const Offset(0, -30));
    await other.moveBy(const Offset(0, -30));
    await t.pump();
    expect(scroll.offset, greaterThan(20));
    expect(chosen, {2, 3, 4, 5, 6});
    await other.up();
    await t.pumpAndSettle();
    expect(done, isEmpty);
  }, variant: iPhone);

  testWidgets('near the bars the list scrolls', (t) async {
    editing = true;
    await page(t);
    final finger = await t.startGesture(on(t, 2));
    // 62 into the part before the foot's 34 points, which begins 56 over them.
    await finger.moveTo(const Offset(40, 860));
    await t.pump();
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(scroll.offset, greaterThan(900));
    final last = chosen.reduce((a, b) => a > b ? a : b);
    expect(chosen, {for (var i = 2; i <= last; i++) i});
    expect(t.getRect(rowOf(last)).contains(const Offset(40, 860)), isTrue);
    scroll.jumpTo(600);
    await t.pump();
    // Under the bar at the top it goes back: that ends at 116.
    await finger.moveTo(const Offset(40, 130));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(scroll.offset, lessThan(600));
    await finger.moveTo(const Offset(40, 180));
    await t.pump();
    final rest = scroll.offset;
    await t.pump(const Duration(milliseconds: 100));
    expect(scroll.offset, rest);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: iPhone);

  testWidgets('a chosen row has the circle in the accent, and is grey', (
    t,
  ) async {
    editing = true;
    chosen = {3};
    await page(t);
    bool on(int i) => t.widget<CheckFace>(circle(i)).value;
    expect((on(2), on(3)), (false, true));
    final ink = DefaultTextStyle.of(t.element(find.text('Row 3'))).style.color;
    final other = DefaultTextStyle.of(t.element(find.text('Row 2')))
        .style
        .color;
    expect(ink, other, reason: 'its words stay as they are');
    await t.tap(find.text('Row 5'));
    await t.pumpAndSettle();
    expect(chosen, {3, 5});
    expect(done, isEmpty);
    await t.tapAt(t.getCenter(circle(3)));
    await t.pumpAndSettle();
    expect(chosen, {5});
  }, variant: iPhone);

  testWidgets('two fingers on a row begin it', (t) async {
    await page(t);
    final a = await t.startGesture(on(t, 4, x: 150), pointer: 7),
        b = await t.startGesture(on(t, 4, x: 210), pointer: 8);
    await a.up();
    await b.up();
    await t.pumpAndSettle();
    expect(editing, isTrue);
    expect(chosen, {4});
    expect(done, isEmpty);
    expect(circle(4), findsOneWidget);
  }, variant: iPhone);

  testWidgets('meanwhile a row answers no swipe, and an open one closes', (
    t,
  ) async {
    await page(t, swipes: true);
    final at = words(t, 2);
    await t.drag(find.text('Row 2'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(words(t, 2), lessThan(at - 40));
    change(() => editing = true);
    await t.pumpAndSettle();
    expect(words(t, 2), closeTo(at + 40, .1));
    await t.drag(find.text('Row 2'), const Offset(-200, 0));
    await t.pumpAndSettle();
    expect(words(t, 2), closeTo(at + 40, .1));
    expect(find.text('Flag'), findsNothing);
    change(() => editing = false);
    await t.pumpAndSettle();
    await t.drag(find.text('Row 2'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(words(t, 2), lessThan(at - 40));
  }, variant: iPhone);

  testWidgets('from right to left the circles stand at the right', (t) async {
    await page(t, way: TextDirection.rtl);
    final at = t.getTopRight(find.text('Row 3')).dx;
    change(() => editing = true);
    await t.pumpAndSettle();
    expect(t.getTopRight(find.text('Row 3')).dx, closeTo(at - 40, .1));
    expect(
      t.getTopRight(rowOf(3)).dx - t.getTopRight(circle(3)).dx,
      closeTo(21, .01),
    );
    final finger = await t.startGesture(on(t, 2, x: 362));
    await finger.moveTo(on(t, 4, x: 362));
    await t.pump();
    expect(chosen, {2, 3, 4});
    await finger.up();
    await t.pumpAndSettle();
  }, variant: iPhone);

  testWidgets('a control in the row keeps its state', (t) async {
    await page(
      t,
      trailing: const SizedBox(width: 120, child: GlassTextField()),
    );
    await t.enterText(find.byType(EditableText), 'Kept');
    change(() => editing = true);
    await t.pumpAndSettle();
    expect(find.text('Kept'), findsOneWidget);
    change(() => editing = false);
    await t.pumpAndSettle();
    expect(find.text('Kept'), findsOneWidget);
  }, variant: iPhone);

  testWidgets('with a Mac\'s sizes the circles are 17', (t) async {
    editing = true;
    await page(t, desktop: true);
    expect(t.getSize(circle(3)), const Size(17, 17));
    final mouse = await t.startGesture(
      t.getCenter(circle(3)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(t.getCenter(circle(5)));
    await t.pump();
    expect(chosen, {3, 4, 5});
    await mouse.up();
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump();
    expect(chosen.length, isNot(3), reason: 'Space turns a row over');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('at the largest text the words still clear the circle', (
    t,
  ) async {
    editing = true;
    await page(t, text: 53 / 17);
    expect(words(t, 2) - t.getTopRight(circle(2)).dx, greaterThanOrEqualTo(16));
  }, variant: iPhone);

  testWidgets('a screen reader hears the row as chosen, and no circle', (
    t,
  ) async {
    final reads = t.ensureSemantics();
    editing = true;
    chosen = {3};
    await page(t);
    expect(
      t.getSemantics(find.text('Row 3')),
      isSemantics(
        label: 'Row 3',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    t
        .getSemantics(find.text('Row 5'))
        .owner!
        .performAction(
          t.getSemantics(find.text('Row 5')).id,
          SemanticsAction.tap,
        );
    await t.pump();
    expect(chosen, {3, 5});
    reads.dispose();
  }, variant: iPhone);
}
