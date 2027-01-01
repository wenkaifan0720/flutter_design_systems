import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A field clicked on a Mac, against a film of AppKit's (macOS 27.3): no light and no shade on it, the caret at once, then a ring 3.5 points wide
// round it that closes in within .3 s, whatever brought the keyboard. In a row of a list, and on a phone and an iPad, no ring after a press.
void main() {
  SceneBinding.instance;
  const window = Size(1024, 768);

  Future<void> show(
    WidgetTester t,
    Widget field, {
    TargetPlatform platform = TargetPlatform.macOS,
    Brightness brightness = Brightness.light,
    bool still = false,
  }) async {
    await ready(t, size: window);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: stage(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: still),
              // A field's selection needs an overlay.
              child: Overlay.wrap(
                child: Center(child: SizedBox(width: 240, child: field)),
              ),
            ),
          ),
          color: brightness == Brightness.light
              ? const Color(0xFFFFFFFF)
              : const Color(0xFF1C1E20),
          brightness: brightness,
          size: window,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<TestGesture> click(WidgetTester t, Finder what) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(what));
    await t.pump();
    await mouse.down(t.getCenter(what));
    await t.pump(const Duration(milliseconds: 80));
    await mouse.up();
    return mouse;
  }

  // How far a point is from being as it was: blue stays, red goes.
  int red(Seen now, Seen rest, Offset at) =>
      rest.colour(at)[0] - now.colour(at)[0];

  final fields = <String, Widget>{
    'a search field': const GlassSearchField(),
    'a box': const GlassTextField(
      hintText: 'Name',
      fieldStyle: GlassTextFieldStyle.bordered,
    ),
    'a capsule': const GlassTextField(
      hintText: 'Name',
      fieldStyle: GlassTextFieldStyle.filled,
    ),
    'a capsule of glass': const GlassTextField(
      hintText: 'Message',
      fieldStyle: GlassTextFieldStyle.glass,
    ),
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('on a Mac a click brings a ring round $name', (t) async {
      await show(t, field);
      final what = find.byType(field.runtimeType), box = t.getRect(what);
      final near = box.topCenter - const Offset(0, 1.5),
          far = box.topCenter - const Offset(0, 6);
      final rest = await see(t);
      await click(t, what);
      await t.pump();
      await t.pump(const Duration(milliseconds: 130));
      final coming = await see(t);
      expect(red(coming, rest, far), inInclusiveRange(4, 70));
      await t.pump(const Duration(milliseconds: 300));
      final there = await see(t);
      expect(red(there, rest, near), greaterThan(90));
      expect(red(there, rest, far), lessThan(12));
    });

    testWidgets('on an iPad a click brings none round $name', (t) async {
      await show(t, field, platform: TargetPlatform.iOS);
      final what = find.byType(field.runtimeType), box = t.getRect(what);
      final near = box.topCenter - const Offset(0, 1.5), rest = await see(t);
      await click(t, what);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(red(await see(t), rest, near).abs(), lessThan(12));
    });
  }

  testWidgets(
    'on an iPad keys that come back from a tag to the words bring a ring, keys typed after a click none',
    (t) async {
      await show(
        t,
        GlassTagInput<String>(values: const ['Work'], onChanged: (_) {}),
        platform: TargetPlatform.iOS,
      );
      final box = t.getRect(find.byType(GlassTextField));
      // A finger's ring lies within the outline.
      final near = box.topCenter + const Offset(0, 2), rest = await see(t);
      await t.tapAt(
        box.centerRight - const Offset(24, 0),
        kind: PointerDeviceKind.mouse,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
      await t.pump(const Duration(seconds: 1));
      expect(red(await see(t), rest, near).abs(), lessThan(12));
      // To the tag, and back: what a browser's Tab does with a screen reader on.
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pump(const Duration(seconds: 1));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(red(await see(t), rest, near), greaterThan(60));
    },
  );

  testWidgets('with less motion the ring is there at once', (t) async {
    await show(t, const GlassSearchField(), still: true);
    final box = t.getRect(find.byType(GlassSearchField)), rest = await see(t);
    await click(t, find.byType(GlassSearchField));
    await t.pump();
    final now = await see(t);
    expect(
      red(now, rest, box.topCenter - const Offset(0, 1.5)),
      greaterThan(90),
    );
    expect(red(now, rest, box.topCenter - const Offset(0, 6)), lessThan(12));
  });

  // An app's own part has the ring of the parts here: on a Mac round it or, where there is no room, within its edge; on an iPad always within.
  for (final (platform, inside, out) in [
    (TargetPlatform.macOS, false, true),
    (TargetPlatform.macOS, true, false),
    (TargetPlatform.iOS, false, false),
  ]) {
    testWidgets("an app's own part on ${platform.name}, inside: $inside", (
      t,
    ) async {
      Widget part({required bool shown}) => GlassFocusRing(
        shown: shown,
        shape: const GlassShape.rounded(10),
        inside: inside,
        child: const SizedBox(width: 240, height: 60),
      );
      await show(t, part(shown: false), platform: platform);
      final box = t.getRect(find.byType(GlassFocusRing)), rest = await see(t);
      await show(t, part(shown: true), platform: platform);
      final now = await see(t);
      expect(
        red(now, rest, box.centerLeft - const Offset(2.2, 0)),
        out ? greaterThan(200) : lessThan(12),
      );
      expect(
        red(now, rest, box.centerLeft + const Offset(1.2, 0)),
        out ? lessThan(12) : greaterThan(200),
      );
    });
  }

  testWidgets('light glass typed in is no brighter for a mouse', (t) async {
    await show(t, const GlassSearchField());
    final box = t.getRect(find.byType(GlassSearchField)),
        spot = box.centerRight - const Offset(50, 0);
    final rest = await see(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(spot);
    final over = await see(t);
    await mouse.down(spot);
    final down = await see(t);
    expect(over.at(spot), moreOrLessEquals(rest.at(spot), epsilon: 1));
    expect(down.at(spot), moreOrLessEquals(rest.at(spot), epsilon: 1));
    await mouse.up();
    await t.pump(const Duration(seconds: 1));
  });
}
