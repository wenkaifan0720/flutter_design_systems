import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const green = Color(0xFF34C759);
  Rect at(WidgetTester t, String initials) => t.getRect(
    find
        .ancestor(of: find.text(initials), matching: find.byType(GlassAvatar))
        .first,
  );

  testWidgets(
    'initials sit on a soft colour of their hue, and keep their size at 200 % text',
    (t) async {
      await t.pumpWidget(
        stage(const GlassAvatar(initials: 'MO', color: Color(0xFF0088FF))),
      );
      final small = t.getRect(find.text('MO'));
      expect(at(t, 'MO').size, const Size(40, 40));
      await t.pumpWidget(
        stage(
          const GlassAvatar(initials: 'MO', color: Color(0xFF0088FF)),
          text: 2,
        ),
      );
      expect(at(t, 'MO').size, const Size(40, 40));
      expect(
        t.getRect(find.text('MO')).size,
        small.size,
        reason: 'the letters belong to the circle, not to the text size',
      );
    },
  );

  testWidgets('while the photograph loads, the initials show', (t) async {
    await t.pumpWidget(
      stage(GlassAvatar(image: MemoryImage(Uint8List(8)), initials: 'JK')),
    );
    expect(find.text('JK'), findsOneWidget);
  });

  testWidgets(
    'a presence dot sits at the lower end corner, with a gap round it; on the left, right to left',
    (t) async {
      await ready(t);
      for (final way in TextDirection.values) {
        await t.pumpWidget(
          stage(
            const GlassAvatar(
              initials: 'AL',
              color: Color(0xFFFF8800),
              presenceColor: green,
              size: 80,
            ),
            way: way,
            color: const Color(0xFFFFFFFF),
          ),
        );
        final box = at(t, 'AL'),
            seen = await see(t),
            end = way == TextDirection.ltr ? .875 : .125,
            start = 1 - end;
        final dot = seen.colour(box.topLeft + Offset(80 * end, 80 * .875));
        expect(
          dot[1],
          greaterThan(dot[0] + 60),
          reason: '$way: green at the dot, $dot',
        );
        final gap = seen.colour(
          box.topLeft + Offset(80 * end - 8.2 - 1, 80 * .875),
        );
        expect(gap, [
          255,
          255,
          255,
        ], reason: '$way: the page shows in the gap, $gap');
        final other = seen.colour(box.topLeft + Offset(80 * start, 56));
        expect(
          other[1],
          lessThan(other[0]),
          reason: '$way: no dot at the start, $other',
        );
      }
    },
  );

  testWidgets(
    'a picture says who it is, or nothing; one that presses is a button',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(
        stage(
          const Column(
            children: [
              GlassAvatar(initials: 'MO', semanticLabel: 'Mira Okafor'),
              GlassAvatar(initials: 'JK'),
            ],
          ),
        ),
      );
      final mira = t
          .getSemantics(find.byType(GlassAvatar).first)
          .getSemanticsData();
      expect(mira.label, 'Mira Okafor');
      expect(mira.flagsCollection.isImage, isTrue);
      expect(
        find.bySemanticsLabel('JK'),
        findsNothing,
        reason: 'unnamed, it is left out',
      );
      await t.pumpWidget(
        stage(
          GlassAvatar(
            initials: 'MO',
            semanticLabel: 'Mira Okafor',
            onPressed: () {},
          ),
        ),
      );
      final button = t
          .getSemantics(find.byType(GlassAvatar))
          .getSemanticsData();
      expect(button.flagsCollection.isButton, isTrue);
      expect(
        button.label,
        'Mira Okafor',
        reason: 'its name once, not its letters',
      );
      heard.dispose();
    },
  );

  testWidgets(
    'one that presses answers a tap, Enter and Space, shades under a press and on a desktop under a pointer, and shows the ring',
    (t) async {
      await ready(t);
      var pressed = 0;
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: stage(
            GlassAvatar(
              initials: 'MO',
              color: const Color(0xFF0088FF),
              size: 80,
              onPressed: () => pressed++,
            ),
            color: const Color(0xFFFFFFFF),
          ),
        ),
      );
      final box = at(t, 'MO'), probe = box.topLeft + const Offset(40, 10);
      final rest = (await see(t)).at(probe);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(box.center);
      await t.pumpAndSettle();
      final over = (await see(t)).at(probe);
      expect(
        rest - over,
        closeTo(.046 * rest, 1.5),
        reason: 'a 4.6 % black under the pointer: $rest, $over',
      );
      await mouse.down(box.center);
      await t.pumpAndSettle();
      expect(
        (await see(t)).at(probe),
        lessThan(over - 10),
        reason: 'more while pressed',
      );
      await mouse.up();
      await mouse.removePointer();
      await t.pumpAndSettle();
      expect(pressed, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).colour(box.centerLeft - const Offset(2, 0));
      expect(
        ring[2],
        greaterThan(ring[0] + 80),
        reason: 'the blue ring at its edge: $ring',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(pressed, 3);
    },
  );

  testWidgets(
    'under a pointer a 4.6 % black in the light and a 4.8 % white in the dark, at once on a desktop',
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
              child: GlassAvatar(
                key: ValueKey(brightness),
                initials: 'MO',
                color: const Color(0xFF0088FF),
                size: 80,
                onPressed: () {},
              ),
            ),
            brightness: brightness,
            color: brightness == Brightness.light
                ? const Color(0xFFFFFFFF)
                : const Color(0xFF000000),
          ),
        );
        await t.pumpAndSettle();
        final box = at(t, 'MO'), probe = box.topLeft + const Offset(40, 10);
        final rest = (await see(t)).at(probe);
        await mouse.moveTo(box.center);
        final first = (await see(t)).at(probe);
        await t.pumpAndSettle();
        final over = (await see(t)).at(probe);
        expect(
          over - rest,
          closeTo(
            brightness == Brightness.light ? -.046 * rest : .048 * (255 - rest),
            1.5,
          ),
          reason: '$brightness: $rest, $over',
        );
        expect(first, over, reason: 'at once');
      }
      await mouse.removePointer();
    },
  );

  testWidgets(
    'a group shows five, counts the rest, and starts on the right right to left',
    (t) async {
      final heard = t.ensureSemantics();
      final people = [
        for (final n in const ['AA', 'BB', 'CC', 'DD', 'EE', 'FF', 'GG', 'HH'])
          GlassAvatar(initials: n, semanticLabel: n),
      ];
      await t.pumpWidget(stage(GlassAvatarGroup(size: 40, children: people)));
      expect(find.text('FF'), findsNothing);
      expect(find.text('+3'), findsOneWidget);
      expect(at(t, 'AA').size, const Size(40, 40));
      expect(
        at(t, 'BB').left - at(t, 'AA').left,
        33,
        reason: 'the next covers a little under a fifth',
      );
      expect(t.getRect(find.byType(GlassAvatarGroup)).width, 33 * 5 + 40);
      await t.pumpWidget(
        stage(
          GlassAvatarGroup(size: 40, children: people),
          way: TextDirection.rtl,
        ),
      );
      expect(at(t, 'AA').left, greaterThan(at(t, 'BB').left));
      await t.pumpWidget(
        stage(
          GlassAvatarGroup(
            semanticLabel: 'AA, BB and 6 more',
            children: people,
          ),
        ),
      );
      expect(find.bySemanticsLabel('AA, BB and 6 more'), findsOneWidget);
      expect(
        find.bySemanticsLabel('CC'),
        findsNothing,
        reason: 'named as a whole, its avatars are not read one by one',
      );
      heard.dispose();
    },
  );

  double high(WidgetTester t, String words) =>
      t.getRect(find.text(words)).height / 1.2;

  testWidgets('letters are as large in their circle as in Contacts', (t) async {
    for (final size in [22.0, 45.0, 215.0]) {
      await t.pumpWidget(stage(GlassAvatar(initials: 'I', size: size)));
      expect(high(t, 'I'), closeTo(size * .465, .6), reason: '$size');
    }
    final card = t.widget<Text>(find.text('I')).style!.fontWeight;
    expect(card, FontWeight.w400, reason: "a card's letters are regular");
  });

  testWidgets('a circle under 18 points has one letter, a larger one', (
    t,
  ) async {
    await t.pumpWidget(stage(const GlassAvatar(initials: 'MO', size: 16)));
    expect(find.text('MO'), findsNothing);
    expect(high(t, 'M'), greaterThan(16 * .55));
    await t.pumpWidget(stage(const GlassAvatar(initials: 'MO', size: 18)));
    expect(find.text('MO'), findsOneWidget);
  });

  testWidgets('letters too wide for their circle are drawn smaller', (t) async {
    await t.pumpWidget(stage(const GlassAvatar(initials: 'MWM')));
    final circle = at(t, 'MWM'), words = t.getRect(find.text('MWM'));
    expect(words.width, lessThan(circle.width * .87));
    expect(words.center.dx, closeTo(circle.center.dx, .1));
  });

  testWidgets(
    'in a group letters stand in the middle of what the next circle leaves, either way round',
    (t) async {
      for (final way in TextDirection.values) {
        for (final size in [22.0, 40.0]) {
          await t.pumpWidget(
            stage(
              GlassAvatarGroup(
                size: size,
                children: const [
                  GlassAvatar(initials: 'MW'),
                  GlassAvatar(initials: 'I'),
                  GlassAvatar(initials: 'WM'),
                ],
              ),
              way: way,
            ),
          );
          final first = at(t, 'MW'), next = at(t, 'I').inflate(2);
          final seen = way == TextDirection.ltr
              ? Rect.fromLTRB(first.left, 0, next.left, 1)
              : Rect.fromLTRB(next.right, 0, first.right, 1);
          final words = t.getRect(find.text('MW'));
          expect(words.center.dx, closeTo(seen.center.dx, .1));
          expect(words.width, lessThan(seen.width - .09 * size));
          for (final other in ['I', 'WM']) {
            expect(high(t, other), closeTo(high(t, 'MW'), .1), reason: other);
          }
          final last = at(t, 'WM');
          expect(
            t.getRect(find.text('WM')).center.dx,
            closeTo(last.center.dx, .1),
            reason: 'nothing covers the last one',
          );
        }
      }
    },
  );

  testWidgets('a group of narrow letters has them as large as one alone', (
    t,
  ) async {
    Widget group(List<String> all) => stage(
      GlassAvatarGroup(
        max: 2,
        children: [for (final one in all) GlassAvatar(initials: one)],
      ),
    );
    await t.pumpWidget(group(['I', 'J']));
    expect(high(t, 'I'), closeTo(40 * .465, .6));
    await t.pumpWidget(group(['MW', 'I', 'J', 'K']));
    expect(high(t, 'I'), lessThan(40 * .4));
    expect(high(t, '+2'), closeTo(high(t, 'I'), .1), reason: 'the number too');
  });

  testWidgets('in a group each circle is cut from the one before by a gap', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        const GlassAvatarGroup(
          size: 80,
          children: [
            GlassAvatar(initials: 'AA', color: Color(0xFFFF0000)),
            GlassAvatar(initials: 'BB', color: Color(0xFF00AA00)),
          ],
        ),
        color: const Color(0xFFFFFFFF),
      ),
    );
    final b = at(t, 'BB'), seen = await see(t);
    expect(seen.colour(b.centerLeft + const Offset(-1, 0)), [
      255,
      255,
      255,
    ], reason: 'the page in the gap');
    expect(
      seen.colour(b.centerLeft + const Offset(-6, 0)),
      isNot([255, 255, 255]),
      reason: 'the first circle beyond the gap',
    );
  });

  testWidgets('a tap on a picture does nothing and it takes no focus', (
    t,
  ) async {
    await t.pumpWidget(stage(const GlassAvatar(initials: 'MO')));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<GlassAvatar>(),
      isNull,
    );
  });

  testWidgets(
    "a photograph is decoded no larger than it is shown: its shorter side at the circle's pixels",
    (t) async {
      final png = await t.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          const Rect.fromLTWH(0, 0, 1200, 600),
          Paint()..color = const Color(0xFF336699),
        );
        final picture = await recorder.endRecording().toImage(1200, 600);
        return (await picture.toByteData(format: ui.ImageByteFormat.png))!
            .buffer
            .asUint8List();
      });
      await t.pumpWidget(
        stage(
          Center(
            child: GlassAvatar(image: MemoryImage(png!), initials: 'MO'),
          ),
        ),
      );
      for (
        var i = 0;
        i < 10 &&
            t
                .widgetList<RawImage>(find.byType(RawImage))
                .every((raw) => raw.image == null);
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await t.pump();
      }
      final pixels =
          (40 *
                  MediaQuery.devicePixelRatioOf(
                    t.element(find.byType(GlassAvatar)),
                  ))
              .ceil();
      final shown = t.widget<RawImage>(find.byType(RawImage)).image!;
      expect([shown.width, shown.height], [pixels * 2, pixels]);
    },
  );
}
