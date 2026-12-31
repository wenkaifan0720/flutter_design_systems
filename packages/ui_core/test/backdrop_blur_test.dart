// What glass costs a frame in a browser, and that it looks as a backdrop filter
// does. A test runs on a desktop engine: RawBackdropScope.debugShares has it
// draw as a browser does.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/src/internal/steady_round.dart';
import 'package:ui_core/ui_core.dart';

const _window = Size(400, 600);

const _vivid = <double>[
  1.4, -.3, -.1, 0, 0, //
  -.2, 1.3, -.1, 0, 0, //
  -.2, -.3, 1.5, 0, 0, //
  0, 0, 0, 1, 0, //
];

Widget _glass({
  double sigma = 24,
  List<double>? colors = _vivid,
  ShapeBorder shape = const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  ),
  bool grouped = false,
  Widget? child,
}) => RawBackdropSurface(
  child: Stack(
    children: [
      Positioned.fill(
        child: RawBackdropBlur(
          sigma: sigma,
          colors: colors,
          shape: shape,
          grouped: grouped,
        ),
      ),
      ?child,
    ],
  ),
);

Widget _card(int i, {double height = 90}) => Padding(
  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
  child: SizedBox(
    height: height,
    child: _glass(grouped: true, child: Center(child: Text('Card $i'))),
  ),
);

// A page's light: wide soft colours that stand still.
Widget _light() => const Positioned.fill(
  child: RepaintBoundary(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-.6, -.4),
          radius: 1.2,
          colors: [Color(0xFF6A5AE0), Color(0xFFE05A9A), Color(0xFF203050)],
        ),
      ),
    ),
  ),
);

Widget _app(List<Widget> children, {Color color = const Color(0xFF102030)}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DefaultTextStyle(
        style: const TextStyle(fontSize: 14, color: Color(0xFFFFFFFF)),
        child: RepaintBoundary(
          key: const Key('window'),
          child: RawBackdropScope(
            color: color,
            child: Stack(fit: StackFit.expand, children: children),
          ),
        ),
      ),
    );

void _size(WidgetTester tester) {
  tester.view
    ..physicalSize = _window * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

List<Widget> _barAndButton(double x) => [
  _light(),
  Positioned(
    left: x,
    top: 210,
    width: 60,
    height: 60,
    child: const ColoredBox(color: Color(0xFFFFE040)),
  ),
  Positioned(
    left: 20,
    top: 200,
    height: 64,
    child: BackdropGroup(
      child: Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 240,
            height: 64,
            child: _glass(grouped: true, shape: const StadiumBorder()),
          ),
          SizedBox(
            width: 52,
            height: 52,
            child: _glass(grouped: true, shape: const CircleBorder()),
          ),
        ],
      ),
    ),
  ),
];

Future<void> _frames(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    // Something changes elsewhere, a caret say.
    tester.binding.scheduleForcedFrame();
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<Uint8List> _picture(WidgetTester tester) async {
  final layer =
      tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('window')),
              )
              .debugLayer!
          as OffsetLayer;
  return (await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & _window, pixelRatio: 3);
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

// The share of the channels that differ by more than what no eye sees, and the
// mean difference.
(double, double) _apart(Uint8List a, Uint8List b) {
  expect(a.length, b.length);
  var far = 0, sum = 0;
  for (var i = 0; i < a.length; i++) {
    final d = (a[i] - b[i]).abs();
    if (d > 8) far++;
    sum += d;
  }
  return (far / a.length, sum / a.length);
}

// [page] drawn as a browser draws it against each pane a BackdropFilter: once in
// the first frame, once with what is kept. A desktop engine lets a backdrop
// filter see no further than its clip, a browser as far as the window: where it
// matters, [reference] is what is to be seen.
Future<void> _looksTheSame(
  WidgetTester tester,
  List<Widget> Function() page, {
  List<Widget> Function()? reference,
}) async {
  void same(String when, (double, double) apart) {
    expect(apart.$1, lessThan(.0015), reason: '$when $apart');
    expect(apart.$2, lessThan(.8), reason: '$when $apart');
  }

  _size(tester);
  RawBackdropScope.debugShares = false;
  await tester.pumpWidget(_app((reference ?? page)()));
  await tester.pump();
  final wanted = await _picture(tester);
  await tester.pumpWidget(const SizedBox());
  RawBackdropScope.debugShares = true;
  await tester.pumpWidget(_app(page()));
  expect(RawBackdropScope.debugFrame.alone, 0);
  same('at first', _apart(await _picture(tester), wanted));
  await _frames(tester, 6);
  await tester.pump(const Duration(milliseconds: 400));
  await _frames(tester, 1);
  await tester.pump(const Duration(milliseconds: 400));
  await _frames(tester, 1);
  final frame = RawBackdropScope.debugFrame;
  expect(frame.kept, greaterThan(0), reason: '$frame');
  same('kept', _apart(await _picture(tester), wanted));
}

void main() {
  setUp(() => RawBackdropScope.debugShares = true);
  tearDown(() => RawBackdropScope.debugShares = null);

  Widget list({int count = 20, Widget Function(int i)? item}) =>
      ListView.builder(
        itemCount: count,
        itemBuilder: (context, i) => item?.call(i) ?? _card(i),
      );

  testWidgets('cards that scroll over a still background need no blur', (
    tester,
  ) async {
    _size(tester);
    await tester.pumpWidget(_app([_light(), list()]));
    final made = RawBackdropScope.debugFrame.made;
    await _frames(tester, 5);
    expect(RawBackdropScope.debugFrame.made - made, 1);
    final drag = await tester.startGesture(const Offset(200, 400));
    for (var i = 0; i < 40; i++) {
      await drag.moveBy(const Offset(0, -15));
      await tester.pump(const Duration(milliseconds: 16));
      final frame = RawBackdropScope.debugFrame;
      expect((frame.blurs, frame.alone), (0, 0), reason: 'frame $i');
      expect(frame.kept, greaterThan(4));
    }
    await drag.up();
    expect(RawBackdropScope.debugFrame.made - made, 1);
  });

  testWidgets('a card larger than the window is no exception', (tester) async {
    _size(tester);
    await tester.pumpWidget(
      _app([_light(), list(count: 4, item: (i) => _card(i, height: 1500))]),
    );
    final made = RawBackdropScope.debugFrame.made;
    await _frames(tester, 5);
    final drag = await tester.startGesture(const Offset(200, 400));
    for (var i = 0; i < 20; i++) {
      await drag.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
      expect(RawBackdropScope.debugFrame.blurs, 0);
    }
    await drag.up();
    expect(RawBackdropScope.debugFrame.made - made, 1);
  });

  testWidgets('a page in one column, with words between its cards', (
    tester,
  ) async {
    _size(tester);
    Widget page({Widget? under}) => _app([
      _light(),
      SingleChildScrollView(
        child: Column(
          children: [
            for (var i = 0; i < 12; i++) ...[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Heading $i'),
              ),
              Stack(children: [?under, _card(i)]),
            ],
          ],
        ),
      ),
    ]);
    await tester.pumpWidget(page());
    final made = RawBackdropScope.debugFrame.made;
    await _frames(tester, 5);
    Future<void> scroll(int blurs) async {
      final drag = await tester.startGesture(const Offset(200, 400));
      for (var i = 0; i < 10; i++) {
        await drag.moveBy(const Offset(0, -15));
        await tester.pump(const Duration(milliseconds: 16));
        expect(
          RawBackdropScope.debugFrame.blurs,
          blurs == 0 ? 0 : greaterThan(blurs),
        );
      }
      await drag.up();
      await tester.pumpAndSettle();
    }

    await scroll(0);
    expect(RawBackdropScope.debugFrame.made - made, 1);
    // A card that lies on something sees it.
    await tester.pumpWidget(page(under: const Text('Words under the glass')));
    await scroll(1);
  });

  testWidgets('what stands round a card and paints nothing is no exception', (
    tester,
  ) async {
    _size(tester);
    final round = <Widget Function(Widget card)>[
      // Under the card a place that holds nothing now, over it something.
      (card) => Stack(
        children: [
          const Positioned.fill(child: IgnorePointer(child: SizedBox())),
          card,
          const Positioned(left: 30, top: 10, child: Text('Over the glass')),
        ],
      ),
      (card) => RawTapTargetPadding(child: card),
      (card) => RawPopover(
        anchorBuilder: (_, _) => card,
        overlayBuilder: (_, _) => const Text('Opened'),
      ),
      (card) => RawTooltipPlacement(
        builder: (_, place) => RawTooltip(
          semanticsTooltip: 'Tip',
          positionDelegate: place,
          tooltipBuilder: (_, _) => const Text('Tip'),
          child: card,
        ),
      ),
    ];
    await tester.pumpWidget(
      _app([
        _light(),
        SingleChildScrollView(
          child: Column(
            children: [
              for (var i = 0; i < 16; i++) ...[
                Text('Heading $i'),
                round[i % round.length](_card(i)),
              ],
            ],
          ),
        ),
      ]),
    );
    await _frames(tester, 12);
    final drag = await tester.startGesture(const Offset(5, 400));
    for (var i = 0; i < 24; i++) {
      await drag.moveBy(const Offset(0, -15));
      await tester.pump(const Duration(milliseconds: 16));
      expect(RawBackdropScope.debugFrame.blurs, 0, reason: '$i');
    }
    await drag.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a bar is blurred while the page moves under it, and not while '
      'only something else changes', (tester) async {
    _size(tester);
    final words = ValueNotifier('a');
    addTearDown(words.dispose);
    await tester.pumpWidget(
      _app([
        _light(),
        list(item: (i) => SizedBox(height: 40, child: Text('Row $i'))),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 60,
          child: _glass(
            shape: const RoundedRectangleBorder(),
            child: ValueListenableBuilder(
              valueListenable: words,
              builder: (context, value, _) => Text(value),
            ),
          ),
        ),
      ]),
    );
    final drag = await tester.startGesture(const Offset(200, 400));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, -15));
      await tester.pump(const Duration(milliseconds: 16));
      expect(RawBackdropScope.debugFrame.blurs, i == 0 ? isNotNull : 1);
      expect(RawBackdropScope.debugFrame.alone, 0);
    }
    await drag.up();
    await tester.pumpAndSettle();
    // The page has rested for long: its picture is made in one of the next frames.
    final made = RawBackdropScope.debugFrame.made;
    await tester.pump(const Duration(seconds: 5));
    await _frames(tester, 4);
    expect(RawBackdropScope.debugFrame.made - made, 1);
    for (final value in ['ab', 'abc', 'abcd']) {
      words.value = value;
      await tester.pump(const Duration(milliseconds: 90));
      final frame = RawBackdropScope.debugFrame;
      expect((frame.blurs, frame.alone, frame.kept), (0, 0, 1));
    }
    expect(RawBackdropScope.debugFrame.made - made, 1);
  });

  testWidgets(
    'what is painted anew beside the cards leaves them their picture',
    (tester) async {
      _size(tester);
      final light = _light(), cards = ListView(children: [_card(0), _card(1)]);
      for (var i = 0; i < 12; i++) {
        // On the layer the scope itself paints on, as a route that opens is.
        await tester.pumpWidget(
          _app([light, cards, Align(child: Text('Step $i'))]),
        );
        await tester.pump(const Duration(milliseconds: 16));
        if (i > 6) expect(RawBackdropScope.debugFrame.blurs, 0, reason: '$i');
      }
    },
  );

  testWidgets('one picture is made in a frame at most', (tester) async {
    _size(tester);
    await tester.pumpWidget(
      _app([
        _light(),
        for (var i = 0; i < 5; i++)
          Positioned(
            left: 20,
            top: 20 + i * 100,
            width: 200,
            height: 60,
            child: _glass(sigma: 10 + i * 4, grouped: true),
          ),
      ]),
    );
    var made = RawBackdropScope.debugFrame.made;
    for (var i = 0; i < 12; i++) {
      await _frames(tester, 1);
      final now = RawBackdropScope.debugFrame.made;
      expect(now - made, lessThanOrEqualTo(1));
      made = now;
    }
    expect(RawBackdropScope.debugFrame.kept, 5);
  });

  testWidgets('what is drawn ahead gets its picture in its second frame', (
    tester,
  ) async {
    _size(tester);
    Widget page(List<Widget> children) => RawBackdropScope(
      color: const Color(0xFF102030),
      child: Stack(children: children),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RawDrawAhead(
          enabled: true,
          pieces: [
            (_) => page([
              _light(),
              Positioned(
                left: 20,
                top: 40,
                width: 200,
                height: 90,
                child: _glass(grouped: true),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 80,
                child: _glass(),
              ),
            ]),
          ],
          child: page([_light()]),
        ),
      ),
    );
    final made = RawBackdropScope.debugFrame.made;
    var drawn = 0;
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(RawBackdropBlur).evaluate().isEmpty) continue;
      drawn++;
      // The card's, and the bar's over it.
      expect(RawBackdropScope.debugFrame.made - made, (drawn - 1) * 2);
    }
    expect(drawn, 2);
  });

  testWidgets('glass over what can not be read blurs for itself', (
    tester,
  ) async {
    _size(tester);
    await tester.pumpWidget(
      _app([
        _light(),
        const Positioned(
          left: 0,
          top: 0,
          width: 400,
          height: 200,
          child: _Strange(),
        ),
        Positioned(
          left: 20,
          top: 150,
          width: 200,
          height: 100,
          child: _glass(grouped: true),
        ),
        Positioned(
          left: 20,
          top: 450,
          width: 200,
          height: 100,
          child: _glass(grouped: true),
        ),
      ]),
    );
    await _frames(tester, 5);
    // The strange layer may draw anywhere.
    expect(RawBackdropScope.debugFrame.alone, 2);
  });

  testWidgets('a background one can see through is left to the engine', (
    tester,
  ) async {
    _size(tester);
    await tester.pumpWidget(
      _app([_light(), _card(0)], color: const Color(0x80102030)),
    );
    expect(RawBackdropScope.debugFrame.kept, 0);
    expect(RawBackdropScope.debugFrame.blurs, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('off the web it is a backdrop filter in a clip', (tester) async {
    RawBackdropScope.debugShares = false;
    await tester.pumpWidget(
      _app([
        BackdropGroup(child: ListView(children: [_card(0), _card(1)])),
        Positioned(top: 0, width: 100, height: 40, child: _glass()),
      ]),
    );
    expect(find.byType(BackdropFilter), findsNWidgets(3));
    expect(
      tester.layers.whereType<BackdropFilterLayer>().map((l) => l.backdropKey),
      [isNotNull, isNotNull, isNull],
    );
    expect(find.byType(RawClipRRect), findsNWidgets(3));
  });

  test('every pane blurs with one program of the web engine', () {
    // For a sigma of 2.34 to 3.66 pixels it takes the same number of steps.
    for (final sigma in const <double>[6, 10, 13, 18, 22, 26, 30, 40, 52, 68]) {
      for (final fine in const <double>[1, 1.5, 2, 2.625, 3, 4, .117, .04]) {
        if (sigma * fine < 2.34 && fine >= 1) continue;
        final drawn = RawBackdropScope.debugBlurDrawn(sigma, fine);
        expect(drawn, inInclusiveRange(2.34, 3.66), reason: '$sigma at $fine');
      }
    }
  });

  group('looks as a backdrop filter', () {
    testWidgets('over a light', (tester) async {
      // Far from each other: a card doesn't see the one beside it, as one in a
      // BackdropGroup doesn't.
      await _looksTheSame(
        tester,
        () => [
          _light(),
          for (var i = 0; i < 3; i++)
            Positioned(
              left: 16,
              right: 16,
              top: 10 + i * 200,
              height: 98,
              child: _glass(grouped: true),
            ),
        ],
      );
    });

    testWidgets('a bar and the button beside it', (tester) async {
      // A bright square goes from the one under the other.
      for (final x in [150.0, 262.0]) {
        await _looksTheSame(tester, () => _barAndButton(x));
        expect(RawBackdropScope.debugFrame.blurs, 0);
      }
      await tester.pumpWidget(const SizedBox());
      for (final x in [150.0, 262.0]) {
        await tester.pumpWidget(_app(_barAndButton(x)));
        final cost = RawBackdropScope.debugFrame;
        expect((cost.blurs, cost.alone), (1, 0), reason: 'one for both');
      }
    });

    testWidgets('a bar over cards of one group', (tester) async {
      await _looksTheSame(
        tester,
        () => [
          _light(),
          BackdropGroup(
            child: Stack(
              children: [
                Positioned(
                  left: 16,
                  right: 16,
                  top: 20,
                  height: 160,
                  child: _glass(
                    grouped: true,
                    child: const Center(
                      child: SizedBox.square(
                        dimension: 60,
                        child: ColoredBox(color: Color(0xFFFFE040)),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 60,
                  height: 80,
                  child: _glass(sigma: 8),
                ),
              ],
            ),
          ),
        ],
      );
    });

    testWidgets('over a page of many colours', (tester) async {
      List<Widget> behind() => [
        _light(),
        for (var i = 0; i < 10; i++)
          Positioned(
            left: 10 + i * 9,
            top: i * 40,
            width: 230,
            height: 30,
            child: ColoredBox(color: Colors.primaries[i]),
          ),
        // A scroll bar at the window's edge.
        const Positioned(
          right: 0,
          top: 60,
          bottom: 0,
          width: 6,
          child: ColoredBox(color: Color(0xFF000000)),
        ),
      ];
      const bar = Rect.fromLTWH(0, 0, 400, 70);
      const pill = Rect.fromLTWH(-30, 240, 230, 120);
      const card = RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      );
      // The page blurred as a whole, and cut to the glass. A browser goes on
      // beyond the window with its last pixels.
      Widget cut(Rect at, ShapeBorder shape) => Positioned.fill(
        child: ClipPath(
          clipper: _At(at, shape),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.compose(
              outer: const ColorFilter.matrix(_vivid),
              inner: ui.ImageFilter.blur(
                sigmaX: 24,
                sigmaY: 24,
                tileMode: TileMode.clamp,
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFF102030)),
                ),
                ...behind(),
              ],
            ),
          ),
        ),
      );
      await _looksTheSame(
        tester,
        () => [
          ...behind(),
          Positioned.fromRect(rect: bar, child: _glass()),
          Positioned.fromRect(
            rect: pill,
            child: _glass(shape: const StadiumBorder()),
          ),
        ],
        reference: () => [
          ...behind(),
          cut(bar, card),
          cut(pill, const StadiumBorder()),
        ],
      );
    });

    testWidgets('over all that a page can do to what it shows', (tester) async {
      await _looksTheSame(
        tester,
        () => [
          _light(),
          Positioned(
            left: 20,
            top: 10,
            child: Opacity(
              opacity: .5,
              child: Container(width: 150, height: 90, color: Colors.white),
            ),
          ),
          Positioned(
            left: 200,
            top: 10,
            child: ClipPath(
              clipper: const ShapeBorderClipper(shape: StarBorder()),
              child: RepaintBoundary(
                child: Container(width: 150, height: 150, color: Colors.amber),
              ),
            ),
          ),
          Positioned(
            left: 60,
            top: 130,
            child: Transform.rotate(
              angle: .5,
              child: RepaintBoundary(
                child: Container(width: 150, height: 90, color: Colors.teal),
              ),
            ),
          ),
          Positioned(
            left: 200,
            top: 160,
            width: 180,
            height: 100,
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                colors: [Color(0xFF000000), Color(0x00000000)],
              ).createShader(r),
              blendMode: BlendMode.dstIn,
              child: const RepaintBoundary(
                child: ColoredBox(color: Colors.white),
              ),
            ),
          ),
          const Positioned(
            left: 10,
            top: 260,
            width: 180,
            height: 60,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(Colors.red, BlendMode.modulate),
              child: RepaintBoundary(child: ColoredBox(color: Colors.white)),
            ),
          ),
          Positioned(
            left: 220,
            top: 280,
            width: 120,
            height: 60,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: const RepaintBoundary(
                child: ColoredBox(color: Colors.black),
              ),
            ),
          ),
          Positioned.fill(
            top: 5,
            bottom: 230,
            left: 5,
            right: 5,
            child: _glass(sigma: 12),
          ),
        ],
      );
    });

    testWidgets('over other glass, and turned', (tester) async {
      await _looksTheSame(
        tester,
        () => [
          _light(),
          Positioned(
            left: 20,
            top: 40,
            width: 300,
            height: 200,
            child: _glass(
              grouped: true,
              child: const Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 120,
                  height: 80,
                  child: ColoredBox(color: Colors.white),
                ),
              ),
            ),
          ),
          Positioned(
            left: 100,
            top: 80,
            width: 220,
            height: 90,
            child: Transform.rotate(angle: .3, child: _glass(sigma: 16)),
          ),
        ],
      );
    });

    testWidgets('that gets thinner towards its foot', (tester) async {
      await _looksTheSame(
        tester,
        () => [
          _light(),
          for (var i = 0; i < 6; i++)
            Positioned(
              left: 20,
              top: 20 + i * 40,
              width: 360,
              height: 20,
              child: const ColoredBox(color: Colors.white),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 300,
            child: RawBackdropBlur(
              sigma: 11,
              mask: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF000000), Color(0x00000000)],
                stops: [.3, .8],
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Container(width: 100, height: 200, color: Colors.teal),
              ),
            ),
          ),
          // It is seen through other glass too.
          Positioned(
            left: 200,
            top: 100,
            width: 150,
            height: 150,
            child: _glass(sigma: 8),
          ),
        ],
      );
    });

    testWidgets('in a layer of its own, where it sees that layer alone', (
      tester,
    ) async {
      Widget lamp() => const DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFFFE080),
          shape: BoxShape.circle,
        ),
      );
      await _looksTheSame(
        tester,
        () => [
          _light(),
          // A button that is off: nothing is in its layer but the glass.
          Positioned(
            left: 20,
            top: 20,
            width: 200,
            height: 60,
            child: Opacity(
              opacity: .4,
              child: _glass(grouped: true, child: const Text('Off')),
            ),
          ),
          Positioned(
            left: 60,
            top: 120,
            width: 280,
            height: 200,
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color(0x40FF0000),
                BlendMode.srcATop,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(child: SizedBox.square(dimension: 40, child: lamp())),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: _glass(sigma: 8),
                  ),
                ],
              ),
            ),
          ),
          // Over both of them.
          Positioned(
            left: 100,
            top: 40,
            width: 60,
            height: 200,
            child: _glass(sigma: 0),
          ),
        ],
      );
    });

    testWidgets('that follows something', (tester) async {
      final link = LayerLink();
      await _looksTheSame(
        tester,
        () => [
          _light(),
          Positioned(
            left: 50,
            top: 60,
            child: CompositedTransformTarget(
              link: link,
              child: Container(width: 100, height: 40, color: Colors.white),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: CompositedTransformFollower(
              link: link,
              offset: const Offset(20, 20),
              child: SizedBox(width: 200, height: 120, child: _glass()),
            ),
          ),
        ],
      );
    });
  });

  testWidgets('a page that stops for a moment is not kept', (tester) async {
    _size(tester);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _app([
        ListView.builder(
          controller: scroll,
          itemCount: 40,
          itemBuilder: (context, i) => SizedBox(
            height: 40,
            child: ColoredBox(color: Colors.primaries[i % 18]),
          ),
        ),
        for (final (i, grouped) in [false, true].indexed)
          Positioned(
            left: 0,
            right: 0,
            top: 200.0 * i,
            height: 60,
            child: _glass(grouped: grouped),
          ),
      ]),
    );
    await _frames(tester, 20);
    await tester.pump(const Duration(seconds: 2));
    scroll.jumpTo(10);
    await tester.pump();
    final made = RawBackdropScope.debugFrame.made;
    for (var i = 0; i < 8; i++) {
      scroll.jumpTo(20 + 17.3 * i);
      // The scroll bar goes, a caret blinks.
      await _frames(tester, 20);
      await tester.pump(const Duration(milliseconds: 900));
    }
    expect(RawBackdropScope.debugFrame.made, made);
    // It rests for long: a caret costs no blur any more.
    await tester.pump(const Duration(seconds: 5));
    await _frames(tester, 6);
    final still = RawBackdropScope.debugFrame;
    expect((still.blurs, still.alone, still.kept), (0, 0, 2));
  });

  testWidgets('glass of one group sees nothing of the other', (tester) async {
    _size(tester);
    Widget page({required bool group}) {
      final both = Stack(
        children: [
          Positioned(
            left: 20,
            top: 200,
            width: 240,
            height: 60,
            child: _glass(
              grouped: true,
              child: const SizedBox.expand(
                child: ColoredBox(color: Color(0xFFFF0000)),
              ),
            ),
          ),
          Positioned(
            left: 220,
            top: 200,
            width: 60,
            height: 60,
            child: _glass(colors: null, grouped: true),
          ),
        ],
      );
      return _app([if (group) BackdropGroup(child: both) else both]);
    }

    // How red the second one is where it lies over the first.
    Future<int> red({required bool group}) async {
      await tester.pumpWidget(page(group: group));
      await _frames(tester, 2);
      final shot = await _picture(tester);
      return shot[(230 * 3 * _window.width.toInt() * 3 + 240 * 3) * 4];
    }

    final alone = await red(group: true), seen = await red(group: false);
    expect(seen, greaterThan(alone + 20));
  });

  testWidgets('it is cut steadily, whatever its outline', (tester) async {
    debugSteadyRounds = true;
    addTearDown(() => debugSteadyRounds = false);
    _size(tester);
    const box = Rect.fromLTWH(100, 100, 200, 100);
    final given = RRect.fromRectAndRadius(box, const Radius.circular(20));
    expect(steadyRound(given), isNot(given));
    for (final opacity in [1.0, .5]) {
      await tester.pumpWidget(
        _app([
          _light(),
          Positioned.fromRect(
            rect: box,
            child: _Fading(opacity: opacity),
          ),
        ]),
      );
      final layer = tester.layers.whereType<RawBackdropBlurLayer>().single;
      expect(layer.outline, given);
      final scene = _Cuts();
      layer.addToScene(scene);
      expect(scene.cuts, [steadyRound(given)], reason: '$opacity');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('it stays as it was at a page\'s end between two pixels', (
    tester,
  ) async {
    _size(tester);
    for (var end = 6.0; end < 7; end += .1) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        Padding(
          padding: EdgeInsets.only(bottom: end),
          child: _app([
            Row(
              children: [
                for (var i = 0; i < 200; i++)
                  Expanded(
                    child: ColoredBox(
                      color: Color(i.isEven ? 0xFFFFE040 : 0xFF2040FF),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
            Positioned(
              left: 100,
              right: 100,
              bottom: -20,
              height: 100,
              child: _glass(sigma: 2, colors: null, grouped: true),
            ),
          ]),
        ),
      );
      // The last line of pixels that the page has a part of.
      Future<Uint8List> line() async {
        final width = (_window.width * 3).round(),
            top = ((_window.height - end) * 3 - .001).floor();
        return Uint8List.sublistView(
          await _picture(tester),
          (top * width + 330) * 4,
          (top * width + 870) * 4,
        );
      }

      final fresh = await line();
      expect(RawBackdropScope.debugFrame.kept, 0);
      await _frames(tester, 6);
      expect(RawBackdropScope.debugFrame.kept, 1);
      expect(_apart(await line(), fresh).$2, lessThan(1), reason: '$end');
    }
  });

  testWidgets('glass may change to a shape of another kind', (tester) async {
    _size(tester);
    const corners = BorderRadius.all(Radius.circular(20));
    const shapes = <ShapeBorder>[
      RoundedRectangleBorder(borderRadius: corners),
      ContinuousRectangleBorder(borderRadius: corners),
      RoundedRectangleBorder(),
      ContinuousRectangleBorder(borderRadius: corners),
      RoundedRectangleBorder(borderRadius: corners),
      RoundedRectangleBorder(),
    ];
    for (final shape in shapes) {
      await tester.pumpWidget(
        _app([
          _light(),
          Center(
            child: SizedBox.square(dimension: 100, child: _glass(shape: shape)),
          ),
        ]),
      );
      expect(tester.takeException(), isNull, reason: '$shape');
      expect(RawBackdropScope.debugFrame.alone, 0);
    }
  });

  testWidgets('what lies on the glass fades with it', (tester) async {
    _size(tester);
    Uint8List? half;
    for (final shares in [false, true]) {
      RawBackdropScope.debugShares = shares;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _app([
          _light(),
          const Positioned(
            left: 100,
            top: 100,
            width: 200,
            height: 100,
            child: _Fading(),
          ),
        ]),
      );
      final picture = await _picture(tester);
      if (half == null) {
        half = picture;
      } else {
        expect(_apart(picture, half).$1, lessThan(.001));
      }
    }
  });

  testWidgets('glass that fades behind other glass is seen to fade', (
    tester,
  ) async {
    _size(tester);
    final shown = ValueNotifier<double>(1);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      _app([
        _light(),
        Positioned.fill(
          child: RawBackdropSurface(
            child: ValueListenableBuilder(
              valueListenable: shown,
              builder: (context, value, _) =>
                  _Fading(opacity: value, bare: true),
            ),
          ),
        ),
        Positioned(
          left: 50,
          top: 50,
          width: 200,
          height: 100,
          child: _glass(grouped: true),
        ),
      ]),
    );
    await _frames(tester, 6);
    expect(RawBackdropScope.debugFrame.kept, 2);
    for (final value in [.8, .6, .4]) {
      shown.value = value;
      await tester.pump(const Duration(milliseconds: 16));
      expect(RawBackdropScope.debugFrame.blurs, 1);
    }
  });

  testWidgets('glass in a page that is gone leaves nothing behind', (
    tester,
  ) async {
    _size(tester);
    final alive = <Object>{};
    void listen(ObjectEvent event) {
      final object = event.object;
      if (object is! ui.Picture && object is! ui.Image) return;
      event is ObjectCreated ? alive.add(object) : alive.remove(object);
    }

    FlutterMemoryAllocations.instance.addListener(listen);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(listen));
    await tester.pumpWidget(_app([_light(), list()]));
    await _frames(tester, 6);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump(const Duration(seconds: 1));
    expect(alive.whereType<ui.Image>(), isNotEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(alive, isEmpty);
  });
}

class _At extends CustomClipper<Path> {
  const _At(this.at, this.shape);

  final Rect at;
  final ShapeBorder shape;

  @override
  Path getClip(Size size) => shape.getOuterPath(at);

  @override
  bool shouldReclip(_At old) => old.at != at || old.shape != shape;
}

// A layer nobody knows.
class _Strange extends LeafRenderObjectWidget {
  const _Strange();

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderStrange();
}

class _RenderStrange extends RenderBox {
  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.addLayer(_StrangeLayer());
}

class _StrangeLayer extends ContainerLayer {}

// Glass a render object paints itself, half come in.
// Writes down the round boxes that a scene cuts.
class _Cuts extends Fake implements ui.SceneBuilder {
  final cuts = <RRect>[];

  @override
  ui.ClipRRectEngineLayer pushClipRRect(
    RRect rrect, {
    Clip clipBehavior = Clip.antiAlias,
    ui.ClipRRectEngineLayer? oldLayer,
  }) {
    cuts.add(rrect);
    return _CutLayer();
  }

  @override
  ui.OffsetEngineLayer pushOffset(
    double dx,
    double dy, {
    ui.OffsetEngineLayer? oldLayer,
  }) => _MovedLayer();

  @override
  ui.OpacityEngineLayer pushOpacity(
    int alpha, {
    Offset? offset = Offset.zero,
    ui.OpacityEngineLayer? oldLayer,
  }) => _FadedLayer();

  @override
  void pop() {}

  @override
  void addPicture(
    Offset offset,
    ui.Picture picture, {
    bool isComplexHint = false,
    bool willChangeHint = false,
  }) {}
}

class _CutLayer extends Fake implements ui.ClipRRectEngineLayer {
  @override
  void dispose() {}
}

class _MovedLayer extends Fake implements ui.OffsetEngineLayer {
  @override
  void dispose() {}
}

class _FadedLayer extends Fake implements ui.OpacityEngineLayer {
  @override
  void dispose() {}
}

class _Fading extends LeafRenderObjectWidget {
  const _Fading({this.opacity = .5, this.bare = false});

  final double opacity;
  final bool bare;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFading(opacity, bare: bare);

  @override
  void updateRenderObject(BuildContext context, _RenderFading renderObject) =>
      renderObject
        ..opacity = opacity
        ..markNeedsPaint();
}

class _RenderFading extends RenderBox {
  _RenderFading(this.opacity, {required this.bare});

  double opacity;
  final bool bare;
  final _layer = LayerHandle<RawBackdropBlurLayer>();

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    context.pushLayer(
      (_layer.layer ??= RawBackdropBlurLayer())
        ..outline = RRect.fromRectAndRadius(
          offset & size,
          const Radius.circular(20),
        )
        ..sigma = 16
        ..grouped = true
        ..opacity = opacity,
      (context, offset) {
        if (bare) return;
        context.canvas.drawRect(
          offset & size / 2,
          Paint()..color = const Color(0xFFFFFFFF),
        );
      },
      offset,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}
