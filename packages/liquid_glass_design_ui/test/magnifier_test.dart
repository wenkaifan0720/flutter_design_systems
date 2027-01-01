import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/magnifier.dart';
import 'package:liquid_glass_design_ui/src/needs.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:ui_core/ui_core.dart';

import 'pixels.dart';

// The drop of glass over the words while a finger holds the caret or pulls a handle.
void main() {
  final phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  const page = Key('page');

  Widget app({Widget? field}) => RepaintBoundary(
    key: page,
    child: GlassApp(
      home: Align(
        alignment: const Alignment(0, -.2),
        child: SizedBox(
          width: 320,
          child:
              field ??
              GlassTextField(
                maxLines: 5,
                controller: TextEditingController(
                  text: 'one two three four five six seven eight nine',
                ),
              ),
        ),
      ),
    ),
  );

  Future<void> open(WidgetTester t, Widget app) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.runAsync(() => GlassPrograms.bring([.lens]));
    await t.pumpWidget(app);
    await t.pumpAndSettle();
  }

  // A finger that holds the words of the first line at [x] of the field, typed in already.
  Future<TestGesture> hold(WidgetTester t, {double x = 120}) async {
    final field = t.getRect(find.byType(EditableText));
    await t.tapAt(field.topLeft + const Offset(20, 8));
    await t.pump(const Duration(seconds: 1));
    final finger = await t.startGesture(field.topLeft + Offset(x, 8));
    await t.pump(const Duration(milliseconds: 510));
    await t.pump();
    return finger;
  }

  MagnifierDrop drop(WidgetTester t) =>
      t.widget(find.byType(MagnifierDrop, skipOffstage: false));

  testWidgets('it comes out of the line, stands over it and goes back', (
    t,
  ) async {
    await open(t, app());
    final line = t.getRect(find.byType(EditableText)).top + 8,
        finger = await hold(t);
    await t.pump(const Duration(milliseconds: 60));
    final early = drop(t);
    expect(early.box.width, lessThan(MagnifierMotion.size.width * .6));
    expect(early.there, lessThan(.5));
    await t.pump(const Duration(seconds: 1));
    final rest = drop(t),
        finger120 = t.getRect(find.byType(EditableText)).left + 120,
        at = rest.box.center.dx;
    expect(rest.box.width, moreOrLessEquals(114, epsilon: .5));
    expect(rest.box.height, moreOrLessEquals(88, epsilon: .5));
    // Over the caret, which stands beside the letter that the finger is on.
    expect(at, moreOrLessEquals(finger120, epsilon: 9));
    expect(
      rest.focus.dy - rest.box.center.dy,
      moreOrLessEquals(MagnifierMotion.above, epsilon: .5),
    );
    expect(rest.focus.dy, moreOrLessEquals(line, epsilon: 4));
    expect(rest.zoom, 1.25);
    expect(rest.there, 1);
    await finger.moveBy(const Offset(30, 0));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    expect(drop(t).box.center.dx, moreOrLessEquals(at + 30, epsilon: 1));
    await finger.up();
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    expect(drop(t).there, inExclusiveRange(0, 1));
    expect(drop(t).box.center.dy, greaterThan(rest.box.center.dy));
    await t.pumpAndSettle();
    expect(find.byType(MagnifierDrop), findsNothing);
    expect(MagnifierController().shown, isFalse);
  }, variant: phones);

  testWidgets('it shows the words under the finger', (t) async {
    await open(t, app());
    final before = await pixelsOf(t, find.byKey(page)), finger = await hold(t);
    await t.pump(const Duration(seconds: 1));
    final now = await pixelsOf(t, find.byKey(page)), box = drop(t).box;
    int dark(List<int> px) {
      var n = 0;
      for (var y = box.top.ceil() + 20; y < box.bottom - 20; y++) {
        for (var x = box.left.ceil() + 20; x < box.right - 20; x++) {
          if (px[(y * 402 + x) * 4] < 90) n++;
        }
      }
      return n;
    }

    // Nothing but the empty page lies there; in the drop are the letters of the line.
    expect(dark(before), 0);
    expect(dark(now), greaterThan(300));
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'it goes as the finger leaves the line downwards, and comes back',
    (t) async {
      await open(
        t,
        app(
          field: GlassTextField(
            controller: TextEditingController(text: 'one two three four'),
          ),
        ),
      );
      final finger = await hold(t);
      await t.pump(const Duration(seconds: 1));
      await finger.moveBy(const Offset(0, 90));
      await t.pumpAndSettle();
      expect(find.byType(MagnifierDrop), findsNothing);
      await finger.moveBy(const Offset(0, -90));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(MagnifierDrop), findsOneWidget);
      await finger.up();
      await t.pumpAndSettle();
      expect(find.byType(MagnifierDrop), findsNothing);
    },
    variant: phones,
  );

  testWidgets('it stays on the screen at its sides', (t) async {
    await open(t, app());
    final finger = await hold(t, x: 2);
    await t.pump(const Duration(seconds: 1));
    expect(drop(t).box.left, greaterThan(9.9));
    // It shows the field from a little before its words, so the caret is in it, if not in its middle.
    final words = t.getRect(find.byType(EditableText)).left,
        seen = drop(t).box.width / drop(t).zoom / 2;
    expect(
      drop(t).focus.dx - seen,
      moreOrLessEquals(words - MagnifierMotion.beside, epsilon: .5),
    );
    await finger.up();
    await t.pumpAndSettle();
  }, variant: phones);

  testWidgets('with Reduce Motion it fades in its place', (t) async {
    await open(t, RawMotionScope(mode: RawMotionMode.reduced, child: app()));
    final finger = await hold(t);
    await t.pump(const Duration(milliseconds: 60));
    expect(drop(t).box.width, 114);
    expect(drop(t).there, lessThan(.5));
    await finger.up();
    await t.pumpAndSettle();
  }, variant: phones);

  testWidgets('with Reduce Transparency it is a plain one', (t) async {
    await open(t, NeedsScope(dense: true, child: app()));
    final finger = await hold(t);
    await t.pump(const Duration(seconds: 1));
    final plain = find.byType(RawMagnifier);
    expect(t.getSize(plain).width, moreOrLessEquals(114, epsilon: .5));
    expect(find.byType(MagnifierDrop), findsNothing);
    await finger.up();
    await t.pumpAndSettle();
    expect(plain, findsNothing);
  }, variant: phones);

  testWidgets('a Mac has none', (t) async {
    await open(t, app());
    final finger = await hold(t);
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(MagnifierDrop), findsNothing);
    expect(find.byType(RawMagnifier), findsNothing);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('every field has it', (t) async {
    for (final field in [
      const GlassTextField(),
      const GlassPasswordField(),
      const GlassSearchField(),
      GlassNumberField(value: 1, onChanged: (_) {}),
      GlassTagInput<String>(values: const [], onChanged: (_) {}),
    ]) {
      await t.pumpWidget(app(field: field));
      await t.pumpAndSettle();
      expect(
        t
            .widget<EditableText>(find.byType(EditableText))
            .magnifierConfiguration,
        glassMagnifier(null),
        reason: '$field',
      );
    }
  }, variant: phones);
}
