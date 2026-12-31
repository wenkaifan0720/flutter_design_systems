import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart'
    show RawCarouselController, RawPlatformScope;

import 'scene.dart';

const _colours = [Color(0xFF3366CC), Color(0xFFCC6633), Color(0xFF33AA66)];

/// A carousel of three pictures, [width] wide, in the middle of a light page of 440 by 480.
Widget _on({
  double width = 340,
  double text = 1,
  TextDirection way = TextDirection.ltr,
  bool still = false,
  ValueChanged<int>? turned,
}) => stage(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: Center(
        child: SizedBox(
          width: width,
          child: GlassCarousel(
            itemCount: 3,
            itemBuilder: (context, i) => ColoredBox(color: _colours[i]),
            titleBuilder: (context, i) => Text('Place $i'),
            onPageChanged: turned,
          ),
        ),
      ),
    ),
  ),
  color: const Color(0xFFF2F2F7),
  text: text,
  way: way,
);

Rect _frame(WidgetTester t) => t.getRect(find.byType(GlassCarousel));

// Picture [i]: the box the name under it stands in, 6 points under the picture.
Rect _picture(WidgetTester t, int i) {
  final name = t.getRect(find.text('Place $i'));
  return Rect.fromLTWH(
    name.left,
    name.top - 6 - 120,
    t
        .getSize(
          find
              .ancestor(
                of: find.text('Place $i'),
                matching: find.byType(SizedBox),
              )
              .first,
        )
        .width,
    120,
  );
}

List<GlassButton> _arrows(WidgetTester t) => t
    .widgetList<GlassButton>(
      find.descendant(
        of: find.byType(GlassCarousel),
        matching: find.byType(GlassButton),
      ),
    )
    .toList();

void main() {
  SceneBinding.instance;

  testWidgets(
    'it is as tall as a picture, 6 and a name as its font lays it out, at every size of text',
    (t) async {
      for (final text in [1.0, 1.35, 2.0]) {
        await t.pumpWidget(_on(text: text));
        final slides = t.getRect(
          find
              .ancestor(
                of: find.byWidget(_arrows(t).first),
                matching: find.byType(Stack),
              )
              .first,
        );
        expect(
          t.getRect(find.text('Place 0')).bottom,
          slides.bottom,
          reason: 'text at $text',
        );
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'the first picture 16 in from the start, 200 by 120, the next 12 after it showing at the end, a name under each',
    (t) async {
      await t.pumpWidget(_on());
      final frame = _frame(t), first = _picture(t, 0), second = _picture(t, 1);
      expect(first.left - frame.left, 16);
      expect(first.width, 200);
      expect(second.left - first.right, 12);
      expect(second.left, lessThan(frame.right), reason: 'the next one shows');
      expect(
        t.getRect(find.text('Place 0')).top -
            t.getRect(find.bySubtype<ClipRRect>().first).bottom,
        6,
      );
      expect(
        t.getSize(find.bySubtype<ClipRRect>().first),
        const Size(200, 120),
      );
    },
  );

  testWidgets('a finger swipes it a page at a time', (t) async {
    final pages = <int>[];
    await t.pumpWidget(_on(turned: pages.add));
    await t.drag(
      find.byType(GlassCarousel),
      const Offset(-150, 0),
      kind: PointerDeviceKind.touch,
    );
    await t.pumpAndSettle();
    expect(pages, [1]);
    expect(_picture(t, 1).left - _frame(t).left, closeTo(16, .5));
  });

  testWidgets(
    'on a desktop under a pointer round glass buttons come at its ends, none back on the first page; the one on turns it',
    (t) async {
      final pages = <int>[];
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: _on(turned: pages.add),
        ),
      );
      expect(_arrows(t).map((b) => b.shown), [false, false]);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: _frame(t).center);
      addTearDown(mouse.removePointer);
      await t.pump();
      expect(_arrows(t).map((b) => b.shown), [false, true], reason: 'back, on');
      await t.pumpAndSettle();
      final on = find.byWidget(_arrows(t)[1]);
      expect(t.getRect(on).right, closeTo(_frame(t).right - 8, .5));
      await t.tap(on, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(pages, [1]);
      expect(_arrows(t).map((b) => b.shown), [true, true]);
      await mouse.moveTo(Offset.zero);
      await t.pump();
      expect(_arrows(t).map((b) => b.shown), [false, false]);
    },
  );

  testWidgets(
    "one stop for the keyboard: the ring goes round the picture now and the arrows turn it",
    (t) async {
      final pages = <int>[];
      await t.pumpWidget(_on(turned: pages.add));
      bool ringed(int i) => t
          .widget<Ring>(
            find
                .ancestor(
                  of: find.bySubtype<ClipRRect>().at(i),
                  matching: find.byType(Ring),
                )
                .first,
          )
          .shown;
      expect(ringed(0), isFalse);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(ringed(0), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(pages, [1]);
      expect(ringed(1), isTrue);
      expect(ringed(0), isFalse);
    },
  );

  testWidgets('a turn lands at once with Reduce Motion', (t) async {
    await t.pumpWidget(_on(still: true));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await t.pump();
    expect(_picture(t, 1).left - _frame(t).left, closeTo(16, .5));
  });

  testWidgets('right to left, it runs from the right', (t) async {
    await t.pumpWidget(_on(way: TextDirection.rtl));
    final frame = _frame(t);
    expect(
      frame.right - t.getRect(find.bySubtype<ClipRRect>().first).right,
      closeTo(16, .5),
    );
    expect(
      t.getRect(find.bySubtype<ClipRRect>().at(1)).right,
      lessThan(t.getRect(find.bySubtype<ClipRRect>().first).left),
    );
  });

  testWidgets(
    'at 200 % the names grow and the pictures keep their size; nothing overflows',
    (t) async {
      await t.pumpWidget(_on(text: 2));
      expect(t.takeException(), isNull);
      expect(
        t.getSize(find.bySubtype<ClipRRect>().first),
        const Size(200, 120),
      );
      expect(t.getSize(find.text('Place 0')).height, closeTo(2 * 15 * 1.3, 1));
      expect(
        t.getRect(find.text('Place 0')).bottom,
        lessThanOrEqualTo(t.getRect(find.byType(GlassPageDots)).top),
      );
    },
  );

  testWidgets(
    'on a narrow screen a picture is less wide, and the next one still shows',
    (t) async {
      await t.pumpWidget(_on(width: 200));
      expect(t.getSize(find.bySubtype<ClipRRect>().first).width, 200 - 32 - 12);
      expect(
        t.getRect(find.bySubtype<ClipRRect>().at(1)).left,
        lessThan(_frame(t).right),
      );
    },
  );

  testWidgets(
    'a screen reader hears a carousel, and each slide by its place and its name',
    (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_on());
      expect(find.bySemanticsLabel('Carousel'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Slide 1 of 3')), findsOneWidget);
      expect(t.getSemantics(find.text('Place 0')).label, contains('Place 0'));
      handle.dispose();
    },
  );
  testWidgets(
    'a turn lays out and paints the page around it once: glass elsewhere on the page keeps its capture',
    (t) async {
      await ready(t);
      final turns = RawCarouselController();
      addTearDown(turns.dispose);
      await t.pumpWidget(
        stage(
          Stack(
            children: [
              Positioned(
                left: 20,
                top: 280,
                width: 360,
                child: GlassCarousel(
                  controller: turns,
                  itemCount: 3,
                  itemBuilder: (context, i) => ColoredBox(color: _colours[i]),
                  titleBuilder: (context, i) => Text('Place $i'),
                ),
              ),
              const Positioned(
                left: 20,
                top: 40,
                width: 300,
                height: 50,
                child: Glass(child: SizedBox.expand()),
              ),
            ],
          ),
          color: const Color(0xFFE0E0E0),
        ),
      );
      await t.pumpAndSettle();
      final before = PageLayer.captures;
      unawaited(turns.nextPage());
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(turns.page, 1);
      expect(
        PageLayer.captures - before,
        lessThanOrEqualTo(1),
        reason: 'once, as the page it shows changes; not on every frame of the turn',
      );
    },
  );
}
