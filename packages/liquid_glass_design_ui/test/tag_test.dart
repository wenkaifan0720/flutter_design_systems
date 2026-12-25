import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope, RawTapTargetScope;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const white = Color(0xFFFFFFFF);
  Finder cross(String words) => find.descendant(
    of: find.ancestor(of: find.text(words), matching: find.byType(GlassTag)),
    matching: find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter.runtimeType.toString() == '_Cross',
    ),
  );

  testWidgets(
    'a capsule of the accent at 14 %, 26 % in the dark; the cross at its end, at its start right to left',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          GlassTag(label: const Text('Hiking'), onDeleted: () {}),
          color: white,
        ),
      );
      var tag = t.getRect(find.byType(GlassTag)), seen = await see(t);
      expect(seen.colour(tag.centerLeft + const Offset(5, 0)), [219, 238, 255]);
      expect(
        t.getRect(cross('Hiking')).center.dx,
        greaterThan(t.getRect(find.text('Hiking')).right),
      );
      expect(t.getRect(cross('Hiking')).size, const Size(18, 18));
      expect(t.getTopLeft(find.text('Hiking')).dx - tag.left, 10);
      await t.pumpWidget(
        stage(
          GlassTag(label: const Text('Hiking'), onDeleted: () {}),
          color: const Color(0xFF000000),
          brightness: Brightness.dark,
        ),
      );
      await t.pumpAndSettle();
      tag = t.getRect(find.byType(GlassTag));
      seen = await see(t);
      expect(seen.colour(tag.centerLeft + const Offset(5, 0)), [0, 38, 66]);
      await t.pumpWidget(
        stage(
          GlassTag(label: const Text('Hiking'), onDeleted: () {}),
          way: TextDirection.rtl,
        ),
      );
      expect(
        t.getRect(cross('Hiking')).center.dx,
        lessThan(t.getRect(find.text('Hiking')).left),
      );
    },
  );

  testWidgets(
    'only the cross removes it: a tap on it, or Enter, Space, Delete or Backspace from the keyboard',
    (t) async {
      var gone = 0;
      await t.pumpWidget(
        stage(GlassTag(label: const Text('Hiking'), onDeleted: () => gone++)),
      );
      await t.tap(find.text('Hiking'));
      expect(gone, 0);
      await t.tap(cross('Hiking'));
      expect(gone, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      for (final key in [
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.backspace,
      ]) {
        await t.sendKeyEvent(key);
      }
      await t.pump();
      expect(gone, 5);
    },
  );

  testWidgets(
    'on a desktop a soft circle round the cross under a pointer; pressed, the capsule deepens; the ring goes round the whole tag',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: stage(
            GlassTag(label: const Text('Hiking'), onDeleted: () {}),
            color: white,
          ),
        ),
      );
      final tag = t.getRect(find.byType(GlassTag)),
          x = t.getRect(cross('Hiking')),
          rim = x.centerLeft + const Offset(2, 0);
      final rest = (await see(t)).colour(rim),
          wash = (await see(t)).colour(tag.centerLeft + const Offset(5, 0));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(x.center);
      await t.pumpAndSettle();
      expect(
        rest[0] - (await see(t)).colour(rim)[0],
        closeTo(.046 * rest[0], 1.5),
        reason: 'a circle of 4.6 % black round the cross',
      );
      await mouse.down(x.center);
      await t.pumpAndSettle();
      expect(
        (await see(t)).colour(tag.centerLeft + const Offset(5, 0))[0],
        lessThan(wash[0] - 10),
        reason: 'the capsule deepens',
      );
      await mouse.up();
      await mouse.moveTo(Offset.zero);
      await t.pumpAndSettle();
      await mouse.removePointer();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).colour(tag.centerLeft - const Offset(2, 0));
      expect(
        ring[0],
        lessThan(60),
        reason: 'the accent ring at the tag start, far from the cross: $ring',
      );
    },
  );

  testWidgets(
    'the circle under a pointer is a 4.6 % black in the light and a 4.8 % white in the dark, at once on a desktop',
    (t) async {
      await ready(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final brightness in Brightness.values) {
        await mouse.moveTo(Offset.zero);
        await t.pumpWidget(
          stage(
            RawPlatformScope(
              platform: TargetPlatform.macOS,
              child: GlassTag(
                key: ValueKey(brightness),
                label: const Text('Hiking'),
                onDeleted: () {},
              ),
            ),
            brightness: brightness,
            color: brightness == Brightness.light
                ? white
                : const Color(0xFF000000),
          ),
        );
        await t.pumpAndSettle();
        final x = t.getRect(cross('Hiking')),
            rim = x.centerLeft + const Offset(2, 0);
        final rest = (await see(t)).at(rim);
        await mouse.moveTo(x.center);
        final first = (await see(t)).at(rim);
        await t.pumpAndSettle();
        final over = (await see(t)).at(rim);
        final want = brightness == Brightness.light
            ? -.046 * rest
            : .048 * (255 - rest);
        expect(
          over - rest,
          closeTo(want, 1.5),
          reason: '$brightness: $rest, $over',
        );
        expect(first, over, reason: 'at once');
      }
      await mouse.removePointer();
    },
  );

  testWidgets(
    'a screen reader hears its words, then the cross as a button; with no cross, its words alone',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(
        stage(
          GlassTag(
            label: const Text('Hiking'),
            onDeleted: () {},
            deleteLabel: 'Remove Hiking',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Hiking'), findsOneWidget);
      expect(
        t.getSemantics(find.bySemanticsLabel('Remove Hiking')),
        matchesSemantics(
          label: 'Remove Hiking',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      await t.pumpWidget(stage(const GlassTag(label: Text('Autumn'))));
      expect(find.bySemanticsLabel('Autumn'), findsOneWidget);
      expect(cross('Autumn'), findsNothing);
      expect(
        t.getTopRight(find.byType(GlassTag)).dx -
            t.getTopRight(find.text('Autumn')).dx,
        10,
      );
      heard.dispose();
    },
  );

  testWidgets(
    'one that can not be used is at half its strength and its cross takes nothing; a long one ends in an ellipsis',
    (t) async {
      var gone = 0;
      await t.pumpWidget(
        stage(
          GlassTag(
            label: const Text('Hiking'),
            onDeleted: () => gone++,
            enabled: false,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(cross('Hiking'), warnIfMissed: false);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.backspace);
      expect(gone, 0);
      expect(
        t.layers
            .whereType<OpacityLayer>()
            .map((l) => l.alpha)
            .where((a) => a != null && a < 255)
            .single,
        128,
      );
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 120,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GlassTag(
                label: const Text('A very long walk indeed'),
                onDeleted: () {},
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      expect(t.getRect(find.byType(GlassTag)).width, lessThanOrEqualTo(120));
    },
  );

  Widget several(
    TargetPlatform platform, {
    double text = 1,
    TextDirection way = TextDirection.ltr,
    ValueChanged<String>? onDeleted,
  }) => RawPlatformScope(
    platform: platform,
    child: stage(
      SizedBox(
        width: 160,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final words in ['Lakes', 'Sun', 'Huts', 'Tarn'])
              GlassTag(
                label: Text(words),
                onDeleted: words == 'Sun' ? null : () => onDeleted?.call(words),
              ),
          ],
        ),
      ),
      text: text,
      way: way,
    ),
  );

  testWidgets(
    'with a cross and without one tags are of one height, their words on one line, at every text size',
    (t) async {
      for (final (platform, high) in [
        (TargetPlatform.macOS, 18.0),
        (TargetPlatform.iOS, null),
      ]) {
        for (final way in TextDirection.values) {
          for (final text in [.85, 1.0, 1.5, 3.1]) {
            await t.pumpWidget(const SizedBox());
            await t.pumpWidget(several(platform, text: text, way: way));
            final why = '$platform, $way, text x$text',
                lakes = t.getRect(find.widgetWithText(GlassTag, 'Lakes')),
                sun = t.getRect(find.widgetWithText(GlassTag, 'Sun'));
            expect(lakes.height, sun.height, reason: why);
            expect(
              t.getRect(find.text('Lakes')).top - lakes.top,
              t.getRect(find.text('Sun')).top - sun.top,
              reason: why,
            );
            if (text == 1 && high != null) expect(lakes.height, high);
            final x = t.getRect(cross('Lakes'));
            expect(
              x.top >= lakes.top && x.bottom <= lakes.bottom,
              isTrue,
              reason: why,
            );
          }
        }
      }
    },
  );

  testWidgets(
    'the cross takes a press as far above and below a low tag as a pointer or a finger needs; the words there take none',
    (t) async {
      final gone = <String>[];
      for (final (platform, least) in [
        (TargetPlatform.macOS, 24.0),
        (TargetPlatform.iOS, 28.0),
      ]) {
        for (final way in TextDirection.values) {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            RawTapTargetScope(
              targets: glassTapTargets,
              child: several(platform, way: way, onDeleted: gone.add),
            ),
          );
          final tag = t.getRect(find.widgetWithText(GlassTag, 'Lakes')),
              x = t.getRect(cross('Lakes')).center.dx,
              past = (least - tag.height) / 2;
          expect(past, greaterThan(1));
          gone.clear();
          await t.tapAt(Offset(x, tag.bottom + past - .5));
          expect(gone, ['Lakes'], reason: '$platform, $way');
          await t.tapAt(Offset(x, tag.bottom + past + .5));
          await t.tapAt(
            Offset(t.getRect(find.text('Lakes')).center.dx, tag.bottom + 1),
          );
          expect(gone, ['Lakes'], reason: '$platform, $way');
          // From above, in the row under it.
          final below = t.getRect(find.widgetWithText(GlassTag, 'Tarn'));
          expect(below.top, greaterThan(tag.bottom));
          await t.tapAt(
            Offset(t.getRect(cross('Tarn')).center.dx, below.top - past + .5),
          );
          expect(gone, ['Lakes', 'Tarn'], reason: '$platform, $way');
        }
      }
    },
  );
}
