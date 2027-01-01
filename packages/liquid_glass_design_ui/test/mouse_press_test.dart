import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A mouse's press on glass, against a film of AppKit's and SwiftUI's glass buttons (macOS 27.3, 60 frames a second): 2.6 points longer
// whatever its size, there in the first frame, back in an eighth of a second; the pointer's shade gives way where it is pressed, and leaves with a
// pointer that slides off; dark glass lights up by 32 levels at the pointer and 14 at its ends. A finger keeps its own answer, and so does a mouse where the parts have a phone's sizes.
void main() {
  SceneBinding.instance;
  const part = Key('part');

  Future<void> show(
    WidgetTester t,
    Widget child, {
    TargetPlatform platform = TargetPlatform.macOS,
    Brightness brightness = Brightness.light,
    Color color = const Color(0xFFFFFFFF),
  }) async {
    await ready(t, size: const Size(1024, 768));
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        // An iPad's window, not an iPhone's.
        child: stage(
          child,
          color: color,
          brightness: brightness,
          size: const Size(1024, 768),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget button({Color? tint, double width = 107}) => GlassButton(
    tint: tint,
    onPressed: () {},
    child: SizedBox(key: part, width: width - 28, height: 14),
  );

  // How many times larger the part is than at rest, by what is on it.
  double Function() scale(WidgetTester t) {
    double wide() =>
        t.getBottomRight(find.byKey(part)).dx -
        t.getTopLeft(find.byKey(part)).dx;
    final rest = wide();
    return () => wide() / rest;
  }

  Future<TestGesture> over(WidgetTester t, Finder what) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(what));
    await t.pumpAndSettle();
    return mouse;
  }

  for (final width in [60.0, 107.0, 240.0]) {
    testWidgets('glass $width long gets 2.6 points longer at once', (t) async {
      await show(t, button(width: width));
      final long = t.getSize(find.byType(GlassButton)).width, by = scale(t);
      final mouse = await over(t, find.byType(GlassButton));
      expect(by(), 1, reason: 'under the pointer');
      await mouse.down(t.getCenter(find.byType(GlassButton)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      expect((by() - 1) * long, moreOrLessEquals(2.6, epsilon: .05));
      await mouse.moveBy(const Offset(0, 30));
      await t.pump(const Duration(milliseconds: 300));
      expect((by() - 1) * long, moreOrLessEquals(2.6, epsilon: .05));
      expect(
        t.getCenter(find.byKey(part)),
        offsetMoreOrLessEquals(t.getCenter(find.byType(GlassButton))),
        reason: 'a mouse pulls nothing out of shape',
      );
      await mouse.up();
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect((by() - 1) * long, inInclusiveRange(.6, 2.0));
      await t.pump(const Duration(milliseconds: 60));
      expect((by() - 1) * long, moreOrLessEquals(0, epsilon: .3));
      await t.pumpAndSettle();
      expect(by(), 1);
    });
  }

  testWidgets('a finger grows it as ever, and a mouse does on an iPad', (
    t,
  ) async {
    for (final (platform, kind) in [
      (TargetPlatform.macOS, PointerDeviceKind.touch),
      (TargetPlatform.iOS, PointerDeviceKind.mouse),
    ]) {
      await show(t, button(), platform: platform);
      final long = t.getSize(find.byType(GlassButton)).longestSide,
          by = scale(t);
      final finger = await t.startGesture(
        t.getCenter(find.byType(GlassButton)),
        kind: kind,
      );
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect((by() - 1) * long, moreOrLessEquals(16, epsilon: .2));
      await finger.up();
      await t.pumpAndSettle();
    }
  });

  testWidgets('light glass loses the shade where it is pressed', (t) async {
    await show(t, button());
    final place = t.getRect(find.byType(GlassButton)),
        middle = place.topCenter + const Offset(0, 5),
        end = place.centerLeft + const Offset(9, 0);
    final rest = await see(t);
    final mouse = await over(t, find.byType(GlassButton));
    final under = await see(t);
    expect(rest.at(middle) - under.at(middle), inInclusiveRange(8, 13));
    await mouse.down(place.center);
    final down = await see(t);
    expect(down.at(middle), moreOrLessEquals(rest.at(middle), epsilon: 2));
    expect(down.at(end) - under.at(end), inInclusiveRange(1, 5));
    await mouse.up();
    final up = await see(t);
    expect(up.at(end), moreOrLessEquals(rest.at(end), epsilon: 2));
    await t.pumpAndSettle();
    expect((await see(t)).changed(under, by: 1), Rect.zero);
  });

  testWidgets('a press that slides off keeps the size and loses the shade', (
    t,
  ) async {
    await show(t, button());
    final place = t.getRect(find.byType(GlassButton)),
        end = place.centerLeft + const Offset(9, 0),
        by = scale(t);
    final rest = await see(t), mouse = await over(t, find.byType(GlassButton));
    await mouse.down(place.center);
    final down = await see(t), large = by();
    await mouse.moveTo(place.center + const Offset(0, 40));
    final off = await see(t, const Duration(milliseconds: 100));
    expect(by(), moreOrLessEquals(large, epsilon: .001));
    expect(off.at(end), moreOrLessEquals(rest.at(end), epsilon: 2));
    expect(off.at(end) - down.at(end), greaterThan(5));
    await mouse.moveTo(place.center);
    final back = await see(t, const Duration(milliseconds: 400));
    expect(by(), moreOrLessEquals(large, epsilon: .001));
    expect(back.at(end), moreOrLessEquals(down.at(end), epsilon: 1));
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets("a tab bar's glass answers a mouse as a finger", (t) async {
    await show(
      t,
      const Glass(
        touch: GlassTouch.bar(),
        child: SizedBox(key: part, width: 200, height: 36),
      ),
    );
    final by = scale(t);
    final mouse = await t.startGesture(
      t.getCenter(find.byKey(part)),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect((by() - 1) * 200, greaterThan(12));
    await mouse.up();
    await t.pumpAndSettle();
  });

  for (final field in const [
    GlassSearchField(),
    GlassTextField(fieldStyle: GlassTextFieldStyle.glass),
  ]) {
    testWidgets(
      '${field.runtimeType}: glass that is typed in lights up under a finger, not under a mouse',
      (t) async {
        await show(
          t,
          Overlay.wrap(
            child: Center(child: SizedBox(width: 300, child: field)),
          ),
          brightness: Brightness.dark,
          color: const Color(0xFF1C1E20),
        );
        final place = t.getRect(find.byWidget(field)), rest = await see(t);
        // A mouse's press puts the caret in it at once, so it comes last.
        for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
          final press = await t.startGesture(
            place.center + const Offset(60, 0),
            kind: kind,
          );
          await t.pump();
          await t.pump(const Duration(milliseconds: 80));
          // Beside the pointer, clear of the caret.
          final by = place.center + const Offset(75, 0);
          expect(
            (await see(t)).colour(by),
            kind == PointerDeviceKind.mouse
                ? rest.colour(by)
                : isNot(rest.colour(by)),
            reason: '$kind',
          );
          await press.cancel();
          await t.pumpAndSettle();
        }
      },
    );
  }

  // Filmed on a Mac: a button pressed in an alert or in a popover changes, and the glass they are on doesn't.
  final opened = <String, Widget>{
    'an alert': GlassAlert(
      title: 'Leave without saving?',
      content: const SizedBox(key: part, width: 200, height: 60),
      actions: [GlassAlertAction(label: 'Leave', onPressed: () {})],
    ),
    'a popover': GlassPopover(
      open: true,
      onOpenChanged: (_) {},
      content: (context) => const SizedBox(key: part, width: 200, height: 90),
      child: const SizedBox(width: 60, height: 30),
    ),
  };
  for (final MapEntry(key: name, value: child) in opened.entries) {
    testWidgets('the glass of $name stays as it is under a mouse', (t) async {
      await show(t, Overlay.wrap(child: Center(child: child)));
      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        final place = t.getRect(find.byKey(part)), rest = await see(t);
        final press = await t.startGesture(place.center, kind: kind);
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        await press.moveBy(const Offset(40, 30));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        final changed = (await see(t)).changed(rest, by: 1);
        // An alert's still gives under a finger.
        final gives = kind == PointerDeviceKind.touch && name == 'an alert';
        expect(changed, gives ? isNot(Rect.zero) : Rect.zero, reason: '$kind');
        await press.up();
        await t.pumpAndSettle();
      }
    });
  }

  testWidgets('dark glass lights up round the pointer', (t) async {
    await show(
      t,
      button(),
      brightness: Brightness.dark,
      color: const Color(0xFF1C1E20),
    );
    final place = t.getRect(find.byType(GlassButton)),
        middle = place.topCenter + const Offset(0, 5),
        end = place.centerLeft + const Offset(9, 0);
    final mouse = await over(t, find.byType(GlassButton));
    final under = await see(t);
    await mouse.down(place.center);
    final down = await see(t);
    expect(down.at(middle) - under.at(middle), inInclusiveRange(26, 38));
    expect(down.at(end) - under.at(end), inInclusiveRange(9, 20));
    await mouse.up();
    final up = await see(t);
    expect(up.at(middle), greaterThan(under.at(middle) + 22));
    await t.pumpAndSettle();
    expect((await see(t)).changed(under, by: 1), Rect.zero);
  });

  testWidgets(
    "a bar's symbol stays as it is under a mouse and under a finger",
    (t) async {
      await show(
        t,
        SizedBox(
          width: 400,
          child: GlassNavigationBar(
            title: const Text('Trips'),
            trailing: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    icon: const SizedBox.square(key: part, dimension: 16),
                    semanticLabel: 'Add',
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      double shown() => t
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.byKey(part),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      final mouse = await over(t, find.byKey(part)), by = scale(t);
      await mouse.down(t.getCenter(find.byKey(part)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(shown(), 1);
      expect((by() - 1) * 36, moreOrLessEquals(2.6, epsilon: .3));
      await mouse.up();
      await t.pumpAndSettle();
      final finger = await t.startGesture(t.getCenter(find.byKey(part)));
      await t.pump();
      expect(shown(), 1);
      await finger.up();
      await t.pumpAndSettle();
    },
  );
}
