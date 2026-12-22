import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  Finder words(String s) =>
      find.descendant(of: find.byType(GlassLink), matching: find.text(s));
  TextStyle drawn(WidgetTester t, String s) => t
      .widget<RichText>(
        find.descendant(of: words(s), matching: find.byType(RichText)),
      )
      .text
      .style!;

  testWidgets(
    'it is in the accent; one that can not be used is in the second ink and takes no tap',
    (t) async {
      var taps = 0;
      await t.pumpWidget(
        stage(
          Column(
            children: [
              GlassLink(
                onPressed: () => taps++,
                child: const Text('Trail notes'),
              ),
              const GlassLink(onPressed: null, child: Text('Map')),
            ],
          ),
        ),
      );
      expect(drawn(t, 'Trail notes').color, const Color(0xFF0088FF));
      expect(drawn(t, 'Map').color, const Color(0x993C3C43));
      await t.tap(words('Map'), warnIfMissed: false);
      await t.tap(words('Trail notes'));
      expect(taps, 1);
    },
  );

  testWidgets(
    'on a desktop a line comes under it with a pointer, never with a finger; it dims while pressed',
    (t) async {
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: stage(
            GlassLink(onPressed: () {}, child: const Text('Trail notes')),
          ),
        ),
      );
      expect(drawn(t, 'Trail notes').decoration, TextDecoration.none);
      final finger = await t.startGesture(t.getCenter(words('Trail notes')));
      await t.pumpAndSettle();
      expect(drawn(t, 'Trail notes').decoration, TextDecoration.none);
      expect(drawn(t, 'Trail notes').color!.a, closeTo(.55, .01));
      await finger.up();
      await t.pumpAndSettle();
      expect(drawn(t, 'Trail notes').color!.a, 1);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(t.getCenter(words('Trail notes')));
      await t.pumpAndSettle();
      expect(drawn(t, 'Trail notes').decoration, TextDecoration.underline);
      await mouse.moveTo(Offset.zero);
      await t.pumpAndSettle();
      expect(drawn(t, 'Trail notes').decoration, TextDecoration.none);
      await mouse.removePointer();
    },
  );

  testWidgets(
    'Enter and Space follow it, and the keyboard ring goes round it',
    (t) async {
      await ready(t);
      var taps = 0;
      await t.pumpWidget(
        stage(
          GlassLink(
            onPressed: () => taps++,
            child: const Text('Trail notes', style: TextStyle(fontSize: 30)),
          ),
          color: const Color(0xFFFFFFFF),
        ),
      );
      final box = t.getRect(find.byType(GlassLink));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).colour(box.centerLeft + const Offset(1, 0));
      expect(
        ring[0],
        lessThan(60),
        reason: 'the accent ring at its edge: $ring',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
    },
  );

  testWidgets(
    'a screen reader hears a link by its words, or by what it is told',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(
        stage(
          Column(
            children: [
              GlassLink(onPressed: () {}, child: const Text('Trail notes')),
              GlassLink(
                onPressed: () {},
                semanticLabel: 'Map of the walk',
                child: const Text('Map'),
              ),
            ],
          ),
        ),
      );
      final notes = t.getSemantics(words('Trail notes')).getSemanticsData();
      expect(notes.flagsCollection.isLink, isTrue);
      expect(notes.flagsCollection.isButton, isFalse);
      expect(notes.label, 'Trail notes');
      expect(find.bySemanticsLabel('Map of the walk'), findsOneWidget);
      heard.dispose();
    },
  );

  testWidgets(
    'in running text it sits on the line and grows with the words once, not twice',
    (t) async {
      for (final scale in [1.0, 2.0]) {
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 400,
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Read '),
                    GlassLinkSpan(
                      text: 'notes',
                      onPressed: () {},
                      style: const TextStyle(fontSize: 17),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
                style: const TextStyle(fontSize: 17),
              ),
            ),
            text: scale,
          ),
        );
        final link = t.getRect(words('notes')),
            line = t.getRect(find.byType(Text).first);
        expect(
          link.height,
          moreOrLessEquals(17 * scale, epsilon: .5),
          reason: 'at $scale',
        );
        expect(
          link.bottom,
          moreOrLessEquals(line.bottom, epsilon: .5),
          reason: 'on the line at $scale',
        );
      }
    },
  );

  testWidgets(
    'it is as wide as its words, so running text keeps its spacing; the ring lies outside them',
    (t) async {
      await t.pumpWidget(
        stage(
          Center(
            child: GlassLink(onPressed: () {}, child: const Text('notes')),
          ),
        ),
      );
      expect(
        t.getSize(find.byType(GlassLink)).width,
        t.getSize(find.text('notes')).width,
      );
    },
  );
}
