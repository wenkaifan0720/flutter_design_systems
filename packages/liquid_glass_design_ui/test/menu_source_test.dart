import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show ContainerLayer, Layer;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/source.dart'
    show SourceBox, WordsSource;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// On an iPhone and an iPad what a menu comes from is the menu while that is out: it isn't on the page, and is there again as the menu folds back,
// as with a [GlassMenu].
void main() {
  SceneBinding.instance;
  const size = Size(400, 500), place = Offset(330, 70);
  const red = Color(0xFFE02020);
  const sign = SizedBox(width: 26, height: 18, child: ColoredBox(color: red));
  final nav = GlobalKey<NavigatorState>();

  final items = [
    for (final by in ['Name', 'Date', 'Size'])
      GlassMenuItem(label: by, onPressed: () {}),
  ];

  Future<void> page(
    WidgetTester t,
    Widget button, {
    TargetPlatform platform = TargetPlatform.iOS,
    Brightness brightness = Brightness.light,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: MediaQuery(
          data: MediaQueryData(size: size, platformBrightness: brightness),
          child: GlassApp(
            navigatorKey: nav,
            debugShowCheckedModeBanner: false,
            home: ColoredBox(
              color: brightness == Brightness.light
                  ? const Color(0xFFF2F2F7)
                  : const Color(0xFF000000),
              child: Stack(
                children: [
                  Positioned(
                    left: place.dx - 50,
                    top: place.dy - 50,
                    width: 100,
                    height: 100,
                    child: Center(child: button),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // A widget that asks for the menu itself.
  Widget asks(Widget Function(BuildContext context, VoidCallback open) of) =>
      Builder(
        builder: (context) => of(
          context,
          () => showGlassMenu(context, semanticLabel: 'Sort', items: items),
        ),
      );

  // How many points of the sign's red are on the screen.
  int reds(Seen seen, [Rect? within]) {
    final px = seen.rgba, box = within ?? Offset.zero & size;
    var n = 0;
    for (var y = box.top.floor(); y < box.bottom; y++) {
      for (var x = box.left.floor(); x < box.right; x++) {
        final i = (y * seen.width + x) * 4;
        if (px[i] > 150 && px[i + 1] < 90 && px[i + 2] < 90) n++;
      }
    }
    return n;
  }

  final kinds = <String, (Widget, Widget)>{
    'plain': (
      GlassMenu.internal(
        items: items,
        semanticLabel: 'Sort',
        glass: false,
        child: sign,
      ),
      asks(
        (_, open) => GlassButton.plain(
          semanticLabel: 'Sort',
          onPressed: open,
          icon: sign,
        ),
      ),
    ),
    'of glass': (
      GlassMenu(
        items: items,
        semanticLabel: 'Sort',
        child: const SizedBox.square(dimension: 44, child: Center(child: sign)),
      ),
      asks(
        (_, open) => GlassButton.round(
          semanticLabel: 'Sort',
          onPressed: open,
          icon: sign,
        ),
      ),
    ),
    'a marked card': (
      GlassMenu.internal(
        items: items,
        semanticLabel: 'Sort',
        glass: false,
        child: const SizedBox(
          width: 60,
          height: 40,
          child: ColoredBox(color: red),
        ),
      ),
      asks(
        (_, open) => GestureDetector(
          onTap: open,
          child: const GlassSource(
            key: ValueKey('card'),
            child: SizedBox(
              width: 60,
              height: 40,
              child: ColoredBox(color: red),
            ),
          ),
        ),
      ),
    ),
  };
  for (final MapEntry(key: name, value: (menu, button)) in kinds.entries) {
    testWidgets('$name: it opens and folds back as a GlassMenu', (t) async {
      // Of every third frame, as drawing one takes long.
      Future<List<Seen>> some(int count) async => [
        for (var i = 0; i < count; i++) await seeLast(t, 3),
      ];
      final films = <List<Seen>>[];
      for (final it in [menu, button]) {
        await t.pumpWidget(const SizedBox());
        await page(t, it);
        final rest = await see(t);
        expect(reds(rest), greaterThan(400));
        await t.tapAt(place);
        // Its route is laid down first, and it opens a frame later.
        if (it == button) await film(t, 2);
        final opens = await some(12);
        await t.pumpAndSettle();
        final open = await see(t);
        expect(reds(open), 0);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        films.add([rest, ...opens, open, ...await some(16)]);
      }
      for (var i = 0; i < films.first.length; i++) {
        expect(
          films.first[i].changed(films.last[i], by: 24),
          Rect.zero,
          reason: 'picture $i',
        );
      }
      expect(reds(films.last.last), reds(films.last.first));
    });
  }

  // Opens it, and looks at the page before and while it is out.
  Future<Seen> open(WidgetTester t, Widget button) async {
    await page(t, button);
    final rest = await see(t);
    expect(reds(rest), greaterThan(400));
    await t.tapAt(place);
    await t.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    expect(reds(await see(t)), 0, reason: 'while it is out');
    return rest;
  }

  Widget plain(BuildContext context, VoidCallback open) =>
      GlassButton.plain(semanticLabel: 'Sort', onPressed: open, icon: sign);

  for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
    ('a tap beside it', (t) => t.tapAt(const Offset(40, 450))),
    ('the system\'s back', (t) => t.binding.handlePopRoute()),
    ('an item', (t) => t.tap(find.text('Date'))),
    ('Escape', (t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
  ]) {
    testWidgets('$way: the button is there again', (t) async {
      final rest = await open(t, asks(plain));
      await close(t);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
      expect(find.byType(GlassMenu), findsNothing);
    });
  }

  testWidgets('tinted glass keeps its tint on the way', (t) async {
    await page(
      t,
      asks(
        (_, open) => GlassButton(
          tint: red,
          onPressed: open,
          child: const SizedBox(width: 30, height: 12),
        ),
      ),
    );
    final rest = reds(await see(t));
    await t.tapAt(place);
    // The first frames, before the menu has come out of it.
    final starts = await film(t, 4);
    expect(reds(starts.last), greaterThan(rest * .7));
    await t.pumpAndSettle();
    expect(reds(await see(t)), 0);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    final back = [for (final seen in await film(t, 45)) reds(seen)];
    expect(back.first, 0);
    // It comes back in its colour, and stays.
    final first = back.indexWhere((n) => n > 0);
    expect(back.sublist(first), everyElement(greaterThan(0)));
    expect(back.last, closeTo(rest, rest * .02));
  });

  testWidgets(
    'pressed again half-way it opens again, and both ways there is one',
    (t) async {
      final rest = await open(t, asks(plain));
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      final wide = [
        for (final seen in await film(t, 14)) seen.changed(rest).width,
      ];
      await t.tapAt(place);
      for (final seen in await film(t, 5)) {
        wide.add(seen.changed(rest).width);
      }
      // It turns round from where it is, and doesn't start again from the button.
      for (var i = 11; i < wide.length; i++) {
        expect(wide[i], closeTo(wide[i - 1], 30), reason: 'frame $i of $wide');
      }
      await t.pumpAndSettle();
      expect(find.text('Date'), findsOneWidget);
      expect(find.byType(GlassMenu), findsOneWidget);
      expect(reds(await see(t)), 0);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
    },
  );

  testWidgets('a page that is left takes its button with it', (t) async {
    await page(t, const SizedBox());
    final under = await see(t);
    unawaited(
      nav.currentState!.push(
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, _, _) => Align(
            child: Builder(
              builder: (context) => GlassButton.plain(
                semanticLabel: 'Sort',
                icon: sign,
                onPressed: () => showGlassMenu(
                  context,
                  items: [
                    GlassMenuItem(
                      label: 'Leave',
                      onPressed: nav.currentState!.pop,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byType(GlassButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Leave'));
    for (final (i, seen) in (await film(t, 30)).indexed) {
      expect(reds(seen), 0, reason: 'frame $i');
    }
    await t.pumpAndSettle();
    expect((await see(t)).changed(under), Rect.zero);
  });

  testWidgets(
    'a page that an item opens covers the menu, which folds in under it',
    (t) async {
      await page(
        t,
        Builder(
          builder: (context) => GlassButton.plain(
            semanticLabel: 'Sort',
            icon: sign,
            onPressed: () => showGlassMenu(
              context,
              items: [
                GlassMenuItem(
                  label: 'Details',
                  onPressed: () => nav.currentState!.push(
                    PageRouteBuilder<void>(
                      opaque: false,
                      pageBuilder: (_, _, _) => const SizedBox(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final rest = await see(t);
      await t.tapAt(place);
      await t.pumpAndSettle();
      await t.tap(find.text('Details'));
      // Not both, as if the button's page had been left.
      for (final (i, seen) in (await film(t, 5)).indexed) {
        expect(reds(seen), 0, reason: 'frame $i');
      }
      expect(find.text('Details'), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.text('Details'), findsNothing);
      nav.currentState!.pop();
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
    },
  );

  testWidgets(
    'under a bar that stays, nothing stands over the page that comes',
    (t) async {
      final inner = GlobalKey<NavigatorState>();
      Route<void> bare(Widget child) => PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => ColoredBox(
          color: const Color(0xFFF2F2F7),
          child: Center(child: child),
        ),
      );
      await page(
        t,
        Navigator(
          key: inner,
          onGenerateRoute: (_) => bare(
            Builder(
              builder: (context) => GlassButton.plain(
                semanticLabel: 'Sort',
                icon: sign,
                onPressed: () => showGlassMenu(
                  context,
                  items: [
                    GlassMenuItem(
                      label: 'Details',
                      onPressed: () =>
                          inner.currentState!.push(bare(const SizedBox())),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(reds(await see(t)), greaterThan(400));
      await t.tapAt(place);
      await t.pumpAndSettle();
      expect(reds(await see(t)), 0);
      await t.tap(find.text('Details'));
      for (final (i, seen) in (await film(t, 45)).indexed) {
        expect(reds(seen), 0, reason: 'frame $i');
      }
    },
  );

  group('while the menu is out', () {
    late ValueNotifier<(Offset, Object)?> at;
    // The button at [at], and another one for each second value; null: none.
    Widget moves() => ValueListenableBuilder(
      valueListenable: at,
      builder: (context, now, _) => now == null
          ? const SizedBox()
          : Transform.translate(
              offset: now.$1,
              child: asks(
                (_, open) => GlassButton.plain(
                  key: ValueKey(now.$2),
                  semanticLabel: 'Sort',
                  onPressed: open,
                  icon: sign,
                ),
              ),
            ),
    );
    setUp(() => at = ValueNotifier((Offset.zero, 1)));
    tearDown(() => at.dispose());

    testWidgets('the button moved: the menu folds back to where it is', (
      t,
    ) async {
      final rest = await open(t, moves());
      at.value = (const Offset(-40, 40), 1);
      await t.pumpAndSettle();
      expect(reds(await see(t)), 0);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      final last = (await film(t, 45)).last;
      final was = Rect.fromCenter(center: place, width: 26, height: 18);
      expect(reds(last), reds(rest));
      expect(reds(last, was.shift(const Offset(-40, 40))), reds(rest));
    });

    testWidgets('another one took its place: it isn\'t there either', (
      t,
    ) async {
      final rest = await open(t, moves());
      at.value = (Offset.zero, 2);
      await t.pumpAndSettle();
      expect(reds(await see(t)), 0);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
    });

    testWidgets('the button has gone: the menu goes without it', (t) async {
      await open(t, moves());
      at.value = null;
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      for (final seen in await film(t, 45)) {
        expect(reds(seen), 0);
      }
      await t.pumpAndSettle();
      expect(find.byType(GlassMenu), findsNothing);
    });
  });

  testWidgets('a menu of a whole row leaves the button in it alone', (t) async {
    await page(
      t,
      asks(
        (_, open) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: open,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Oslo', style: TextStyle(fontSize: 12)),
              GlassButton.plain(
                semanticLabel: 'Star',
                onPressed: () {},
                icon: const SizedBox(
                  width: 12,
                  height: 12,
                  child: ColoredBox(color: red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final box = t.renderObject(find.byType(WordsSource));
    await t.tap(find.text('Oslo'));
    await t.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    expect((box as SourceBox).lent, isFalse);
  });

  testWidgets('a plain button has no layer of its own at rest', (t) async {
    await page(t, asks(plain));
    final box = t.renderObject(find.byType(WordsSource));
    expect(box.isRepaintBoundary, isFalse);
    await t.tapAt(place);
    await t.pumpAndSettle();
    expect(box.isRepaintBoundary, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(box.isRepaintBoundary, isFalse);
  });

  bool lent(WidgetTester t) =>
      t.allRenderObjects.whereType<SourceBox>().any((box) => box.lent);

  // GlassSettings.glass: every part in the colours of glass, and nothing shines through.
  for (final (what, button) in <(String, Widget)>[
    ('a plain button', asks(plain)),
    (
      'a round one',
      asks(
        (_, open) => GlassButton.round(
          semanticLabel: 'Sort',
          onPressed: open,
          icon: sign,
        ),
      ),
    ),
    (
      'one of a colour of its own',
      asks(
        (_, open) => GlassButton(
          tint: red,
          onPressed: open,
          child: const SizedBox(width: 30, height: 12),
        ),
      ),
    ),
  ]) {
    testWidgets('off glass $what is the menu too', (t) async {
      final rest = await open(t, GlassSettings(glass: false, child: button));
      // The menu is opaque, and would hide it too.
      expect(lent(t), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
    });
  }

  testWidgets('off glass a button on a bar is the menu too', (t) async {
    await page(
      t,
      SizedBox(
        width: 100,
        child: GlassSettings(
          glass: false,
          child: GlassNavigationBar(
            title: const SizedBox(),
            trailing: [
              asks(
                (_, open) => GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      icon: sign,
                      semanticLabel: 'Sort',
                      onPressed: open,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final rest = await see(t);
    expect(reds(rest), greaterThan(300));
    await t.tap(find.bySemanticsLabel('Sort'));
    await t.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    expect(lent(t), isTrue);
    expect(reds(await see(t)), 0);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect((await see(t)).changed(rest), Rect.zero);
  });

  testWidgets('a Mac\'s button stays while its menu is open', (t) async {
    await page(t, asks(plain), platform: TargetPlatform.macOS);
    final rest = reds(await see(t));
    await t.tapAt(place, kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    expect(reds(await see(t)), rest);
  });

  testWidgets('a source in each row of a list has no layer until it is lent', (
    t,
  ) async {
    await ready(t);
    int layers(Layer layer) {
      var n = 1;
      if (layer is ContainerLayer) {
        for (Layer? it = layer.firstChild; it != null; it = it.nextSibling) {
          n += layers(it);
        }
      }
      return n;
    }

    int all() => layers(t.binding.renderViews.first.debugLayer!);
    // At rest, as it scrolls, and with the third lent.
    Future<List<int>> count({required bool marked}) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        GlassApp(
          home: SingleChildScrollView(
            controller: list,
            child: Column(
              children: [
                for (var i = 0; i < 30; i++)
                  SizedBox(
                    height: 44,
                    child: marked
                        ? GlassSource(key: ValueKey(i), child: Text('Row $i'))
                        : Text('Row $i'),
                  ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final out = [all()];
      list.animateTo(
        30,
        duration: const Duration(milliseconds: 200),
        curve: Curves.linear,
      );
      await t.pump();
      for (var i = 0; i < 3; i++) {
        await t.pump(const Duration(milliseconds: 50));
        out.add(all());
      }
      await t.pumpAndSettle();
      out.add(all());
      if (!marked) return out;
      final third = t.allRenderObjects.whereType<SourceBox>().elementAt(2);
      third.lent = true;
      await t.pump();
      expect(third.held!.attached, isTrue);
      expect(all(), greaterThan(out.last));
      third.lent = false;
      await t.pump();
      expect(third.held, isNull);
      expect(all(), out.last);
      return out;
    }

    expect(await count(marked: true), await count(marked: false));
  });

  // How many points of the keyboard's ring, the accent, are on the screen.
  int ring(Seen seen) {
    final px = seen.rgba;
    var n = 0;
    for (var i = 0; i < px.length; i += 4) {
      if (px[i] < 70 && px[i + 1] > 90 && px[i + 1] < 170 && px[i + 2] > 200) {
        n++;
      }
    }
    return n;
  }

  // Whether the keyboard is on the button that the sign lies on.
  bool onButton(WidgetTester t) {
    final node = FocusManager.instance.primaryFocus, at = node?.context;
    if (at == null || node is FocusScopeNode) return false;
    var on = false;
    t
        .element(find.byWidgetPredicate((it) => identical(it, sign)))
        .visitAncestorElements((it) => !(on = it == at));
    return on;
  }

  for (final MapEntry(key: name, value: button) in {
    'a plain GlassMenu': kinds['plain']!.$1,
    'a plain button that asks for it': kinds['plain']!.$2,
    'a GlassMenu': kinds['of glass']!.$1,
    'a button of glass that asks for it': kinds['of glass']!.$2,
  }.entries) {
    testWidgets('$name: the ring goes into the menu and comes home with it', (
      t,
    ) async {
      await page(t, button);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final rest = await see(t);
      expect(ring(rest), greaterThan(40));
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      final opens = [for (var i = 0; i < 6; i++) await seeLast(t, 3)];
      await t.pumpAndSettle();
      expect(find.text('Date'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      final closes = [for (var i = 0; i < 16; i++) await seeLast(t, 3)];
      // Nowhere is it alone. The first row of the menu may have one of its own.
      for (final (i, seen) in closes.indexed) {
        if (reds(seen) == 0) expect(ring(seen), 0, reason: 'picture $i');
      }
      expect(reds(opens.last), 0);
      // Home but for its last swing, it is whole.
      expect(ring(closes.last), closeTo(ring(rest), ring(rest) * .15));
      await t.pumpAndSettle();
      expect((await see(t)).changed(rest), Rect.zero);
      expect(onButton(t), isTrue);
    });
  }

  for (final MapEntry(key: name, value: button) in {
    'a plain GlassMenu': kinds['plain']!.$1,
    'a GlassMenu': kinds['of glass']!.$1,
  }.entries) {
    testWidgets('$name opened by a finger: Escape gives it the keyboard', (
      t,
    ) async {
      Future<void> shut(Future<void> Function() close) async {
        await t.tapAt(place);
        await t.pumpAndSettle();
        expect(find.text('Date'), findsOneWidget);
        await close();
        await t.pumpAndSettle();
        expect(find.text('Date'), findsNothing);
      }

      Future<void> escape() => t.sendKeyEvent(LogicalKeyboardKey.escape);
      final field = FocusNode();
      addTearDown(field.dispose);
      await page(
        t,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button,
            Focus(focusNode: field, child: const SizedBox(height: 1)),
          ],
        ),
      );
      // A tap beside it and an item leave it nowhere, as they did.
      await shut(() => t.tapAt(const Offset(40, 450)));
      expect(onButton(t), isFalse);
      await shut(() => t.tap(find.text('Date')));
      expect(onButton(t), isFalse);
      // What had it before gets it back.
      field.requestFocus();
      await t.pumpAndSettle();
      await shut(escape);
      expect(field.hasPrimaryFocus, isTrue);
      field.unfocus();
      await t.pumpAndSettle();
      await shut(escape);
      expect(onButton(t), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(find.text('Date'), findsOneWidget);
    });
  }
}
