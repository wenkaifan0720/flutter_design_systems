import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui/src/light/surface.dart';
import 'package:ui_core/ui_core.dart';

const _flare = AuroraFlare(height: 19);
const _grey = AuroraFace(fill: Color(0xFF262626));
const _lit = AuroraFace(fill: Color(0xFF1D1D1D), flare: _flare);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    AuroraEffects effects = AuroraEffects.full,
    RawMotionMode motion = RawMotionMode.full,
    bool light = false,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RawMotionScope(
        mode: motion,
        child: AuroraTheme(
          data: light
              ? AuroraThemeData.light(effects: effects)
              : AuroraThemeData.dark(effects: effects),
          child: ColoredBox(
            color: AuroraColors.dark.ground,
            child: Center(child: RepaintBoundary(child: child)),
          ),
        ),
      ),
    ),
  );

  RenderAuroraSurface surface(WidgetTester tester) =>
      tester.renderObject(find.byType(AuroraSurface));

  Future<ByteData> pixels(WidgetTester tester) async {
    final boundary = tester.renderObject(
      find
          .ancestor(
            of: find.byType(AuroraSurface).first,
            matching: find.byType(RepaintBoundary),
          )
          .first,
    ) as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!;
    }))!;
  }

  double chroma(ByteData data) {
    var most = 0;
    for (var i = 0; i < data.lengthInBytes; i += 4) {
      final r = data.getUint8(i);
      final g = data.getUint8(i + 1);
      final b = data.getUint8(i + 2);
      final high = r > g ? (r > b ? r : b) : (g > b ? g : b);
      final low = r < g ? (r < b ? r : b) : (g < b ? g : b);
      if (high - low > most) most = high - low;
    }
    return most.toDouble();
  }

  setUp(() async {
    // The program loads outside the tests' clock.
    await TestWidgetsFlutterBinding.instance.runAsync(AuroraProgram.load);
  });

  testWidgets('a grey piece draws no light and asks for no frame', (
    tester,
  ) async {
    await pump(
      tester,
      const AuroraSurface(face: _grey, child: SizedBox(width: 90, height: 38)),
    );
    expect(surface(tester).alwaysNeedsCompositing, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(chroma(await pixels(tester)), 0);
  });

  testWidgets('a lit piece shows colours and is at rest', (tester) async {
    await pump(
      tester,
      const AuroraSurface(face: _lit, child: SizedBox(width: 90, height: 38)),
    );
    expect(surface(tester).alwaysNeedsCompositing, isTrue);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(chroma(await pixels(tester)), greaterThan(80));
  });

  testWidgets('plain takes every colour away', (tester) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        states: {WidgetState.hovered},
        child: SizedBox(width: 90, height: 38),
      ),
      effects: AuroraEffects.plain,
    );
    await tester.pumpAndSettle();
    expect(surface(tester).alwaysNeedsCompositing, isFalse);
    expect(chroma(await pixels(tester)), 0);
  });

  testWidgets('the nearest effects win over the theme', (tester) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        effects: AuroraEffects.full,
        child: SizedBox(width: 90, height: 38),
      ),
      effects: AuroraEffects.plain,
    );
    expect(chroma(await pixels(tester)), greaterThan(80));
  });

  testWidgets('light stays inside the outline', (tester) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        busy: true,
        child: SizedBox(width: 90, height: 38),
      ),
      motion: RawMotionMode.reduced,
    );
    await tester.pumpAndSettle();
    final data = await pixels(tester);
    for (final (x, y) in [(0, 0), (89, 0), (0, 37), (89, 37), (2, 35)]) {
      expect(data.getUint8((y * 90 + x) * 4 + 3), 0, reason: '$x, $y');
    }
  });

  testWidgets('light that moves paints nothing else again', (tester) async {
    var painted = 0;
    Widget build(Set<WidgetState> states) => AuroraTouch(
      child: AuroraSurface(
        face: _lit,
        states: states,
        child: CustomPaint(
          painter: _Counter(() => painted++),
          size: const Size(90, 38),
        ),
      ),
    );
    await pump(tester, build(const {}));
    painted = 0;
    await pump(tester, build(const {WidgetState.hovered}));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(painted, 0);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a running piece drifts fifteen times a second at most', (
    tester,
  ) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        running: true,
        child: SizedBox(width: 90, height: 38),
      ),
    );
    await tester.pumpAndSettle();
    expect(await framesInASecond(tester), inInclusiveRange(12, 15));

    // None under Reduce Motion.
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        running: true,
        child: SizedBox(width: 90, height: 38),
      ),
      motion: RawMotionMode.reduced,
    );
    await tester.pumpAndSettle();
    await tester.binding.delayed(const Duration(milliseconds: 200));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  Widget moving({required bool busy}) => AuroraSurface(
    face: _lit,
    running: !busy,
    busy: busy,
    child: const SizedBox(width: 90, height: 38),
  );

  for (final (name, piece) in [
    ('a running piece', moving(busy: false)),
    ('a busy piece', moving(busy: true)),
    (
      'an endless bar',
      const SizedBox(width: 90, child: AuroraProgressBar(value: null)),
    ),
  ]) {
    testWidgets('$name stands still while it is scrolled away', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pump(
        tester,
        SizedBox(
          height: 300,
          child: SingleChildScrollView(
            controller: scroll,
            child: Column(children: [piece, const SizedBox(height: 900)]),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), greaterThan(10));
      scroll.jumpTo(400);
      await tester.pump();
      // It sees within a second that it is out of sight.
      await framesInASecond(tester);
      expect(await framesInASecond(tester), 0);
      scroll.jumpTo(0);
      await tester.pump();
      expect(await framesInASecond(tester), greaterThan(10));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('$name stands still under a dialog and a page', (tester) async {
      final inner = GlobalKey<NavigatorState>();
      // A navigator inside a page hears of what covers that page.
      await tester.pumpWidget(
        AuroraApp(
          home: Navigator(
            key: inner,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => Center(child: piece),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), greaterThan(10));
      final context = tester.element(find.byWidget(piece));
      unawaited(
        showAuroraDialog<void>(
          context: context,
          builder: (_) => const AuroraDialog(title: Text('Delete?')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), 0);
      Navigator.of(context, rootNavigator: true).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), greaterThan(10));
      inner.currentState!.push(
        AuroraPageRoute<void>(builder: (_) => const SizedBox.expand()),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), 0);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a new theme changes a piece together with its words', (
    tester,
  ) async {
    Widget box(Color fill) => AuroraSurface(
      face: AuroraFace(fill: fill),
      child: const SizedBox(width: 90, height: 38),
    );
    Future<int> middle() async =>
        (await pixels(tester)).getUint8((19 * 90 + 45) * 4);
    await pump(tester, box(const Color(0xFF262626)));
    expect(await middle(), 0x26);
    await pump(tester, box(const Color(0xFFFFFFFF)), light: true);
    await tester.pump();
    expect(await middle(), 0xFF);
    // Under one theme it moves there.
    await pump(tester, box(const Color(0xFF808080)), light: true);
    await tester.pump(const Duration(milliseconds: 16));
    expect(await middle(), greaterThan(0x80));
  });

  testWidgets('what is wrong stays red without light', (tester) async {
    await pump(
      tester,
      const AuroraCheckbox(value: false, onChanged: _nothing, isError: true),
      effects: AuroraEffects.plain,
    );
    await tester.pumpAndSettle();
    final face = tester.widget<AuroraSurface>(find.byType(AuroraSurface)).face;
    expect(face.edge, AuroraColors.dark.danger);
    expect(chroma(await pixels(tester)), greaterThan(0));
  });
}

/// How many frames are asked for in one second in which nothing is touched.
Future<int> framesInASecond(WidgetTester tester) async {
  var frames = 0;
  for (var i = 0; i < 100; i++) {
    await tester.binding.delayed(const Duration(milliseconds: 10));
    if (SchedulerBinding.instance.hasScheduledFrame) {
      frames++;
      await tester.pump();
    }
  }
  return frames;
}

void _nothing(bool? value) {}

class _Counter extends CustomPainter {
  _Counter(this.painted);

  final VoidCallback painted;

  @override
  void paint(Canvas canvas, Size size) => painted();

  @override
  bool shouldRepaint(_Counter old) => false;
}
