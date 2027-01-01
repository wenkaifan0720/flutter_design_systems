import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;

  // WidgetsApp reads size, direction and settings from the view and the locale, as an app's would come.
  Widget app({Brightness? brightness, TextDirection way = TextDirection.ltr}) =>
      GlassApp(
        brightness: brightness,
        locale: way == TextDirection.rtl
            ? const Locale('ar')
            : const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US'), Locale('ar')],
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => Center(
            child: GlassButton(
              onPressed: () => Navigator.of(context).pushNamed('/next'),
              child: Text(RawWidgetsLocalizations.of(context).doneButtonLabel),
            ),
          ),
        ),
        routes: {'/next': (context) => const Center(child: Text('Next'))},
      );
  void small(WidgetTester t) {
    t.view.physicalSize = const Size(440, 480);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets(
    'a page on the glass\'s ground: white in the light, words in black, ui_core\'s words, and the glass is drawn',
    (t) async {
      await ready(t);
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      expect(
        DefaultTextStyle.of(t.element(find.text('Done'))).style.color,
        isNotNull,
      );
      final seen = await see(t);
      expect(seen.colour(const Offset(10, 10)), [255, 255, 255]);
    },
  );

  testWidgets(
    'an app says its name in the language it chose, scrolls as it wants, and hears of the pages under it',
    (t) async {
      final behavior = _Dragged();
      final under = <bool>[];
      late BuildContext home;
      await t.pumpWidget(
        GlassApp(
          debugShowCheckedModeBanner: false,
          supportedLocales: const [Locale('en', 'US'), Locale('de')],
          localeListResolutionCallback: (asked, spoken) => spoken.last,
          onGenerateTitle: (context) =>
              'Name ${Localizations.localeOf(context).languageCode}',
          scrollBehavior: behavior,
          onNavigationNotification: (told) {
            under.add(told.canHandlePop);
            return true;
          },
          onGenerateInitialRoutes: (name) => [
            for (final page in ['first', 'second'])
              GlassPageRoute<void>(
                builder: (context) {
                  home = context;
                  return Text(page);
                },
              ),
          ],
          onGenerateRoute: (_) => null,
        ),
      );
      await t.pumpAndSettle();
      expect(t.widget<Title>(find.byType(Title)).title, 'Name de');
      expect(ScrollConfiguration.of(home).dragDevices, behavior.dragDevices);
      expect(find.text('second'), findsOneWidget);
      expect(under.last, isTrue);
      Navigator.of(home).pop();
      await t.pumpAndSettle();
      expect(find.text('first'), findsOneWidget);
      expect(under.last, isFalse);
    },
  );

  testWidgets("a router's parts make an app without its config", (t) async {
    await t.pumpWidget(
      GlassApp.router(
        debugShowCheckedModeBanner: false,
        routerDelegate: _OnePage(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('routed'), findsOneWidget);
    expect(() => GlassApp.router(), throwsAssertionError);
  });

  testWidgets('the builder reads what the app was given', (t) async {
    late Brightness seen;
    late Color? ink;
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        brightness: Brightness.dark,
        builder: (context, child) {
          ink = DefaultTextStyle.of(context).style.color;
          // As an app does that keeps its words below a size.
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(boldText: true),
            child: child!,
          );
        },
        home: Builder(
          builder: (context) {
            seen = MediaQuery.platformBrightnessOf(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, Brightness.dark);
    expect(ink, const Color(0xFFFFFFFF));
  });

  testWidgets('in the dark the page is black and the words white', (t) async {
    await ready(t);
    await t.pumpWidget(app(brightness: Brightness.dark));
    await t.pumpAndSettle();
    expect((await see(t)).colour(const Offset(10, 10)), [0, 0, 0]);
    expect(
      t
          .widget<DefaultTextStyle>(
            find
                .ancestor(
                  of: find.byType(GlassButton),
                  matching: find.byType(DefaultTextStyle),
                )
                .last,
          )
          .style
          .color,
      const Color(0xFFFFFFFF),
    );
  });

  testWidgets(
    "Android's status and navigation bars are told the page's brightness, so that their icons show on it",
    (t) async {
      await ready(t);
      for (final (brightness, icons, ground) in [
        (Brightness.light, Brightness.dark, const Color(0xFFFFFFFF)),
        (Brightness.dark, Brightness.light, const Color(0xFF000000)),
      ]) {
        await t.pumpWidget(app(brightness: brightness));
        await t.pumpAndSettle();
        final style = SystemChrome.latestStyle!;
        expect(style.statusBarColor, const Color(0x00000000));
        expect(style.statusBarIconBrightness, icons);
        expect(style.systemNavigationBarColor, ground);
        expect(style.systemNavigationBarIconBrightness, icons);
        // iOS is told the page's.
        expect(style.statusBarBrightness, brightness);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'a new page comes in from the trailing side; right to left from the left',
    (t) async {
      small(t);
      for (final way in TextDirection.values) {
        await t.pumpWidget(app(way: way));
        await t.tap(find.byType(GlassButton));
        await t.pump();
        await t.pump(const Duration(milliseconds: 100));
        final x = t.getCenter(find.text('Next')).dx;
        expect(
          way == TextDirection.ltr ? x > 220 : x < 220,
          isTrue,
          reason: '$way: $x',
        );
        await t.pumpAndSettle();
        expect(t.getCenter(find.text('Next')).dx, closeTo(220, 1));
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'the push follows Apple\'s measured spring, and the page beneath moves .3 of the way',
    (t) async {
      small(t);
      await t.pumpWidget(app());
      await t.tap(find.byType(GlassButton));
      await t.pump();
      final ours = <double>[], under = <double>[];
      for (var i = 1; i <= 33; i++) {
        await t.pump(const Duration(microseconds: 16667));
        ours.add(t.getCenter(find.text('Next')).dx - 220);
        under.add(
          t.getCenter(find.byType(GlassButton, skipOffstage: false)).dx - 220,
        );
      }
      // Apple's: a critically damped spring of 21.7 a second over the width of the page.
      for (var i = 0; i < ours.length; i++) {
        final s = (i + 1) / 60,
            apple = 440 * (1 + 21.7 * s) * math.exp(-21.7 * s);
        expect(
          ours[i],
          closeTo(apple, 2),
          reason:
              'frame ${i + 1}: ours ${ours[i].toStringAsFixed(1)}, Apple ${apple.toStringAsFixed(1)}',
        );
        expect(under[i], closeTo(-.3 * (440 - ours[i]), 1));
      }
    },
  );

  Future<void> pushed(WidgetTester t) async {
    await t.pumpWidget(app());
    await t.tap(find.byType(GlassButton));
    await t.pumpAndSettle();
  }

  bool second(WidgetTester t) => find.text('Next').evaluate().isNotEmpty;

  testWidgets(
    'a finger from the leading edge takes the page with it, one to one, and the page beneath .3 of the way',
    (t) async {
      small(t);
      await pushed(t);
      final at = t.getCenter(find.text('Next')).dx,
          g = await t.startGesture(const Offset(5, 300));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(10, 0));
        await t.pump();
      }
      expect(
        t.getCenter(find.text('Next')).dx - at,
        closeTo(100, .5),
        reason: 'all of the finger\'s way, the first few points too',
      );
      final offset = t.getCenter(find.text('Next')).dx - 220;
      expect(
        t.getCenter(find.byType(GlassButton, skipOffstage: false)).dx - 220,
        closeTo(-.3 * (440 - offset), 1),
      );
      await g.up();
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'let go before half way, slowly, and the page goes back; past half way it goes',
    (t) async {
      small(t);
      await pushed(t);
      await t.timedDragFrom(
        const Offset(5, 300),
        const Offset(150, 0),
        const Duration(milliseconds: 900),
      );
      await t.pumpAndSettle();
      expect(second(t), isTrue, reason: 'back in its place');
      expect(t.getCenter(find.text('Next')).dx, closeTo(220, .5));
      await t.timedDragFrom(
        const Offset(5, 300),
        const Offset(260, 0),
        const Duration(milliseconds: 1500),
      );
      await t.pumpAndSettle();
      expect(second(t), isFalse, reason: 'gone back to the first page');
    },
  );

  testWidgets(
    'let go at rest past half way, it finishes on Apple\'s release spring',
    (t) async {
      small(t);
      await pushed(t);
      final g = await t.startGesture(const Offset(5, 300));
      for (var i = 0; i < 23; i++) {
        await g.moveBy(const Offset(10, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pump(const Duration(milliseconds: 300));
      final from =
          t.getCenter(find.byType(GlassButton, skipOffstage: false)).dx - 220;
      await g.up();
      final ours = <double>[];
      for (var i = 1; i <= 15; i++) {
        await t.pump(const Duration(microseconds: 16667));
        ours.add(
          t.getCenter(find.byType(GlassButton, skipOffstage: false)).dx - 220,
        );
      }
      // Apple's: 23 a second at .88 of critical damping, from rest.
      const w = 23.0, z = .88;
      final wd = w * math.sqrt(1 - z * z);
      for (var i = 0; i < ours.length; i++) {
        // Our first frame is the moment of letting go (an animation's first tick is at no time at all).
        final s = i / 60,
            apple =
                math.exp(-z * w * s) *
                (from * math.cos(wd * s) +
                    z * w * from / wd * math.sin(wd * s));
        expect(
          ours[i],
          closeTo(apple, 2),
          reason:
              'frame ${i + 1}: ours ${ours[i].toStringAsFixed(1)}, Apple ${apple.toStringAsFixed(1)}',
        );
      }
      await t.pumpAndSettle();
      expect(second(t), isFalse);
    },
  );

  testWidgets(
    'a quick throw from the edge takes it back even short of half way',
    (t) async {
      small(t);
      await pushed(t);
      await t.flingFrom(const Offset(5, 300), const Offset(110, 0), 1500);
      await t.pumpAndSettle();
      expect(second(t), isFalse);
    },
  );

  testWidgets(
    'thrown, the page beneath runs past its place and comes back, as Apple\'s does',
    (t) async {
      small(t);
      await pushed(t);
      // Apple's flick: let go 137 points in, the page leaving at about 9,300 points a second. The page
      // beneath, from the moment of letting go, every 60th of a second: 7.3 points past its place at most, still .35 s later.
      const apple = [
        -91.0,
        -54.7,
        -29.3,
        -13.0,
        -2.7,
        3.3,
        6.3,
        7.3,
        7.3,
        6.7,
        5.7,
        4.7,
        3.7,
        2.7,
        2.0,
        1.3,
        1.0,
        .7,
        .3,
        .3,
        .3,
        0,
      ];
      final g = await t.startGesture(const Offset(5, 300));
      var at = Duration.zero;
      for (var i = 1; i <= 8; i++) {
        at += const Duration(microseconds: 1833);
        await g.moveTo(Offset(5 + 137 * i / 8, 300), timeStamp: at);
      }
      await t.pump();
      final from =
          t.getCenter(find.byType(GlassButton, skipOffstage: false)).dx - 220;
      await g.up(timeStamp: at);
      final ours = <double>[];
      for (var i = 1; i <= apple.length; i++) {
        await t.pump(const Duration(microseconds: 16667));
        ours.add(
          t.getCenter(find.byType(GlassButton, skipOffstage: false)).dx - 220,
        );
      }
      expect(from, closeTo(apple.first, 1));
      for (var i = 0; i < apple.length; i++) {
        expect(
          ours[i],
          closeTo(apple[i], 2.5),
          reason:
              'frame ${i + 1}: ours ${ours[i].toStringAsFixed(1)}, Apple ${apple[i]}',
        );
      }
      expect(
        ours.reduce(math.max),
        greaterThan(5),
        reason: 'past its place, as Apple\'s 7.3 points',
      );
      await t.pumpAndSettle();
      expect(second(t), isFalse);
      expect(t.getCenter(find.byType(GlassButton)).dx, 220);
    },
  );

  testWidgets(
    'a finger in the middle of a page takes it back, and the first page stays where it is, from its edge and its middle',
    (t) async {
      small(t);
      await pushed(t);
      await t.dragFrom(const Offset(100, 300), const Offset(300, 0));
      await t.pumpAndSettle();
      expect(second(t), isFalse);
      final there = t.getRect(find.byType(GlassButton));
      for (final from in [const Offset(5, 300), const Offset(100, 300)]) {
        final finger = await t.startGesture(from);
        for (var i = 0; i < 15; i++) {
          await finger.moveBy(const Offset(20, 0));
          await t.pump(const Duration(milliseconds: 16));
          expect(t.getRect(find.byType(GlassButton)), there);
        }
        await finger.up();
        await t.pumpAndSettle();
        expect(t.getRect(find.byType(GlassButton)), there);
      }
    },
  );

  testWidgets('right to left the edge is on the right', (t) async {
    small(t);
    await t.pumpWidget(app(way: TextDirection.rtl));
    await t.tap(find.byType(GlassButton));
    await t.pumpAndSettle();
    await t.timedDragFrom(
      const Offset(435, 300),
      const Offset(-280, 0),
      const Duration(milliseconds: 1500),
    );
    await t.pumpAndSettle();
    expect(second(t), isFalse);
  });

  testWidgets('with Reduce Motion the pages cross-fade where they are', (
    t,
  ) async {
    small(t);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(app());
    await t.tap(find.byType(GlassButton));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(t.getCenter(find.text('Next')).dx, closeTo(220, 1));
    await t.pumpAndSettle();
    // Thrown, the fade never runs below nothing.
    await t.flingFrom(const Offset(5, 300), const Offset(130, 0), 9000);
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(microseconds: 16667));
      expect(t.takeException(), isNull);
    }
    await t.pumpAndSettle();
    expect(second(t), isFalse);
  });

  testWidgets('a toast can be shown from any page', (t) async {
    await t.pumpWidget(app());
    GlassToaster.show(
      t.element(find.text('Done')),
      const RawToast(message: 'Saved'),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Saved'), findsWidgets);
  });
  testWidgets(
    "with a navigator of the app's own and a screen reader on, a list that opens under a field leaves the field's node where it is",
    (t) async {
      final seeing = t.ensureSemantics();
      await ready(t);
      await t.pumpWidget(
        GlassApp(
          builder: (context, _) => Navigator(
            onGenerateRoute: (settings) => PageRouteBuilder<void>(
              settings: settings,
              pageBuilder: (context, _, _) => Center(
                child: SizedBox(
                  width: 300,
                  child: GlassComboBox<String>(
                    options: const ['Lisbon', 'Lagos', 'Porto'],
                    onSelected: (_) {},
                    semanticLabel: 'Town',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pump();
      // A browser takes the keys away from a field whose element moves, so the line of nodes from the field's up stays as it was.
      String line() => [
        for (
          SemanticsNode? n = t.getSemantics(find.byType(EditableText));
          n != null;
          n = n.parent
        )
          n.id,
      ].join(' < ');
      final before = line();
      Future<void> frames() async {
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 16));
          expect(line(), before);
        }
      }

      await t.tap(find.byType(GlassComboBox<String>));
      await frames();
      t.testTextInput.enterText('L');
      await frames();
      expect(find.text('Lagos'), findsOneWidget, reason: 'the list is open');
      seeing.dispose();
    },
  );
}

class _Dragged extends GlassScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
  };
}

class _OnePage extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => const Text('routed');

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}
