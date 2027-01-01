import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;

// A card with a Mac's sizes comes and goes as a sheet does on a Mac (a film of our own window on macOS 27.3, 60 frames a second, light and
// dark): it fades in from 33 points above its place and is there .28 s later, opaque after .14 s, while the page beside it gets darker
// evenly over .25 s, to a grey: white to 205 and black to 103, in the dark to 112 and 13; going, it goes back up there and fades over .27 s. On an iPad it
// rises from the foot of the screen as ever, over a page under black.
void main() {
  const size = Size(1200, 900);
  const content = ValueKey('content');
  final pane = find.byType(GlassPane);

  // Shows it closed; what is returned opens and closes it.
  Future<Future<void> Function({required bool open})> show(
    WidgetTester t, {
    bool desktop = true,
    bool dark = false,
    RawMotionMode motion = RawMotionMode.full,
    List<double>? heights,
    bool? dismissible,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final there = ValueNotifier(false);
    addTearDown(there.dispose);
    Widget sizes(Widget child) => desktop
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          platformBrightness: dark ? Brightness.dark : Brightness.light,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RawMotionScope(
            mode: motion,
            child: sizes(
              GlassScope(
                child: Overlay.wrap(
                  child: ValueListenableBuilder(
                    valueListenable: there,
                    builder: (context, shown, _) => GlassSheet(
                      open: shown,
                      onOpenChanged: (value) => there.value = value,
                      heights: heights,
                      dismissible: dismissible,
                      content: (context) => const RepaintBoundary(
                        key: content,
                        child: SizedBox(height: 300),
                      ),
                      child: const ColoredBox(
                        color: Color(0xFFFFFFFF),
                        child: SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return ({required bool open}) async {
      there.value = open;
      await t.pump();
      await t.pump();
    };
  }

  // How much there is of the card: nothing where it isn't drawn, and an opacity layer holds it while it is less than all.
  double there(WidgetTester t) =>
      t.renderObject(find.byKey(content)).debugLayer?.attached ?? false
      ? t.layers.whereType<OpacityLayer>().fold(1, (k, l) => k * l.alpha! / 255)
      : 0;

  // What lies over the page beside it.
  Color shade(WidgetTester t) {
    Paint? seen;
    final paint = find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Shade',
    );
    expect(
      t.renderObject(paint),
      paints..everything((method, args) {
        if (method == #drawRect) seen ??= args[1] as Paint;
        return true;
      }),
    );
    return seen!.color;
  }

  // Frame by frame until nothing moves: when, how far above [place], how much of it, how dark the page.
  Future<List<({int ms, double above, double there, double shade})>> film(
    WidgetTester t,
    double place,
  ) async {
    final frames = <({int ms, double above, double there, double shade})>[];
    for (var ms = 8; ms <= 480 && pane.evaluate().isNotEmpty; ms += 8) {
      await t.pump(const Duration(milliseconds: 8));
      if (pane.evaluate().isEmpty) break;
      frames.add((
        ms: ms,
        above: place - t.getTopLeft(pane).dy,
        there: there(t),
        shade: shade(t).a / .6,
      ));
    }
    return frames;
  }

  for (final heights in [
    null,
    [.5],
    [.4, .8],
  ]) {
    final name = heights == null ? 'as high as its content' : 'of $heights';
    testWidgets('a card $name fades in and out where it stands', (t) async {
      final turn = await show(t, heights: heights);
      await turn(open: true);
      await t.pumpAndSettle();
      final rest = t.getRect(pane);
      expect(there(t), 1);

      await turn(open: false);
      final out = await film(t, rest.top);
      expect(
        out.last.ms,
        inInclusiveRange(240, 300),
        reason: 'then it is gone',
      );
      expect(out.last.above, inInclusiveRange(29, 33));
      expect(out.last.there, lessThan(.1));
      for (final (i, f) in out.indexed.skip(1)) {
        expect(f.above, greaterThanOrEqualTo(out[i - 1].above));
        expect(f.there, lessThanOrEqualTo(out[i - 1].there));
        expect(f.shade, lessThanOrEqualTo(out[i - 1].shade));
      }
      await t.pumpAndSettle();
      expect(pane, findsNothing);

      await turn(open: true);
      final into = await film(t, rest.top);
      expect(into.first.above, inInclusiveRange(28, 33));
      expect(into.first.there, lessThan(.2));
      final whole = into.firstWhere((f) => f.there == 1).ms,
          still = into.firstWhere((f) => f.above.abs() < .01).ms,
          dark = into.firstWhere((f) => f.shade > .999).ms;
      expect(whole, inInclusiveRange(140, 170));
      expect(dark, inInclusiveRange(250, 280));
      expect(still, inInclusiveRange(280, 310));
      // Evenly: half as dark half way.
      expect(
        into.firstWhere((f) => f.shade >= .5).ms - into.first.ms,
        inInclusiveRange(104, 144),
      );
      expect(t.getRect(pane), rest);
    });
  }

  // AppKit's, measured: a click on the page behind does nothing; Escape closes it.
  testWidgets(
    'a click beside a Mac\'s leaves it, Escape closes it; a tap beside an iPad\'s closes it',
    (t) async {
      const beside = Offset(40, 450);
      for (final (desktop, dismissible, closes) in [
        (true, null, false),
        (true, true, true),
        (true, false, false),
        (false, null, true),
        (false, false, false),
      ]) {
        final name = '${desktop ? 'a Mac' : 'an iPad'}, $dismissible';
        final turn = await show(t, desktop: desktop, dismissible: dismissible);
        await turn(open: true);
        await t.pumpAndSettle();
        await t.tapAt(
          beside,
          kind: desktop ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        await t.pumpAndSettle();
        expect(pane, closes ? findsNothing : findsOne, reason: name);
        await turn(open: true);
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(
          pane,
          dismissible == false ? findsOne : findsNothing,
          reason: '$name, Escape',
        );
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    "a mouse and a trackpad don't pull a Mac's down, a finger does, as on an iPad",
    (t) async {
      for (final (desktop, kind) in [
        (true, PointerDeviceKind.mouse),
        (true, PointerDeviceKind.trackpad),
        (true, PointerDeviceKind.touch),
        (false, PointerDeviceKind.touch),
      ]) {
        final name = '${desktop ? 'a Mac' : 'an iPad'}, ${kind.name}';
        final turn = await show(t, desktop: desktop);
        await turn(open: true);
        await t.pumpAndSettle();
        await t.pump(const Duration(seconds: 1));
        final there = t.getRect(find.byKey(content)),
            finger = kind == PointerDeviceKind.touch;
        final hold = await t.createGesture(kind: kind);
        final pad = kind == PointerDeviceKind.trackpad;
        pad
            ? await hold.panZoomStart(there.center)
            : await hold.down(there.center);
        for (var y = 20.0; y <= 400; y += 20) {
          pad
              ? await hold.panZoomUpdate(there.center, pan: Offset(0, y))
              : await hold.moveTo(there.center + Offset(0, y));
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(
          t.getRect(find.byKey(content)).top - there.top,
          finger ? greaterThan(200) : 0,
          reason: name,
        );
        pad ? await hold.panZoomEnd() : await hold.up();
        await t.pumpAndSettle();
        expect(pane, finger ? findsNothing : findsOne, reason: name);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets("two fingers over a list at its top leave a Mac's where it is", (
    t,
  ) async {
    for (final device in [GlassDevice.desktop, GlassDevice.mobile]) {
      await t.pumpWidget(
        GlassApp(
          device: device,
          home: GlassSheet(
            open: true,
            onOpenChanged: (_) {},
            content: (context) => SizedBox(
              height: 300,
              child: ListView(
                children: [
                  for (var i = 0; i < 30; i++)
                    SizedBox(height: 40, child: Text('Row $i')),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      final rest = t.getTopLeft(pane.last).dy,
          at = t.getCenter(find.text('Row 2'));
      final pad = await t.createGesture(kind: PointerDeviceKind.trackpad);
      await pad.panZoomStart(at);
      for (var y = 20.0; y <= 200; y += 20) {
        await pad.panZoomUpdate(at, pan: Offset(0, y));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(
        t.getTopLeft(pane.last).dy - rest,
        device == GlassDevice.desktop ? 0 : greaterThan(100),
        reason: '$device',
      );
      await pad.panZoomEnd();
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets("the page under it turns a Mac's grey, on an iPad darker", (
    t,
  ) async {
    int over(int page) {
      final c = shade(t);
      expect((c.r, c.g), (c.b, c.b), reason: 'a grey');
      return (page * (1 - c.a) + 255 * c.r * c.a).round();
    }

    for (final (desktop, dark, white, black) in [
      (true, false, 205, 103),
      (true, true, 112, 13),
      (false, false, 204, 0),
      (false, true, 133, 0),
    ]) {
      final turn = await show(t, desktop: desktop, dark: dark);
      await turn(open: true);
      await t.pumpAndSettle();
      final name = '${desktop ? 'a Mac' : 'an iPad'}, dark: $dark';
      expect(over(255), closeTo(white, 1), reason: name);
      expect(over(0), closeTo(black, 1), reason: name);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('it turns back from where it is', (t) async {
    final turn = await show(t);
    await turn(open: true);
    await t.pumpAndSettle();
    final place = t.getTopLeft(pane).dy;
    await turn(open: false);
    await t.pump(const Duration(milliseconds: 120));
    final above = place - t.getTopLeft(pane).dy, faint = there(t);
    expect(above, inInclusiveRange(2, 31));
    expect(faint, inExclusiveRange(.2, .9));
    await turn(open: true);
    expect(place - t.getTopLeft(pane).dy, moreOrLessEquals(above, epsilon: 3));
    expect(there(t), moreOrLessEquals(faint, epsilon: .1));
    await t.pumpAndSettle();
    expect(t.getTopLeft(pane).dy, place);
    expect(there(t), 1);
  });

  testWidgets('pulled down far enough and let go, it goes down from there', (
    t,
  ) async {
    final turn = await show(t);
    await turn(open: true);
    await t.pumpAndSettle();
    final place = t.getTopLeft(pane).dy;
    final g = await t.startGesture(
      t.getCenter(pane),
      kind: PointerDeviceKind.touch,
    );
    // More than half of its way out of the window, 300 points.
    for (var i = 0; i < 15; i++) {
      await g.moveBy(const Offset(0, 24));
      await t.pump(const Duration(milliseconds: 16));
    }
    final pulled = t.getTopLeft(pane).dy;
    expect(pulled, greaterThan(place + 180));
    await g.up();
    await t.pump();
    var last = pulled;
    while (pane.evaluate().isNotEmpty) {
      final top = t.getTopLeft(pane).dy;
      expect(top, greaterThanOrEqualTo(last));
      expect(there(t), 1);
      last = top;
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(last, greaterThan(pulled + 100));
  });

  testWidgets('with less motion it only fades, and with none it is there', (
    t,
  ) async {
    var turn = await show(t);
    await turn(open: true);
    await t.pumpAndSettle();
    final place = t.getTopLeft(pane).dy;
    await t.pumpWidget(const SizedBox());

    turn = await show(t, motion: RawMotionMode.reduced);
    await turn(open: true);
    final calm = await film(t, place);
    expect(calm.map((f) => f.above), everyElement(0));
    expect(calm.first.there, lessThan(.2));
    expect(calm.firstWhere((f) => f.there == 1).ms, lessThan(170));
    await t.pumpWidget(const SizedBox());

    turn = await show(t, motion: RawMotionMode.off);
    await turn(open: true);
    await t.pump();
    expect((t.getTopLeft(pane).dy, there(t)), (place, 1));
    await turn(open: false);
    await t.pump();
    expect(pane, findsNothing);
  });

  testWidgets('with the sizes of an iPad it rises from the foot, opaque', (
    t,
  ) async {
    final turn = await show(t, desktop: false);
    await turn(open: true);
    final into = await film(t, 0);
    expect(-into.first.above, greaterThan(700));
    // Nothing of it shows before it sets off.
    expect(
      into.skipWhile((f) => f.there == 0).map((f) => f.there),
      everyElement(1),
    );
    expect(into.where((f) => f.there == 0).length, lessThan(3));
    await t.pumpAndSettle();
    await turn(open: false);
    final out = await film(t, 0);
    expect(-out.last.above, greaterThan(800));
    expect(out.map((f) => f.there), everyElement(1));
  });

  // A sheet of a Mac's own window, 260 by 120 in 1200 by 760, stands exactly in its middle, across and down, over the sidebar too.
  group('on a Mac it stands in the middle of the window', () {
    const windows = [Size(1024, 1300), Size(1440, 900), Size(2560, 1300)];

    // One sheet as high as what lies on it, [content]; a second one over it where [over] has a height.
    Future<void> stand(
      WidgetTester t,
      Size window, {
      required ValueNotifier<double> content,
      double? over,
      TextDirection way = TextDirection.ltr,
      List<double>? heights,
      Size card = const Size(580, 660),
    }) async {
      t.view
        ..physicalSize = window
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Widget sheet(Widget lies, Widget child) => GlassSheet(
        open: true,
        onOpenChanged: (_) {},
        heights: heights,
        cardSize: card,
        content: (_) => SingleChildScrollView(child: lies),
        child: child,
      );
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: window),
          child: Directionality(
            textDirection: way,
            child: GlassSizes.desktop(
              child: GlassScope(
                child: Overlay.wrap(
                  child: sheet(
                    ValueListenableBuilder(
                      valueListenable: content,
                      builder: (_, high, _) => SizedBox(height: high),
                    ),
                    over == null
                        ? const SizedBox.expand()
                        : sheet(
                            SizedBox(height: over),
                            const SizedBox.expand(),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    void middle(WidgetTester t, Size window, {double? high, int at = 0}) {
      final box = t.getRect(pane.at(at));
      expect(box.center.dx, moreOrLessEquals(window.width / 2, epsilon: .5));
      expect(box.center.dy, moreOrLessEquals(window.height / 2, epsilon: .5));
      if (high != null) {
        expect(box.height, moreOrLessEquals(high, epsilon: .5));
      }
    }

    for (final window in windows) {
      final name = '${window.width.round()} by ${window.height.round()}';
      testWidgets('$name, whatever its height', (t) async {
        for (final way in TextDirection.values) {
          for (final (high, seen) in [
            (120.0, 120.0),
            (300.0, 300.0),
            (640.0, 640.0),
            // No higher than its room, and what lies on it scrolls.
            (3000.0, 660.0),
          ]) {
            final content = ValueNotifier(high);
            addTearDown(content.dispose);
            await stand(t, window, content: content, way: way);
            middle(t, window, high: seen);
            await t.pumpWidget(const SizedBox());
          }
        }
      });

      testWidgets('$name, with a margin where it is as high as the window', (
        t,
      ) async {
        final content = ValueNotifier(3000.0);
        addTearDown(content.dispose);
        await stand(t, window, content: content, card: const Size(580, 5000));
        middle(t, window, high: window.height - 48);
      });

      testWidgets('$name, as it gets higher and lower, and with heights', (
        t,
      ) async {
        final content = ValueNotifier(120.0);
        addTearDown(content.dispose);
        await stand(t, window, content: content);
        for (final high in [300.0, 640.0, 200.0]) {
          content.value = high;
          await t.pumpAndSettle();
          middle(t, window, high: high);
        }
        await t.pumpWidget(const SizedBox());
        content.value = 240;
        await stand(t, window, content: content, heights: const [.4, .8]);
        middle(t, window, high: 240);
      });

      testWidgets('$name, one over another', (t) async {
        final content = ValueNotifier(480.0);
        addTearDown(content.dispose);
        await stand(t, window, content: content, over: 160);
        expect(pane, findsNWidgets(2));
        for (final at in [0, 1]) {
          middle(t, window, at: at);
        }
      });
    }
  });
}
