import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lifted.dart';

import 'scene.dart';

// What a context menu lifts, and where it and its menu stand. The numbers are Apple's, read off films of the iOS 27.2 simulator: an iPhone Air
// of 420 by 912, 68 over the page and 34 under it, and an iPad of 834 by 1210. The menu has two rows, a line and a row there, 167 or 147 high.
void main() {
  SceneBinding.instance;
  const phone = Size(420, 912), pad = Size(834, 1210);
  const orange = Color(0xFFFF9500), green = Color(0xFF34C759);
  late List<String> ran;
  setUp(() => ran = []);

  List<GlassMenuItem> three() => [
    for (final name in ['Copy', 'Share'])
      GlassMenuItem(
        label: name,
        icon: const SizedBox.square(dimension: 18),
        onPressed: () => ran.add(name),
      ),
    const GlassMenuItem.divider(),
    GlassMenuItem(
      label: 'Delete',
      icon: const SizedBox.square(dimension: 18),
      isDestructiveAction: true,
      onPressed: () => ran.add('Delete'),
    ),
  ];

  Future<void> page(
    WidgetTester t,
    Widget home, {
    Size size = phone,
    TextDirection way = TextDirection.ltr,
    bool calm = false,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size
      ..padding = size.width > 600
          ? const FakeViewPadding(top: 32, bottom: 20)
          : const FakeViewPadding(top: 68, bottom: 34);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: RawMotionScope(
          mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
          child: Directionality(textDirection: way, child: home),
        ),
      ),
    );
  }

  // A green thing of [size] with its middle at [at], and an orange preview.
  Future<void> card(
    WidgetTester t, {
    Offset at = const Offset(110, 482),
    Size size = const Size(180, 120),
    Widget? preview,
    Size? own,
    List<GlassMenuItem>? items,
    VoidCallback? onPreviewTap,
    Size screen = phone,
    TextDirection way = TextDirection.ltr,
    bool calm = false,
  }) => page(
    t,
    Stack(
      children: [
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: at,
            width: size.width,
            height: size.height,
          ),
          child: GlassContextMenu(
            items: items ?? three(),
            onPreviewTap: onPreviewTap,
            preview:
                preview ??
                (own == null
                    ? null
                    : SizedBox.fromSize(
                        size: own,
                        child: const ColoredBox(
                          key: Key('preview'),
                          color: orange,
                        ),
                      )),
            child: const ColoredBox(key: Key('held'), color: green),
          ),
        ),
      ],
    ),
    size: screen,
    way: way,
    calm: calm,
  );

  Finder held() => find.byKey(const Key('held'));
  Rect box(WidgetTester t) {
    final lifted = t.renderObject<RenderLiftedBox>(find.byType(LiftedBox));
    return lifted.seen.shift(lifted.localToGlobal(Offset.zero));
  }

  // Whether what was held isn't back in the page yet.
  bool flies(WidgetTester t) =>
      find.byType(LiftedBox).evaluate().isNotEmpty &&
      t.widget<LiftedBox>(find.byType(LiftedBox)).held is! SizedBox;

  Rect menu(WidgetTester t) => t.getRect(find.byType(Glass).first);

  // Until it opens, .78 s after the finger comes down.
  Future<void> open(WidgetTester t, [Finder? what]) async {
    final finger = await t.startGesture(t.getCenter(what ?? held()));
    await t.pump();
    await t.pump(const Duration(milliseconds: 770));
    await t.pump(const Duration(milliseconds: 10));
    await finger.up();
  }

  Future<void> hold(WidgetTester t, [Finder? what]) async {
    await open(t, what);
    await t.pumpAndSettle();
  }

  void at(Rect ours, double left, double top, double width, double height) =>
      expect(
        ours,
        rectMoreOrLessEquals(
          Rect.fromLTWH(left, top, width, height),
          epsilon: 1,
        ),
      );

  testWidgets('what is held grows over what comes after it in the page', (
    t,
  ) async {
    await page(
      t,
      Column(
        children: [
          const SizedBox(height: 200),
          SizedBox(
            height: 100,
            child: GlassContextMenu(
              items: three(),
              child: const ColoredBox(
                key: Key('held'),
                color: green,
                child: SizedBox.expand(),
              ),
            ),
          ),
          const Expanded(
            child: ColoredBox(color: orange, child: SizedBox.expand()),
          ),
        ],
      ),
    );
    final place = t.getRect(find.byType(GlassContextMenu));
    // What is seen a point under its place.
    Future<Color> under() async => (await t.runAsync(() async {
      final layer = t.binding.renderViews.first.debugLayer! as OffsetLayer;
      final at = place.bottomCenter + const Offset(0, 1);
      final image = await layer.toImage(at & const Size(1, 1));
      return Color(0xFF000000 | (await image.toByteData())!.getUint32(0) >> 8);
    }))!;
    final finger = await t.startGesture(t.getCenter(held()));
    await t.pump();
    // From half a second on it would open.
    await t.pump(const Duration(milliseconds: 490));
    await t.pump();
    expect(t.getRect(find.byType(GlassContextMenu)), place);
    expect(t.getRect(held()).height, greaterThan(105));
    expect(await under(), green);
    await finger.cancel();
    await t.pumpAndSettle();
    expect(t.getRect(held()), place);
    expect(await under(), orange);
    // A finger that comes back while it still shrinks holds it again.
    final again = await t.startGesture(place.center);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await again.cancel();
    await t.pump(const Duration(milliseconds: 30));
    await open(t);
    await t.pumpAndSettle();
    expect(menu(t).height, greaterThan(100));
  });

  testWidgets('what is held has a shadow round it as it grows', (t) async {
    await card(t);
    final finger = await t.startGesture(t.getCenter(held()));
    Finder shadow() => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is HoldShadow,
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    expect(shadow(), findsNothing);
    await t.pump(const Duration(milliseconds: 550));
    await t.pump();
    expect(
      shadow(),
      paints
        ..clipPath()
        ..path(color: const Color(0x4D000000)),
    );
    await finger.cancel();
    await t.pumpAndSettle();
    expect(shadow(), findsNothing);
  });

  group('a preview of its own', () {
    testWidgets('comes out of what is held as fast as on iOS', (t) async {
      await card(t, own: const Size(300, 380));
      await open(t);
      await t.pump();
      at(box(t), 13, 417, 193.5, 129);
      var now = 0;
      // The box in Apple's film, from 798 ms on.
      for (final (ms, width, height, top) in [
        (67, 246.7, 252.0, 355.3),
        (84, 260.7, 286.0, 338.0),
        (100, 272.7, 313.3, 324.0),
        (119, 282.0, 337.3, 312.7),
        (135, 288.7, 353.3, 304.7),
        (167, 296.7, 372.7, 294.7),
        (237, 301.3, 382.0, 289.3),
      ]) {
        await t.pump(Duration(milliseconds: ms - now));
        now = ms;
        final at = box(t);
        expect(at.width, closeTo(width, 3), reason: '$ms ms');
        expect(at.height, closeTo(height, 3), reason: '$ms ms');
        expect(at.top, closeTo(top, 3), reason: '$ms ms');
      }
      await t.pumpAndSettle();
      at(box(t), 20, 291, 300, 380);
      at(menu(t), 20, 691, 250, 167);
    });

    testWidgets('and its menu comes from behind it', (t) async {
      await card(t, own: const Size(300, 380));
      await open(t);
      await t.pump();
      var now = 0;
      for (final (ms, middle, top, width) in [
        (67, 126.0, 571.0, 139.0),
        (84, 131.0, 606.0, 166.0),
        (100, 135.0, 631.0, 188.0),
      ]) {
        await t.pump(Duration(milliseconds: ms - now));
        now = ms;
        final at = menu(t);
        expect(at.center.dx, closeTo(middle, 4), reason: '$ms ms');
        // Apple's is up to 5 ms behind the preview.
        expect(at.top, closeTo(top, 16), reason: '$ms ms');
        expect(at.width, closeTo(width, 16), reason: '$ms ms');
      }
    });

    // What is held, the preview's size, and where it and the menu are.
    for (final (what, middle, size, own, at0, menu0) in [
      (
        'on the right',
        const Offset(310, 482),
        const Size(180, 120),
        const Size(300, 300),
        const Rect.fromLTWH(100, 332, 300, 300),
        const Offset(150, 652),
      ),
      (
        'smaller than it',
        const Offset(110, 482),
        const Size(180, 120),
        const Size(100, 80),
        const Rect.fromLTWH(60, 442, 100, 80),
        const Offset(60, 542),
      ),
      (
        'of a list row',
        const Offset(210, 391),
        const Size(380, 52),
        const Size(300, 300),
        const Rect.fromLTWH(60, 241, 300, 300),
        const Offset(85, 561),
      ),
      (
        'as high as may be',
        const Offset(110, 482),
        const Size(180, 120),
        const Size(200, 600),
        const Rect.fromLTWH(20, 88, 200, 600),
        const Offset(20, 708),
      ),
      (
        'near the foot',
        const Offset(110, 762),
        const Size(180, 120),
        const Size(300, 300),
        const Rect.fromLTWH(20, 371, 300, 300),
        const Offset(20, 691),
      ),
      (
        'near the top',
        const Offset(110, 142),
        const Size(180, 120),
        const Size(300, 300),
        const Rect.fromLTWH(20, 88, 300, 300),
        const Offset(20, 408),
      ),
    ]) {
      testWidgets('$what stands over its menu', (t) async {
        await card(t, at: middle, size: size, own: own);
        await hold(t);
        at(box(t), at0.left, at0.top, at0.width, at0.height);
        expect(menu(t).left, closeTo(menu0.dx, 1));
        expect(menu(t).top, closeTo(menu0.dy, 1));
        expect(menu(t).bottom, lessThanOrEqualTo(912 - 34));
      });
    }

    testWidgets('keeps a picture in its proportion', (t) async {
      await card(
        t,
        preview: const AspectRatio(
          aspectRatio: 2 / 3,
          child: ColoredBox(color: orange),
        ),
      );
      await hold(t);
      at(box(t), 20, 101, 380, 570);
    });

    testWidgets('right to left is all the other way round', (t) async {
      await card(
        t,
        at: const Offset(310, 482),
        own: const Size(300, 380),
        way: TextDirection.rtl,
      );
      await hold(t);
      at(box(t), 100, 291, 300, 380);
      at(menu(t), 150, 691, 250, 167);
    });

    // On an iPad: the middle of what is held, the preview, and where the glass is.
    for (final (what, middle, own, at0, glass0) in [
      (
        'after it',
        const Offset(213.5, 586),
        const Size(300, 300),
        const Rect.fromLTWH(63.5, 436, 300, 300),
        const Offset(383.5, 436),
      ),
      (
        'before it, where there is no room after it',
        const Offset(620.5, 586),
        const Size(300, 300),
        const Rect.fromLTWH(470.5, 436, 300, 300),
        const Offset(226.5, 436),
      ),
      (
        'after a small one',
        const Offset(213.5, 1006),
        const Size(300, 200),
        const Rect.fromLTWH(63.5, 906, 300, 200),
        const Offset(383.5, 906),
      ),
    ]) {
      testWidgets('on an iPad has the menu $what', (t) async {
        await card(
          t,
          at: middle,
          size: const Size(387, 120),
          own: own,
          screen: pad,
        );
        await hold(t);
        at(box(t), at0.left, at0.top, at0.width, at0.height);
        expect(menu(t).left, closeTo(glass0.dx, 1));
        expect(menu(t).top, closeTo(glass0.dy, 1));
      });
    }

    for (final way in TextDirection.values) {
      testWidgets('on an iPad moves aside for the menu, ${way.name}', (
        t,
      ) async {
        // Held a row as wide as the page: in its middle a preview of 343 leaves no side 244 wide.
        await card(
          t,
          at: const Offset(417, 511),
          size: const Size(794, 52),
          own: const Size(343, 480),
          screen: const Size(834, 1210),
          way: way,
        );
        await hold(t);
        at(box(t), 227, 271, 343, 480);
        expect(menu(t).topLeft.dx, closeTo(590, 1));
        expect(menu(t).top, closeTo(271, 1));
        // A smaller one stays in its middle, the menu on its right.
        await t.tapAt(const Offset(8, 1190));
        await t.pumpAndSettle();
        await card(
          t,
          at: const Offset(417, 511),
          size: const Size(794, 52),
          own: const Size(200, 300),
          screen: const Size(834, 1210),
          way: way,
        );
        await hold(t);
        at(box(t), 317, 361, 200, 300);
        expect(menu(t).left, closeTo(537, 1));
      });
    }

    testWidgets('on an iPad is 343 by 480 at most', (t) async {
      await card(
        t,
        at: const Offset(213.5, 586),
        size: const Size(387, 120),
        own: const Size(500, 700),
        screen: pad,
      );
      await hold(t);
      expect(box(t).size, const Size(343, 480));
    });

    // 24 rows under a preview of 300 by 380: Apple's menu goes off the screen's foot, 520 high from 488 on.
    List<GlassMenuItem> long() => [
      for (var i = 0; i < 24; i++)
        GlassMenuItem(label: 'Row $i', onPressed: () => ran.add('$i')),
    ];

    testWidgets('has its menu come and go with it', (t) async {
      double strength() => t
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(Glass),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      await card(t, own: const Size(300, 380));
      await open(t);
      // Off Apple's film: how far the box has come, and how strong the menu is.
      for (final (width, seen) in [(239.3, .27), (255.3, .55), (268.0, .72)]) {
        while (box(t).width < width) {
          await t.pump(const Duration(milliseconds: 1));
        }
        expect(strength(), closeTo(seen, .06), reason: '$width');
      }
      await t.pumpAndSettle();
      expect(strength(), 1);
      await t.tapAt(const Offset(414, 500));
      for (final (width, seen) in [
        (284.0, .88),
        (264.0, .67),
        (245.0, .37),
        (226.0, .05),
      ]) {
        while (box(t).width > width) {
          await t.pump(const Duration(milliseconds: 1));
        }
        expect(strength(), closeTo(seen, .06), reason: '$width');
      }
      await t.pumpAndSettle();
    });

    testWidgets('gets smaller as a long menu is moved up', (t) async {
      await card(t, own: const Size(300, 380), items: long());
      await hold(t);
      at(box(t), 20, 88, 300, 380);
      at(menu(t), 20, 488, 250, 520);
      var finger = await t.startGesture(const Offset(110, 800));
      for (var i = 0; i < 20; i++) {
        await finger.moveBy(const Offset(0, -5));
        await t.pump(const Duration(milliseconds: 16));
      }
      final half = box(t);
      expect(half.height, inExclusiveRange(275, 310));
      expect(half.width / half.height, closeTo(300 / 380, .001));
      expect(menu(t).top, closeTo(half.bottom + 20, .5));
      // Let go, it goes on.
      await finger.up();
      await t.pumpAndSettle();
      at(box(t), 20, 88, 181.6, 230);
      at(menu(t), 20, 338, 250, 520);
      expect(t.getTopLeft(find.text('Row 0')).dy, greaterThan(338));
      // Apple's: a finger that goes on past the end leaves the rows where they are, 140 points move the preview another 17.
      await t.tapAt(const Offset(414, 500));
      await t.pumpAndSettle();
      await hold(t);
      finger = await t.startGesture(const Offset(110, 800));
      for (var i = 0; i < 31; i++) {
        await finger.moveBy(const Offset(0, -10));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(box(t).height, closeTo(212.7, 1.5));
      expect(menu(t).top, closeTo(320.7, 1.5));
      await finger.up();
      await t.pumpAndSettle();
      at(box(t), 20, 88, 181.6, 230);
      expect(t.getRect(find.text('Row 0')).top, greaterThan(338));
      // The next one scrolls the rows.
      await t.drag(find.text('Row 9'), const Offset(0, -600));
      await t.pumpAndSettle();
      at(box(t), 20, 88, 181.6, 230);
      expect(t.getRect(find.text('Row 23')).bottom, lessThan(858));
      // And back: first the rows, then the preview.
      await t.drag(find.text('Row 20'), const Offset(0, 200));
      await t.pumpAndSettle();
      at(box(t), 20, 88, 181.6, 230);
      for (var i = 0; i < 3; i++) {
        await t.dragFrom(const Offset(110, 500), const Offset(0, 340));
        await t.pumpAndSettle();
      }
      at(box(t), 20, 88, 300, 380);
      expect(ran, isEmpty);
      await t.tapAt(const Offset(414, 500));
      await t.pumpAndSettle();
      at(t.getRect(held()), 20, 422, 180, 120);
    });

    testWidgets('leaves a long menu all the room for the keys', (t) async {
      await card(t, own: const Size(300, 380), items: long());
      await hold(t);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      at(box(t), 20, 88, 181.6, 230);
      at(menu(t), 20, 338, 250, 520);
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.pumpAndSettle();
      expect(t.getRect(find.text('Row 23')).bottom, lessThan(858));
    });

    testWidgets('gives way to a wheel too', (t) async {
      await card(t, own: const Size(300, 380), items: long());
      await hold(t);
      final mouse = TestPointer(9, PointerDeviceKind.mouse)
        ..hover(const Offset(110, 700));
      await t.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
      await t.pump();
      expect(box(t).height, closeTo(280, 1));
      await t.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
      await t.pumpAndSettle();
      expect(box(t).height, closeTo(230, 1));
    });

    testWidgets('calls onPreviewTap for a tap on it, and goes', (t) async {
      await card(
        t,
        own: const Size(300, 300),
        onPreviewTap: () => ran.add('open'),
      );
      await hold(t);
      await t.tapAt(box(t).center);
      await t.pumpAndSettle();
      expect(ran, ['open']);
      expect(find.text('Copy'), findsNothing);
    });

    testWidgets('under Reduce Motion comes and goes in its place', (t) async {
      await card(t, own: const Size(300, 380), calm: true);
      await open(t);
      await t.pump();
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 16));
        at(box(t), 20, 291, 300, 380);
        at(t.getRect(held()), 20, 422, 180, 120);
      }
      await t.pumpAndSettle();
      await t.tapAt(const Offset(8, 800));
      await t.pump();
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 16));
        at(box(t), 20, 291, 300, 380);
      }
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
    });
  });

  group('a preview whose picture is late', () {
    RenderLiftedBox lifted(WidgetTester t) =>
        t.renderObject<RenderLiftedBox>(find.byType(LiftedBox));
    Widget sized(Widget picture) =>
        SizedBox.fromSize(size: const Size(300, 380), child: picture);

    testWidgets('is asked for as the hold begins, and flies with it', (
      t,
    ) async {
      final photo = _Late();
      await card(t, preview: sized(Image(image: photo)));
      final finger = await t.startGesture(t.getCenter(held()));
      await t.pump(const Duration(milliseconds: 100));
      await t.pump();
      expect(photo.asked, isFalse);
      await t.pump(const Duration(milliseconds: 200));
      await t.pump();
      expect(photo.asked, isTrue);
      expect(find.byType(LiftedBox), findsNothing);
      photo.arrives();
      await t.pump(const Duration(milliseconds: 490));
      await finger.up();
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final (_, shown) = lifted(t).strengths;
      expect(shown, inExclusiveRange(.3, 1));
      await t.pumpAndSettle();
      expect(lifted(t).strengths, (0, 1));
    });

    testWidgets('a finger that goes before it opens leaves nothing', (t) async {
      final photo = _Late();
      await card(t, preview: sized(Image(image: photo)));
      final finger = await t.startGesture(t.getCenter(held()));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.pump();
      expect(find.byType(Image), findsOneWidget);
      await finger.up();
      await t.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('has what was held fly on for it, over all of the box', (
      t,
    ) async {
      final photo = _Late();
      await card(t, preview: sized(Image(image: photo)));
      await open(t);
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 20));
        expect(lifted(t).strengths, (1, 0));
        final seen = t.getRect(held()), at = box(t);
        expect(seen.width, greaterThan(at.width - .1));
        expect(seen.height, greaterThan(at.height - .1));
        expect(seen.center.dx, closeTo(at.center.dx, .1));
      }
      await t.pumpAndSettle();
      at(box(t), 20, 292, 300, 380);
      photo.arrives();
      for (var i = 0; i < 3; i++) {
        await t.pump();
      }
      await t.pump(const Duration(milliseconds: 100));
      final (still, shown) = lifted(t).strengths;
      expect(still, closeTo(.5, .05));
      expect(shown, 1);
      await t.pumpAndSettle();
      expect(lifted(t).strengths, (0, 1));
      at(box(t), 20, 292, 300, 380);
    });

    testWidgets('and has no size without it, is lifted as what was held is', (
      t,
    ) async {
      final photo = _Late();
      await card(t, preview: Image(image: photo));
      await hold(t);
      expect(box(t).size, within(distance: .1, from: const Size(206, 137.3)));
      expect(menu(t).top, closeTo(box(t).bottom + 20, .1));
      photo.arrives();
      for (var i = 0; i < 3; i++) {
        await t.pump();
      }
      expect(box(t).width, closeTo(206, .1));
      await t.pump(const Duration(milliseconds: 100));
      expect(box(t).width, closeTo(253, 2));
      await t.pumpAndSettle();
      at(box(t), 20, 292, 300, 380);
      expect(menu(t).top, closeTo(692, 1));
    });

    testWidgets('goes back as what was held when it never comes', (t) async {
      await card(t, preview: sized(Image(image: _Late())));
      final place = t.getRect(held());
      await hold(t);
      await t.tapAt(const Offset(400, 100));
      await t.pump();
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 20));
        expect(lifted(t).strengths, (1, 0));
      }
      await t.pumpAndSettle();
      expect(flies(t), isFalse);
      expect(t.getRect(held()), place);
    });

    testWidgets('comes when it is only a small part of it', (t) async {
      await card(
        t,
        preview: sized(
          Column(
            children: [
              SizedBox.square(dimension: 40, child: Image(image: _Late())),
              const Text('Mira'),
            ],
          ),
        ),
      );
      await hold(t);
      expect(lifted(t).strengths, (0, 1));
    });

    testWidgets('under Reduce Motion comes once it is there', (t) async {
      final photo = _Late();
      await card(t, preview: sized(Image(image: photo)), calm: true);
      await hold(t);
      expect(lifted(t).strengths, (0, 0));
      photo.arrives();
      await t.pumpAndSettle();
      expect(lifted(t).strengths, (0, 1));
    });
  });

  // Where the menu of a card of 180 by 120, or of a row, is: under it in the upper half, over it in the lower one.
  for (final (middle, size, top) in [
    (202.0, const Size(180, 120), 291.0),
    (342.0, const Size(180, 120), 431.0),
    (482.0, const Size(180, 120), 226.0),
    (620.0, const Size(180, 120), 364.5),
    (391.0, const Size(380, 52), 437.0),
    (443.0, const Size(380, 52), 489.0),
    (495.0, const Size(380, 52), 282.0),
  ]) {
    testWidgets(
      'lifted at $middle, ${size.height} high, has its menu at $top',
      (t) async {
        await card(t, at: Offset(size.width / 2 + 20, middle), size: size);
        await hold(t);
        expect(menu(t).top, closeTo(top, 1.5));
        expect(menu(t).left, closeTo(size.width > 200 ? 85 : 20, 1));
      },
    );
  }

  group('held', () {
    testWidgets('opens when the finger goes after half a second', (t) async {
      await card(t);
      final finger = await t.startGesture(t.getCenter(held()));
      await t.pump(const Duration(milliseconds: 600));
      await finger.up();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Copy'), findsNothing);
      await t.pump(const Duration(milliseconds: 100));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      expect(ran, isEmpty);
    });

    testWidgets('does not when it goes before', (t) async {
      await card(t);
      final finger = await t.startGesture(t.getCenter(held()));
      await t.pump(const Duration(milliseconds: 350));
      await finger.up();
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      at(t.getRect(held()), 20, 422, 180, 120);
    });

    testWidgets('gives way to a scroll that starts under it', (t) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      await page(
        t,
        ListView(
          controller: list,
          children: [
            for (var i = 0; i < 40; i++)
              GlassContextMenu(
                items: three(),
                child: SizedBox(height: 52, child: Text('Row $i')),
              ),
          ],
        ),
      );
      final finger = await t.startGesture(t.getCenter(find.text('Row 9')));
      await t.pump(const Duration(milliseconds: 400));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(const Offset(0, -12));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(list.offset, greaterThan(80));
      await t.pump(const Duration(seconds: 1));
      await finger.up();
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
    });

    testWidgets('gone from the page before it opens, opens nothing', (t) async {
      await card(t);
      final finger = await t.startGesture(t.getCenter(held()));
      await t.pump(const Duration(milliseconds: 600));
      await page(t, const SizedBox.expand());
      await t.pump(const Duration(seconds: 1));
      await finger.up();
      expect(find.text('Copy'), findsNothing);
      expect(t.takeException(), isNull);
    });
  });

  group('what is held', () {
    testWidgets('and the preview are built once, and what they hold stays', (
      t,
    ) async {
      final made = <String>[];
      final words = TextEditingController();
      addTearDown(words.dispose);
      await page(
        t,
        Center(
          child: GlassContextMenu(
            items: three(),
            preview: SizedBox.square(
              dimension: 300,
              child: _Life('preview', made),
            ),
            child: SizedBox(
              key: const Key('held'),
              width: 200,
              height: 90,
              child: Column(
                children: [
                  _Life('held', made),
                  Hero(
                    tag: 'one',
                    child: GlassTextField(controller: words),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.tap(find.byType(EditableText));
      await t.pump();
      await t.enterText(find.byType(EditableText), 'half a');
      await t.pumpAndSettle();
      final node = FocusManager.instance.primaryFocus;
      expect(made, ['held']);
      await hold(t, find.byType(_Life));
      expect(made, ['held', 'preview']);
      expect(find.byType(EditableText), findsOneWidget);
      await t.tapAt(const Offset(8, 800));
      await t.pumpAndSettle();
      expect(made, ['held', 'preview', 'preview gone']);
      expect(words.text, 'half a');
      expect(FocusManager.instance.primaryFocus, node);
      expect(t.takeException(), isNull);
    });

    for (final (how, go) in [
      ('a tap beside it', (WidgetTester t) => t.tapAt(const Offset(8, 800))),
      ('a row', (WidgetTester t) => t.tap(find.text('Copy'))),
      ('Escape', (WidgetTester t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('the back button', (WidgetTester t) => t.binding.handlePopRoute()),
    ]) {
      testWidgets('takes the preview back into its place after $how', (
        t,
      ) async {
        await card(t, own: const Size(300, 380));
        await hold(t);
        await go(t);
        await t.pump();
        var last = box(t).height, frames = 0;
        while (flies(t)) {
          final now = box(t);
          expect((now.height - last).abs(), lessThan(75), reason: how);
          last = now.height;
          await t.pump(const Duration(milliseconds: 16));
          expect(frames++, lessThan(60));
        }
        expect(frames, greaterThan(8));
        expect(last, closeTo(120, .5));
        at(t.getRect(held()), 20, 422, 180, 120);
      });
    }

    testWidgets('turned round half way, goes on from where it is', (t) async {
      await card(t, own: const Size(300, 380));
      await open(t);
      await t.pump();
      await t.pump(const Duration(milliseconds: 80));
      final before = box(t);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pump();
      expect(box(t), rectMoreOrLessEquals(before, epsilon: .5));
      await t.pumpAndSettle();
      at(t.getRect(held()), 20, 422, 180, 120);
    });

    for (final own in [null, const Size(300, 300)]) {
      testWidgets(
        'lands without a change to be seen, ${own == null ? 'lifted itself' : 'out of a preview'}',
        (t) async {
          await ready(t, size: phone);
          // Square corners: rounded ones that go in one frame would be seen.
          await card(t, own: own);
          final page = await see(t);
          await hold(t);
          await t.tapAt(const Offset(8, 800));
          await t.pump();
          Seen? last;
          while (flies(t)) {
            last = await see(t);
          }
          final after = await see(t);
          expect(last!.changed(page, by: 6), Rect.zero);
          expect(after.changed(page, by: 1), Rect.zero);
        },
      );
    }

    // Moved with the menu open, or by a scroll that runs, which closes it.
    for (final runs in [false, true]) {
      testWidgets(
        'goes back to where its place is by then, ${runs ? 'also as the page scrolls' : 'after a jump'}',
        (t) async {
          final list = ScrollController(), made = <String>[];
          addTearDown(list.dispose);
          await page(
            t,
            ListView(
              controller: list,
              padding: EdgeInsets.zero,
              children: [
                for (var i = 0; i < 30; i++)
                  GlassContextMenu(
                    items: three(),
                    preview: const SizedBox.square(
                      dimension: 300,
                      child: ColoredBox(color: orange),
                    ),
                    child: SizedBox(
                      height: 60,
                      child: ColoredBox(
                        color: green,
                        child: i == 6 ? _Life('held', made) : null,
                      ),
                    ),
                  ),
              ],
            ),
          );
          await hold(t, find.byType(_Life));
          if (runs) {
            list.animateTo(
              120,
              duration: const Duration(milliseconds: 200),
              curve: Curves.linear,
            );
          } else {
            list.jumpTo(120);
            await t.pump();
            await t.tapAt(const Offset(8, 800));
          }
          await t.pump();
          var frames = 0;
          late Rect last;
          while (flies(t)) {
            last = box(t);
            await t.pump(const Duration(milliseconds: 16));
            expect(frames++, lessThan(60));
          }
          expect(frames, greaterThan(8));
          expect(
            last,
            rectMoreOrLessEquals(
              const Rect.fromLTWH(0, 240, 420, 60),
              epsilon: .5,
            ),
          );
          await t.pumpAndSettle();
          expect(find.text('Copy'), findsNothing);
          expect(made, ['held']);
        },
      );
    }

    // Its rows with a `Held` among them, on the first of two tabs.
    Future<(ScrollController, ValueNotifier<int>)> tabs(
      WidgetTester t, {
      bool calm = false,
    }) async {
      final list = ScrollController(), tab = ValueNotifier(0);
      addTearDown(list.dispose);
      addTearDown(tab.dispose);
      await page(
        t,
        ValueListenableBuilder(
          valueListenable: tab,
          builder: (context, on, _) => IndexedStack(
            index: on,
            children: [
              TickerMode(
                enabled: on == 0,
                child: ListView(
                  controller: list,
                  padding: EdgeInsets.zero,
                  children: [
                    for (var i = 0; i < 30; i++)
                      i == 6
                          ? GlassContextMenu(
                              items: three(),
                              child: const SizedBox(
                                key: Key('held'),
                                height: 60,
                                child: ColoredBox(color: green),
                              ),
                            )
                          : const SizedBox(height: 60),
                  ],
                ),
              ),
              const SizedBox.expand(key: Key('other tab')),
            ],
          ),
        ),
        calm: calm,
      );
      return (list, tab);
    }

    for (final calm in [false, true]) {
      testWidgets(
        'closed by a scroll, its menu goes with the last of its way${calm ? ', under Reduce Motion too' : ''}',
        (t) async {
          final (list, _) = await tabs(t, calm: calm);
          await hold(t);
          list.animateTo(
            120,
            duration: const Duration(milliseconds: 100),
            curve: Curves.linear,
          );
          await t.pump();
          var frames = 0;
          while (flies(t)) {
            expect(find.text('Copy'), findsOneWidget);
            await t.pump(const Duration(milliseconds: 16));
            // At no time is it nowhere.
            expect(held(), findsOneWidget);
            expect(frames++, lessThan(60));
          }
          expect(frames, greaterThan(8));
          await t.pump(const Duration(milliseconds: 16));
          expect(find.text('Copy'), findsNothing);
          // The next hold opens it at once.
          await open(t);
          await t.pump();
          expect(find.text('Copy'), findsOneWidget);
          expect(flies(t), isTrue);
          await t.pumpAndSettle();
        },
      );
    }

    for (final closed in [false, true]) {
      testWidgets(
        'is in its place at once when a tab hides it ${closed ? 'on its way back' : 'lifted'}',
        (t) async {
          final (list, tab) = await tabs(t);
          await hold(t);
          if (closed) {
            list.animateTo(
              30,
              duration: const Duration(milliseconds: 32),
              curve: Curves.linear,
            );
            await t.pump();
            await t.pump(const Duration(milliseconds: 48));
            expect(flies(t), isTrue);
          }
          tab.value = 1;
          await t.pump();
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 16));
          expect(find.text('Copy', skipOffstage: false), findsNothing);
          expect(find.byType(LiftedBox, skipOffstage: false), findsNothing);
          tab.value = 0;
          await t.pump();
          at(t.getRect(held()), 0, closed ? 330 : 360, 420, 60);
          expect(t.takeException(), isNull);
          await t.pumpAndSettle();
        },
      );
    }

    testWidgets('goes back into a page that has been turned', (t) async {
      await page(
        t,
        Center(
          child: GlassContextMenu(
            items: three(),
            preview: const SizedBox.square(
              dimension: 300,
              child: ColoredBox(color: orange),
            ),
            child: const SizedBox(
              key: Key('held'),
              width: double.infinity,
              height: 60,
              child: ColoredBox(color: green),
            ),
          ),
        ),
        size: const Size(1210, 834),
      );
      await hold(t);
      t.view.physicalSize = pad;
      await t.pump();
      await t.pump();
      late Rect last;
      while (flies(t)) {
        last = box(t);
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(last, rectMoreOrLessEquals(t.getRect(held()), epsilon: 1));
      expect(t.getRect(held()).width, 834);
      expect(t.takeException(), isNull);
    });

    testWidgets('gone by then, as after Delete, fades where it is', (t) async {
      await ready(t, size: phone);
      var there = true;
      late StateSetter set;
      await page(
        t,
        ColoredBox(
          color: const Color(0xFF6CB0DB),
          child: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return Align(
                alignment: Alignment.topCenter,
                child: Column(
                  children: [
                    const SizedBox(height: 420),
                    if (there)
                      GlassContextMenu(
                        items: [
                          GlassMenuItem(
                            label: 'Delete',
                            onPressed: () => set(() => there = false),
                          ),
                        ],
                        preview: const SizedBox.square(
                          dimension: 300,
                          child: ColoredBox(color: orange),
                        ),
                        child: const SizedBox(
                          key: Key('held'),
                          width: 300,
                          height: 60,
                          child: ColoredBox(color: green),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await hold(t);
      final middle = box(t).center, open = await see(t);
      await t.tap(find.text('Delete'));
      final first = await see(t);
      expect(held(), findsNothing);
      expect(first.colour(middle)[0], closeTo(open.colour(middle)[0], 6));
      var last = first.colour(middle)[0];
      for (var i = 0; i < 16; i++) {
        final now = (await see(t)).colour(middle)[0];
        expect(now, lessThanOrEqualTo(last + 1));
        last = now;
      }
      expect(last, closeTo(0x6C, 2));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      // Nothing of it is left over the page.
      expect(
        find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Afterimage'),
        findsNothing,
      );
    });
  });

  testWidgets('a mouse lifts nothing on a desktop', (t) async {
    await card(t, own: const Size(300, 300));
    final mouse = await t.startGesture(
      const Offset(110, 482),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await mouse.up();
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.byType(LiftedBox), findsNothing);
    expect(held(), findsOneWidget);
  }, variant: TargetPlatformVariant.desktop());
}

// Writes down when it is made and when it goes.
class _Life extends StatefulWidget {
  const _Life(this.name, this.log);

  final String name;
  final List<String> log;

  @override
  State<_Life> createState() => _LifeState();
}

class _LifeState extends State<_Life> {
  @override
  void initState() {
    super.initState();
    widget.log.add(widget.name);
  }

  @override
  void dispose() {
    widget.log.add('${widget.name} gone');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 40, width: 200);
}

// A picture of 300 by 380 that comes when it is told to.
class _Late extends ImageProvider<_Late> {
  final _picture = Completer<ImageInfo>();
  bool asked = false;

  void arrives() {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(const Color(0xFFFF9500), BlendMode.src);
    _picture.complete(
      ImageInfo(image: recorder.endRecording().toImageSync(300, 380)),
    );
  }

  @override
  Future<_Late> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_Late key, ImageDecoderCallback decode) {
    asked = true;
    return OneFrameImageStreamCompleter(_picture.future);
  }
}
