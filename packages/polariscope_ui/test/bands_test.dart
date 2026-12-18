import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/resting.dart';
import 'package:polariscope_ui/src/material/selection.dart';
import 'package:polariscope_ui/src/material/stress.dart';
import 'package:polariscope_ui/src/material/surface.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

RenderPolariscopeSurface _surface(WidgetTester tester, Finder of) => tester
    .renderObjectList<RenderPolariscopeSurface>(
      find.descendant(of: of, matching: find.byType(PolariscopeSurface)),
    )
    .first;

/// The strength, and the number the piece was cast with.
double _strength(RenderPolariscopeSurface s) => s.debugUniforms[96];
double _number(RenderPolariscopeSurface s) => s.debugUniforms[105];

Widget _app(Widget child, {PolariscopeEffects? effects, bool still = false}) =>
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQueryData.fromView(View.of(context))
            .copyWith(disableAnimations: still),
        child: PolariscopeApp(
          theme: PolariscopeThemeData.day(
            effects: effects ?? PolariscopeEffects.standard,
          ),
          home: child,
        ),
      ),
    );

void main() {
  test('the presets set the bands, and plain has none', () {
    expect(
      PolariscopeEffects.vivid.bands,
      PolariscopeBands.rich.copyWith(drift: 1),
    );
    expect(PolariscopeEffects.standard.bands, const PolariscopeBands());
    expect(PolariscopeEffects.quiet.bands, PolariscopeBands.calm);
    expect(PolariscopeEffects.plain.bands.strength, 0);
  });

  test('settings lerp, copy and compare', () {
    const a = PolariscopeBands();
    final b = a.copyWith(strength: 0.1, cover: 0.2, width: 2, colors: 2);
    expect(b.shift, a.shift);
    expect(b == a, isFalse);
    expect(a.copyWith(), a);
    expect(PolariscopeBands.lerp(a, b, 0), a);
    expect(PolariscopeBands.lerp(a, b, 1), b);
    expect(PolariscopeBands.lerp(a, b, 0.5).width, closeTo(1.5, 1e-9));
  });

  test('the palettes\' own inks stand on the bands at full strength', () {
    for (final c in const [
      PolariscopeColors.day(),
      PolariscopeColors.night(),
    ]) {
      expect(bandCapOf(c), closeTo(1, 0.06));
      for (final ink in [c.ink, c.inkSoft, c.info, c.success, c.warning]) {
        for (final ground in [c.stage, c.plate, c.raised]) {
          expect(_contrast(ink, ground), greaterThanOrEqualTo(4.5));
        }
      }
    }
  });

  test('a fainter reading ink takes strength from the bands', () {
    const c = PolariscopeColors.day();
    final faint = c.copyWith(inkSoft: const Color(0xFF6B7480));
    expect(bandCapOf(faint), lessThan(0.5));
    expect(bandCapOf(faint), greaterThanOrEqualTo(0));
  });

  testWidgets('a card takes settings of its own, over the theme\'s', (
    tester,
  ) async {
    const hero = Key('hero');
    const calm = Key('calm');
    const own = Key('own');
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            PolariscopeCard(
              key: hero,
              bands: PolariscopeBands.rich,
              child: SizedBox(width: 300, height: 120),
            ),
            PolariscopeCard(
              key: calm,
              bands: PolariscopeBands.none,
              child: SizedBox(width: 300, height: 120),
            ),
            PolariscopeCard(key: own, child: SizedBox(width: 300, height: 120)),
          ],
        ),
      ),
    );
    final h = _surface(tester, find.byKey(hero));
    final o = _surface(tester, find.byKey(own));
    expect(_strength(h), greaterThan(_strength(o)));
    expect(_strength(o), closeTo(0.55, 1e-6));
    expect(_strength(_surface(tester, find.byKey(calm))), 0);
    // Two cards of one size are not alike.
    expect(_number(h), isNot(_number(o)));
  });

  testWidgets('a theme round one part of an app sets the bands there only', (
    tester,
  ) async {
    const inside = Key('inside');
    const outside = Key('outside');
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            Builder(
              builder: (context) {
                final theme = PolariscopeTheme.of(context);
                return PolariscopeTheme(
                  data: theme.copyWith(
                    effects: theme.effects.copyWith(
                      bands: PolariscopeBands.calm,
                    ),
                  ),
                  child: const PolariscopeCard(
                    key: inside,
                    child: SizedBox(width: 300, height: 120),
                  ),
                );
              },
            ),
            const PolariscopeCard(
              key: outside,
              child: SizedBox(width: 300, height: 120),
            ),
          ],
        ),
      ),
    );
    expect(_strength(_surface(tester, find.byKey(inside))), closeTo(0.4, 1e-6));
    expect(
      _strength(_surface(tester, find.byKey(outside))),
      closeTo(0.55, 1e-6),
    );
  });

  testWidgets('a piece keeps its flow as the page scrolls and is built again', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget page(String word) => _app(
      ListView(
        controller: scroll,
        children: [
          const SizedBox(height: 200),
          PolariscopeCard(child: SizedBox(height: 160, child: Text(word))),
          const SizedBox(height: 2000),
        ],
      ),
    );
    await tester.pumpWidget(page('one'));
    final card = find.byType(PolariscopeCard);
    final was = _number(_surface(tester, card));
    scroll.jumpTo(60);
    await tester.pump();
    expect(_number(_surface(tester, card)), was);
    await tester.pumpWidget(page('two'));
    await tester.pump();
    expect(_number(_surface(tester, card)), was);
  });

  for (final still in [false, true]) {
    testWidgets(
      'the bands ${still ? 'never move under Reduce Motion' : 'follow the pointer and come to rest'}',
      (tester) async {
        await tester.pumpWidget(
          _app(
            const Align(
              alignment: Alignment.topLeft,
              child: PolariscopeCard(child: SizedBox(width: 300, height: 160)),
            ),
            still: still,
          ),
        );
        await tester.pumpAndSettle();
        final s = _surface(tester, find.byType(PolariscopeCard));
        final was = s.debugUniforms[98];
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: const Offset(790, 590));
        await mouse.moveTo(const Offset(700, 590));
        await tester.pump();
        await tester.pumpAndSettle();
        expect(s.debugUniforms[98] == was, still);
        expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      },
    );
  }

  testWidgets('an app that goes while its bands move leaves nothing behind', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const PolariscopeCard(child: SizedBox(width: 300, height: 160))),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(10, 10));
    await mouse.moveTo(const Offset(700, 500));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a segmented control stretched by its parent keeps its ink under '
      'its label', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: SizedBox(
            width: 480,
            child: PolariscopeSegmentedButton<int>(
              options: const [
                PolariscopeToggleOption(value: 1, label: 'Day'),
                PolariscopeToggleOption(value: 2, label: 'Week'),
              ],
              value: 2,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final ink = tester.getRect(find.byType(SelectionPrint));
    expect(
      (ink.center - tester.getCenter(find.text('Week'))).distance,
      lessThan(2),
    );
  });

  test('words feel a press by how near it is, and never a hover', () {
    const box = Rect.fromLTWH(0, 0, 100, 20);
    double at(Offset p, double force) =>
        PolariscopeLoad(p, force, 14).pressUnder(box);
    expect(at(box.center, kPolariscopePress), 1);
    expect(at(const Offset(50, 40), kPolariscopePress), 1);
    expect(
      at(const Offset(50, 70), kPolariscopePress),
      inExclusiveRange(0.05, 0.95),
    );
    expect(at(const Offset(50, 120), kPolariscopePress), 0);
    expect(at(box.center, kPolariscopeHover), 0);
  });

  testWidgets('a press in one row relieves the words beside it, and none of '
      'the words far off', (tester) async {
    await tester.pumpWidget(
      _app(
        PolariscopeCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final w in const ['One', 'Two', 'Three', 'Four', 'Five'])
                PolariscopeListTile(title: Text(w), onTap: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double under(String w) => tester
        .renderObjectList<RenderBox>(
          find.ancestor(
            of: find.text(w),
            matching: find.byWidgetPredicate((_) => true),
          ),
        )
        .whereType<OnPlastic>()
        .first
        .pressUnder;
    expect(under('One'), 0);
    final press = await tester.startGesture(
      tester.getRect(find.text('One')).bottomCenter + const Offset(0, 6),
    );
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(under('One'), greaterThan(0.9));
    expect(under('Five'), 0);
    await press.up();
    await tester.pumpAndSettle();
    expect(under('One'), 0);
  });

  test('a lone item is as present under a press as under a hover', () {
    final stress = PolariscopeStress(vsync: const TestVSync());
    addTearDown(stress.dispose);
    stress
      ..reduceMotion = true
      ..press(1, Offset.zero, force: kPolariscopeHover, core: 14);
    expect(stress.presence, 1);
    stress
      ..reduceMotion = false
      ..press(1, Offset.zero, force: kPolariscopePress, core: 14);
    expect(stress.presence, 1);
  });

  testWidgets('a filled key keeps to its words\' side of the light, for any '
      'dye', (tester) async {
    for (final colour in const [
      Color(0xFF2FB38A),
      Color(0xFF3374D4),
      Color(0xFFFFA826),
      Color(0xFFC2185B),
    ]) {
      final theme = PolariscopeThemeData.day(dye: PolariscopeDye(colour));
      await tester.pumpWidget(
        PolariscopeApp(
          brightness: Brightness.light,
          theme: theme,
          home: Center(
            child: PolariscopeButton.primary(
              onPressed: () {},
              child: const Text('Save'),
            ),
          ),
        ),
      );
      final kept = _surface(
        tester,
        find.byType(PolariscopeButton),
      ).debugUniforms[94];
      final words = theme.colors.onKey.computeLuminance();
      final floor = kept > 1.5;
      expect(floor, words < theme.colors.key.computeLuminance());
      final least = floor ? kept - 2 : kept;
      expect(
        floor
            ? (least + 0.05) / (words + 0.05)
            : (words + 0.05) / (least + 0.05),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('the number of a pressed calendar day is relieved, on a card '
      'or on the page', (tester) async {
    for (final carded in [false, true]) {
      final month = PolariscopeCalendar(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        currentDate: DateTime(2026, 11, 3),
        selectedDate: DateTime(2026, 11, 18),
        onDateChanged: (_) {},
      );
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              width: 360,
              child: carded ? PolariscopeCard(child: month) : month,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final number = tester
          .renderObjectList<RenderBox>(
            find.ancestor(
              of: find.text('11'),
              matching: find.byWidgetPredicate((_) => true),
            ),
          )
          .whereType<OnPlastic>()
          .first;
      expect(number.pressUnder, 0);
      final press = await tester.startGesture(
        tester.getCenter(find.text('11')),
      );
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(number.pressUnder, greaterThan(0.9), reason: 'carded $carded');
      await press.cancel();
      await tester.pumpAndSettle();
    }
  });

  group('bands that drift', () {
    const card = Key('card');

    PolariscopeEffects drifting(double speed) => PolariscopeEffects.standard
        .copyWith(bands: PolariscopeBands(drift: speed));

    List<double> angles(WidgetTester tester, [Key key = card]) =>
        _surface(tester, find.byKey(key)).debugUniforms.sublist(44, 48);

    double apart(List<double> a, List<double> b) =>
        [for (var i = 0; i < 4; i++) (a[i] - b[i]).abs()].reduce(math.max);

    // Whether a frame is asked for as time passes with nobody touching it.
    Future<bool> asksForFrames(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.binding.delayed(const Duration(milliseconds: 50));
        if (tester.binding.hasScheduledFrame) return true;
      }
      return false;
    }

    Widget one({double speed = 1, bool still = false}) => _app(
      const Center(
        child: PolariscopeCard(
          key: card,
          child: SizedBox(width: 300, height: 120),
        ),
      ),
      effects: drifting(speed),
      still: still,
    );

    testWidgets('wander slowly, and a test still settles', (tester) async {
      await tester.pumpWidget(one());
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      var last = angles(tester);
      final first = last;
      var far = 0.0;
      for (var i = 0; i < 400; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        final now = angles(tester);
        expect(apart(last, now), lessThan(0.04));
        far = math.max(far, apart(first, now));
        last = now;
      }
      expect(far, greaterThan(1));
    });

    testWidgets('never jump as their speed changes', (tester) async {
      await tester.pumpWidget(one());
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      var last = angles(tester);
      for (final speed in [0.0, 2.0, 0.0, 0.5]) {
        await tester.pumpWidget(one(speed: speed));
        expect(apart(last, angles(tester)), lessThan(0.15));
        // A long time passes in one step: a tab that was away.
        await tester.pump(const Duration(seconds: 20));
        final now = angles(tester);
        expect(apart(last, now), lessThan(0.3));
        if (speed == 0) expect(await asksForFrames(tester), isFalse);
        last = now;
      }
    });

    testWidgets('are still at 0, and under Reduce Motion', (tester) async {
      await tester.pumpWidget(one(speed: 0));
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isFalse);
      expect(angles(tester), everyElement(0));
      await tester.pumpWidget(one(still: true));
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isFalse);
      expect(angles(tester), everyElement(0));
      await tester.pumpWidget(one());
      expect(await asksForFrames(tester), isTrue);
    });

    testWidgets('cost no frame where nobody sees them', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      final ticking = ValueNotifier<bool>(true);
      addTearDown(ticking.dispose);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        PolariscopeApp(
          navigatorKey: navigator,
          effects: drifting(1),
          home: ValueListenableBuilder<bool>(
            valueListenable: ticking,
            builder: (context, on, child) =>
                TickerMode(enabled: on, child: child!),
            child: SingleChildScrollView(
              controller: scroll,
              child: const Column(
                children: [
                  PolariscopeCard(child: SizedBox(width: 300, height: 120)),
                  SizedBox(height: 3000),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isTrue);

      // Scrolled away, and back.
      scroll.jumpTo(1500);
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isFalse);
      scroll.jumpTo(0);
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isTrue);

      // Tickers off, and on.
      ticking.value = false;
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isFalse);
      ticking.value = true;
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isTrue);

      // Under another page.
      navigator.currentState!.push(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFFFFFFF)),
        ),
      );
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isFalse);
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isTrue);

      // In the background.
      await tester.pumpAndSettle();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(await asksForFrames(tester), isFalse);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isTrue);
    });

    testWidgets('leave what is read closely still', (tester) async {
      const list = Key('list');
      await tester.pumpWidget(
        _app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeCard(
                key: card,
                child: SizedBox(
                  width: 200,
                  height: 120,
                  child: Calm(child: SizedBox()),
                ),
              ),
              PolariscopeCard(
                key: list,
                child: SizedBox(width: 200, height: 580),
              ),
            ],
          ),
          effects: drifting(1),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(await asksForFrames(tester), isFalse);
      expect(angles(tester), everyElement(0));
      expect(angles(tester, list), everyElement(0));
    });
  });
}
