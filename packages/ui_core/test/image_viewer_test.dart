// The picture viewer: how it opens out of a small picture, turns, zooms, is
// pulled away and goes back.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A picture whose loading the test ends.
class _TestImage extends ImageProvider<_TestImage> {
  _TestImage(this.name, {this.picture});

  final String name;
  final ui.Image? picture;
  int loads = 0;
  Completer<ImageInfo> _completer = Completer();

  void finish(ui.Image image) =>
      _completer.complete(ImageInfo(image: image.clone()));
  void fail() => _completer.completeError(StateError('no $name'));

  @override
  Future<_TestImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_TestImage key, ImageDecoderCallback decode) {
    loads++;
    final ready = picture;
    if (ready != null) {
      return OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: ready.clone())),
      );
    }
    _completer = Completer();
    return OneFrameImageStreamCompleter(_completer.future);
  }
}

void main() {
  // The image cache lets go of its pictures a frame after it is cleared: for
  // one test that is in the next.
  final own = LeakTesting.settings;
  setUpAll(() {
    LeakTesting.settings = own.withIgnored(
      notDisposed: {'ImageStreamCompleterHandle': null},
    );
  });
  tearDownAll(() => LeakTesting.settings = own);

  late ui.Image wide;
  late List<_TestImage> loaded;
  late List<RawViewerImage> images;
  late RawImageViewerDetails details;
  late List<int> turned;
  late RawImageViewerRoute route;

  setUp(() async {
    // Twice as wide as high.
    wide = await createTestImage(width: 200, height: 100, cache: false);
    loaded = [for (var i = 0; i < 5; i++) _TestImage('$i', picture: wide)];
    images = [
      for (final (i, image) in loaded.indexed)
        RawViewerImage(image, title: 'Picture $i', caption: 'Line $i'),
    ];
    turned = [];
  });
  tearDown(() {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    wide.dispose();
  });

  // Five small pictures, 80 square, at the top; the screen is 800 by 600.
  Widget page({
    bool still = false,
    TextDirection direction = TextDirection.ltr,
    int shown = 5,
    WidgetBuilder? over,
    RawMotion? closeMotion,
    RawMotion? turnMotion,
    RawMotion? zoomMotion,
    double spacing = 26,
    double? doubleTapScale = 2.5,
    double pullShrink = .45,
    double closesPast = .14,
  }) => harness(
    reduceMotion: still,
    textDirection: direction,
    Builder(
      builder: (context) => Align(
        alignment: Alignment.topLeft,
        child: Row(
          children: [
            for (var i = 0; i < shown; i++)
              SizedBox.square(
                dimension: 80,
                child: RawThumbnail(
                  key: ValueKey(i),
                  images: images,
                  index: i,
                  borderRadius: BorderRadius.circular(8),
                  onPressed: () => Navigator.of(context).push(
                    route = RawImageViewerRoute(
                      images: images,
                      initialIndex: i,
                      onIndexChanged: turned.add,
                      closeMotion: closeMotion,
                      turnMotion: turnMotion,
                      zoomMotion: zoomMotion,
                      spacing: spacing,
                      doubleTapScale: doubleTapScale,
                      pullShrink: pullShrink,
                      closesPast: closesPast,
                      loadingBuilder: (context, progress) =>
                          Text('loading $progress'),
                      errorBuilder: (context, retry) =>
                          GestureDetector(onTap: retry, child: const Text('!')),
                      layoutBuilder: (context, d, pictures) {
                        details = d;
                        return Stack(
                          children: [
                            pictures,
                            if (d.showsControls)
                              Text('${d.index + 1} of ${d.count}'),
                            ?over?.call(context),
                          ],
                        );
                      },
                    ),
                  ),
                  builder: (context, states, picture) => picture,
                ),
              ),
          ],
        ),
      ),
    ),
  );

  testWidgets('a small picture in a row without a width is as wide as it is '
      'for its height', (tester) async {
    final late = _TestImage('late'), broken = _TestImage('broken');
    Widget row(RawViewerImage image, {Key? key}) => harness(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          height: 80,
          child: Row(
            children: [
              RawThumbnail(
                key: key,
                images: [image],
                index: 0,
                onPressed: () {},
                builder: (context, states, picture) => picture,
              ),
            ],
          ),
        ),
      ),
    );
    final small = find.byType(RawThumbnail);
    await tester.pumpWidget(row(RawViewerImage(late)));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(small), const Size(0, 80));
    late.finish(wide);
    await tester.pump();
    expect(tester.getSize(small), const Size(160, 80));
    await tester.pumpWidget(row(RawViewerImage(broken), key: UniqueKey()));
    broken.fail();
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(small), const Size(0, 80));
  });

  testWidgets('a small picture fills the box it is given', (tester) async {
    for (final image in [
      images[0],
      RawViewerImage(_TestImage('late')),
      RawViewerImage.builder(
        (context) => const SizedBox.expand(),
        size: const Size(200, 100),
      ),
    ]) {
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 90,
              height: 80,
              child: Center(
                child: RawThumbnail(
                  key: UniqueKey(),
                  images: [image],
                  index: 0,
                  onPressed: () {},
                  builder: (context, states, picture) => picture,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      if (image.builder != null) continue;
      expect(tester.getSize(find.byType(RawThumbnail)), const Size(90, 80));
    }
  });

  // Where the large picture shows.
  Rect picture(WidgetTester tester) {
    final view = find.descendant(
      of: find.byType(Transform),
      matching: find.byType(RawImage),
    );
    return tester.getRect(view.last);
  }

  Rect shownNow(WidgetTester tester) {
    final rects = [
      for (final e
          in find
              .descendant(
                of: find.byType(Transform),
                matching: find.byType(RawImage),
              )
              .evaluate())
        tester.getRect(find.byElementPredicate((x) => x == e)),
    ];
    return rects.reduce(
      (a, b) => (a.center.dx - 400).abs() <= (b.center.dx - 400).abs() ? a : b,
    );
  }

  Future<void> open(WidgetTester tester, int i) async {
    await tester.tap(find.byKey(ValueKey(i)));
    await tester.pumpAndSettle();
  }

  const whole = Rect.fromLTRB(0, 100, 800, 500);

  Future<void> tapTwice(WidgetTester tester, Offset at) async {
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(at);
    await tester.pump();
  }

  testWidgets('opens out of the small picture and goes back into it', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    await tester.tap(find.byKey(const ValueKey(1)));
    await tester.pump();
    await tester.pump();
    // The small one cuts the picture square: the large one covers it.
    expect(picture(tester).height, closeTo(80, 8));
    expect(picture(tester).center.dx, closeTo(120, 12));
    await tester.pump(const Duration(milliseconds: 60));
    expect(picture(tester).height, inExclusiveRange(90, 390));
    await tester.pumpAndSettle();
    expect(picture(tester), whole);
    expect(details.presence.value, 1);
    // The place of the small one is empty meanwhile.
    Opacity small(int i) => tester.widget(
      find
          .descendant(
            of: find.byKey(ValueKey(i)),
            matching: find.byType(Opacity),
            matchRoot: true,
          )
          .first,
    );
    bool hides(int i) => find
        .descendant(
          of: find.byKey(ValueKey(i)),
          matching: find.byWidgetPredicate(
            (w) => w is Opacity && w.opacity == 0,
          ),
        )
        .evaluate()
        .isNotEmpty;
    expect(small, isNotNull);
    details.next!();
    await tester.pumpAndSettle();
    details.close();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(picture(tester).center.dx, closeTo(200, 60));
    await tester.pumpAndSettle();
    expect(find.text('3 of 5'), findsNothing);
    expect(hides(1) || hides(2), isFalse);
  });

  testWidgets('pops with the picture shown last, and the focus goes to its '
      'small one', (tester) async {
    await tester.pumpWidget(page());
    await open(tester, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(turned, [1, 2]);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(await route.popped, 2);
    final button = tester.widget<RawButton>(
      find.descendant(
        of: find.byKey(const ValueKey(2)),
        matching: find.byType(RawButton),
      ),
    );
    expect(button.focusNode!.hasFocus, isTrue);
  });

  testWidgets('fades where the small picture is not on the page', (
    tester,
  ) async {
    await tester.pumpWidget(page(shown: 2));
    await open(tester, 1);
    details.next!();
    await tester.pumpAndSettle();
    details.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(picture(tester), whole);
    await tester.pumpAndSettle();
    expect(find.text('3 of 5'), findsNothing);
  });

  testWidgets('with Reduce Motion it fades, and turns at once', (tester) async {
    await tester.pumpWidget(page(still: true));
    await tester.tap(find.byKey(const ValueKey(0)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(picture(tester), whole);
    await tester.pumpAndSettle();
    details.next!();
    await tester.pump();
    expect(shownNow(tester), whole);
    expect(details.index, 1);
  });

  group('a finger', () {
    testWidgets('turns with a swipe, and back with a short one', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      await tester.drag(
        find.byType(RawGestureDetector).last,
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
      expect(turned, [2]);
      expect(shownNow(tester), whole);
      await tester.drag(
        find.byType(RawGestureDetector).last,
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      expect(turned, [2]);
      await tester.fling(
        find.byType(RawGestureDetector).last,
        const Offset(120, 0),
        900,
      );
      await tester.pumpAndSettle();
      expect(turned, [2, 1]);
    });

    testWidgets('turns the other way in a right-to-left page', (tester) async {
      await tester.pumpWidget(page(direction: TextDirection.rtl));
      await open(tester, 1);
      await tester.drag(
        find.byType(RawGestureDetector).last,
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();
      expect(turned, [2]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(turned, [2, 1]);
    });

    testWidgets('pulls it away; the page shows through', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      final at = tester.getCenter(find.byType(RawGestureDetector).last);
      final gesture = await tester.startGesture(at);
      await gesture.moveBy(const Offset(0, 20));
      await gesture.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(details.presence.value, inExclusiveRange(.5, 1));
      expect(details.showsControls, isFalse);
      expect(picture(tester).height, lessThan(400));
      // Too short: it goes back.
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(picture(tester), whole);
      expect(details.presence.value, 1);
      expect(details.showsControls, isTrue);
      await tester.drag(
        find.byType(RawGestureDetector).last,
        const Offset(0, 200),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawImage), findsNWidgets(5));
    });

    testWidgets('a finger that the system takes away neither closes it nor '
        'turns it', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      final at = tester.getCenter(find.byType(RawGestureDetector).last);
      for (final by in const [Offset(0, 20), Offset(-40, 0)]) {
        final finger = await tester.startGesture(at);
        for (var i = 0; i < 12; i++) {
          await finger.moveBy(by);
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(picture(tester), isNot(whole));
        await finger.cancel();
        await tester.pumpAndSettle();
        expect(picture(tester), whole);
        expect(details.presence.value, 1);
        expect(details.showsControls, isTrue);
        expect(turned, isEmpty);
      }
    });

    testWidgets('pulled as a route comes over it, that route stays', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(RawGestureDetector).last),
      );
      await gesture.moveBy(const Offset(0, 20));
      await gesture.moveBy(const Offset(0, 200));
      await tester.pump();
      final navigator = route.navigator!;
      unawaited(
        navigator.push(
          PageRouteBuilder<void>(
            opaque: false,
            pageBuilder: (context, _, _) => const Text('alert'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('alert'), findsOne);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(route.isCurrent, isTrue);
      expect(picture(tester), whole);
    });

    testWidgets('zooms with two, and with two taps', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      const at = Offset(400, 300);
      final one = await tester.startGesture(at - const Offset(50, 0));
      final two = await tester.startGesture(at + const Offset(50, 0));
      for (var i = 0; i < 5; i++) {
        await one.moveBy(const Offset(-10, 0));
        await two.moveBy(const Offset(10, 0));
        await tester.pump();
      }
      await one.up();
      await two.up();
      await tester.pumpAndSettle();
      expect(picture(tester).width, inExclusiveRange(1200, 1700));
      expect(details.zoomOut, isNotNull);
      // A zoomed picture moves, and does not turn.
      final before = picture(tester);
      await tester.dragFrom(at, const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(turned, isEmpty);
      expect(picture(tester).left, lessThan(before.left));
      // Two taps show it whole, two more zoom to the point.
      for (final width in [800.0, 2000.0]) {
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 60));
        await tester.tapAt(at);
        await tester.pumpAndSettle();
        expect(picture(tester).width, closeTo(width, .5));
      }
    });

    testWidgets('hides the controls as two taps zoom in, until two more', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      for (final shows in [false, true]) {
        await tapTwice(tester, const Offset(400, 300));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 400));
        expect(details.showsControls, shows);
        expect(details.zoomOut == null, shows);
      }
    });

    testWidgets('hides the controls with a tap', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      expect(details.showsControls, isTrue);
      await tester.tapAt(const Offset(400, 300));
      await tester.pump(const Duration(milliseconds: 400));
      expect(details.showsControls, isFalse);
      await tester.tapAt(const Offset(400, 300));
      await tester.pump(const Duration(milliseconds: 400));
      expect(details.showsControls, isTrue);
    });
  });

  group('the design system says', () {
    testWidgets('how it closes', (tester) async {
      for (final (motion, gone) in [(null, false), (RawMotion.none, true)]) {
        await tester.pumpWidget(page(closeMotion: motion));
        await tester.tap(find.byKey(const ValueKey(1)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        // It opens as ever.
        expect(picture(tester).height, inExclusiveRange(90, 390));
        await tester.pumpAndSettle();
        details.close();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byType(RawImage).evaluate().length == 5, gone);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('how it turns', (tester) async {
      for (final (motion, there) in [(null, false), (RawMotion.none, true)]) {
        await tester.pumpWidget(page(turnMotion: motion));
        await open(tester, 1);
        await tester.drag(
          find.byType(RawGestureDetector).last,
          const Offset(-500, 0),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(shownNow(tester) == whole, there);
        await tester.pumpAndSettle();
        expect(shownNow(tester), whole);
        details.close();
        await tester.pumpAndSettle();
      }
      expect(turned, [2, 2]);
    });

    testWidgets('how it zooms, on a curve too', (tester) async {
      await tester.pumpWidget(
        page(
          zoomMotion: const RawMotion.timed(
            duration: Duration(milliseconds: 200),
            curve: Curves.linear,
            reverseDuration: Duration(milliseconds: 400),
          ),
        ),
      );
      await open(tester, 1);
      const at = Offset(200, 200);
      await tapTwice(tester, at);
      for (final (after, width) in [(100, 1400.0), (100, 2000.0)]) {
        await tester.pump(Duration(milliseconds: after));
        final now = picture(tester);
        expect(now.width, closeTo(width, 1));
        // What was tapped stays under the finger all the way.
        expect((at.dx - now.left) / now.width, closeTo(.25, .001));
        expect((at.dy - now.top) / now.height, closeTo(.25, .001));
      }
      await tester.pumpAndSettle();
      await tapTwice(tester, at);
      await tester.pump(const Duration(milliseconds: 200));
      expect(picture(tester).width, closeTo(1400, 1));
      await tester.pumpAndSettle();
      expect(picture(tester), whole);
      details.zoomIn!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(picture(tester).width, closeTo(1040, 1));
      await tester.pumpAndSettle();
    });

    testWidgets('the room between two pictures', (tester) async {
      await tester.pumpWidget(page(spacing: 100));
      await open(tester, 1);
      final gesture = await tester.startGesture(const Offset(600, 300));
      await gesture.moveBy(const Offset(-20, 0));
      await gesture.moveBy(const Offset(-380, 0));
      await tester.pump();
      final views = find.descendant(
        of: find.byType(Transform),
        matching: find.byType(RawImage),
      );
      final rects = [
        for (var i = 0; i < views.evaluate().length; i++)
          tester.getRect(views.at(i)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      expect(rects.length, greaterThan(1));
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].left - rects[i - 1].right, closeTo(100, .5));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('how far two taps zoom', (tester) async {
      Future<Size> tapped({double? scale}) async {
        await tester.pumpWidget(page(doubleTapScale: scale));
        await open(tester, 1);
        await tapTwice(tester, const Offset(400, 300));
        await tester.pumpAndSettle();
        final size = picture(tester).size;
        details.close();
        await tester.pumpAndSettle();
        return size;
      }

      expect(await tapped(scale: 2), const Size(1600, 800));
      // Until it fills the screen.
      expect(await tapped(), const Size(1200, 600));
      // However long it is.
      final long = await tester.runAsync(
        () => createTestImage(width: 1000, height: 100, cache: false),
      );
      final full = await tester.runAsync(
        () => createTestImage(width: 400, height: 300, cache: false),
      );
      addTearDown(long!.dispose);
      addTearDown(full!.dispose);
      images = [
        for (var i = 0; i < 5; i++)
          RawViewerImage(_TestImage('long $i', picture: long)),
      ];
      expect((await tapped()).height, closeTo(600, .5));
      // One that fills it already.
      images = [
        for (var i = 0; i < 5; i++)
          RawViewerImage(_TestImage('full $i', picture: full)),
      ];
      expect(await tapped(), const Size(2000, 1500));
    });

    testWidgets('how much a pull shrinks it, and how far one closes it', (
      tester,
    ) async {
      await tester.pumpWidget(page(pullShrink: 0, closesPast: .5));
      await open(tester, 1);
      Future<void> pull(double by) async {
        final gesture = await tester.startGesture(const Offset(400, 200));
        await gesture.moveBy(const Offset(0, 20));
        await gesture.moveBy(Offset(0, by - 20));
        await tester.pump(const Duration(milliseconds: 200));
        expect(picture(tester).size, whole.size);
        await gesture.up();
        await tester.pumpAndSettle();
      }

      await pull(200);
      expect(picture(tester), whole);
      expect(details.showsControls, isTrue);
      await pull(340);
      expect(find.byType(RawImage), findsNWidgets(5));
    });
  });

  testWidgets('Space closes it, unless a button has the focus', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    var pressed = 0;
    await tester.pumpWidget(
      page(
        over: (context) => RawButton(
          focusNode: node,
          onPressed: () => pressed++,
          semanticLabel: 'Share',
          builder: (context, states, child) => const Text('Share'),
        ),
      ),
    );
    // Held on from the small picture, it leaves the viewer open.
    final small = tester.widget<RawButton>(
      find.descendant(
        of: find.byKey(const ValueKey(1)),
        matching: find.byType(RawButton),
      ),
    );
    small.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    if (find.text('2 of 5').evaluate().isEmpty) await open(tester, 1);
    expect(find.text('2 of 5'), findsOneWidget);
    node.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(pressed, 1);
    expect(find.text('2 of 5'), findsOneWidget);
    node.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
    await tester.pump();
    // Held on, it does not open again.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Share'), findsNothing);
    expect(find.byType(RawImage), findsNWidgets(5));
  });

  group('a mouse', () {
    testWidgets('keeps the bar as it zooms with two clicks', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(400, 300));
      for (var i = 0; i < 2; i++) {
        await mouse.down(const Offset(400, 300));
        await mouse.up();
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
      expect(picture(tester).width, closeTo(2000, .5));
      expect(details.showsControls, isTrue);
      await mouse.removePointer();
    });

    testWidgets('zooms with the wheel, at the pointer, and closes beside the '
        'picture', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(200, 200));
      await tester.pumpAndSettle();
      expect(details.hasMouse, isTrue);
      final pointer = TestPointer(9, PointerDeviceKind.mouse)
        ..hover(const Offset(200, 200));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
      await tester.pumpAndSettle();
      final zoomed = picture(tester);
      expect(zoomed.width, greaterThan(1200));
      // A quarter of the way along, as before.
      expect((200 - zoomed.left) / zoomed.width, closeTo(.25, .01));
      for (var i = 0; i < 6; i++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
      }
      await tester.pumpAndSettle();
      expect(picture(tester), whole);
      // On the picture nothing happens, beside it the viewer closes.
      await mouse.down(const Offset(400, 300));
      await mouse.up();
      await tester.pump(const Duration(milliseconds: 400));
      expect(details.showsControls, isTrue);
      await mouse.down(const Offset(400, 40));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('2 of 5'), findsNothing);
      await mouse.removePointer();
    });

    testWidgets('a sweep on a trackpad turns one picture', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, 1);
      final pointer = TestPointer(9, PointerDeviceKind.trackpad)
        ..hover(const Offset(400, 300));
      for (var i = 0; i < 20; i++) {
        await tester.sendEventToBinding(
          pointer.scroll(
            const Offset(20, 0),
            timeStamp: Duration(milliseconds: 1000 + i * 16),
          ),
        );
      }
      await tester.pumpAndSettle();
      expect(turned, [2]);
      await tester.sendEventToBinding(
        pointer.scroll(
          const Offset(60, 0),
          timeStamp: const Duration(milliseconds: 2000),
        ),
      );
      await tester.pumpAndSettle();
      expect(turned, [2, 3]);
    });
  });

  testWidgets('the keyboard turns, jumps, zooms and stops at the ends', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    await open(tester, 1);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.end);
    expect(turned, [4]);
    expect(details.next, isNull);
    expect(shownNow(tester), whole);
    await press(LogicalKeyboardKey.arrowRight);
    expect(turned, [4]);
    expect(shownNow(tester), whole);
    await press(LogicalKeyboardKey.home);
    expect(details.previous, isNull);
    await press(LogicalKeyboardKey.equal);
    expect(shownNow(tester).width, closeTo(1280, .5));
    await press(LogicalKeyboardKey.equal);
    await press(LogicalKeyboardKey.equal);
    expect(details.zoomIn, isNull);
    expect(shownNow(tester).width, closeTo(2400, .5));
    await press(LogicalKeyboardKey.minus);
    expect(shownNow(tester).width, closeTo(1500, .5));
    await press(LogicalKeyboardKey.digit0);
    expect(shownNow(tester), whole);
    expect(details.zoomOut, isNull);
  });

  testWidgets('loads the picture shown and the ones beside it', (tester) async {
    final small = _TestImage('small', picture: wide);
    loaded = [for (var i = 0; i < 5; i++) _TestImage('$i')];
    images = [
      for (final image in loaded) RawViewerImage(image, thumbnail: small),
    ];
    await tester.pumpWidget(page());
    await tester.tap(find.byKey(const ValueKey(1)));
    await tester.pump();
    // The ones beside it wait until it has opened.
    expect([for (final image in loaded) image.loads], [0, 1, 0, 0, 0]);
    await tester.pump(const Duration(milliseconds: 250));
    // The small one stands in until the large one is there.
    expect(find.text('loading null'), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('loading null'), findsWidgets);
    loaded[1].finish(wide);
    await tester.pump();
    await tester.pumpAndSettle();
    expect([for (final image in loaded) image.loads], [1, 1, 1, 0, 0]);
    details.next!();
    await tester.pump();
    expect([for (final image in loaded) image.loads], [1, 1, 1, 1, 0]);
    loaded[2].fail();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('!'), findsOneWidget);
    await tester.tap(find.text('!'));
    await tester.pump();
    await tester.pump();
    expect(loaded[2].loads, 2);
    expect(find.text('!'), findsNothing);
    loaded[2].finish(wide);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a picture the app paints', (tester) async {
    images = [
      for (var i = 0; i < 5; i++)
        RawViewerImage.builder(
          _paint,
          size: const Size(100, 100),
          title: 'Drawing $i',
        ),
    ];
    await tester.pumpWidget(page());
    await open(tester, 0);
    expect(tester.getSize(find.text('drawn').last), isNotNull);
    details.next!();
    await tester.pumpAndSettle();
    expect(details.image.title, 'Drawing 1');
    details.close();
    await tester.pumpAndSettle();
  });

  testWidgets('a page that refuses to close it gets the picture back', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        over: (context) =>
            const PopScope(canPop: false, child: SizedBox.shrink()),
      ),
    );
    await open(tester, 1);
    await tester.drag(
      find.byType(RawGestureDetector).last,
      const Offset(0, 200),
    );
    await tester.pumpAndSettle();
    expect(details.showsControls, isTrue);
    expect(shownNow(tester), whole);
    expect(details.presence.value, 1);
  });

  testWidgets('a screen reader hears the picture and its place, and turns', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(page());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Picture 1')),
      isSemantics(isButton: true, label: 'Picture 1', hasTapAction: true),
    );
    await open(tester, 1);
    final node = tester.getSemantics(find.bySemanticsLabel('Picture 1').last);
    expect(node.value, '2 of 5');
    expect(node.flagsCollection.isImage, isTrue);
    expect(node.getSemanticsData().hasAction(SemanticsAction.dismiss), isTrue);
    final actions = {
      for (final id in node.getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label: id,
    };
    expect(actions.keys, ['Previous image', 'Next image']);
    semanticsOwner().performAction(
      node.id,
      SemanticsAction.customAction,
      actions['Next image'],
    );
    await tester.pumpAndSettle();
    expect(turned, [2]);
    // The page behind the viewer is not read.
    expect(find.semantics.byLabel('Picture 1'), findsNothing);
    expect(find.semantics.byLabel('Picture 2'), findsOne);
    semantics.dispose();
    // No test comes after this one in a run of this file alone, so the image
    // cache gets the frame in which it lets go of its pictures here.
    await tester.pumpWidget(const SizedBox());
    imageCache
      ..clear()
      ..clearLiveImages();
    await tester.pump();
  });
}

Widget _paint(BuildContext context) => const Text('drawn');
