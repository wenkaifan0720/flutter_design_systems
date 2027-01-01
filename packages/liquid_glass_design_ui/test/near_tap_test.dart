import 'dart:async' show unawaited;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A finger beside a button presses it, as Apple's: SwiftUI's on iOS 27.2, asked a point each. Ours ends where Apple's last answered.
void main() {
  late List<String> did;

  Widget small(String name, {bool on = true}) => GlassButton(
    key: ValueKey(name),
    size: GlassButtonSize.small,
    onPressed: on ? () => did.add(name) : null,
    child: Text(name),
  );

  Future<void> show(WidgetTester t, Widget page, {bool mac = false}) async {
    did = [];
    await ready(t, size: const Size(402, 874));
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: mac ? GlassSizes.desktop(child: page) : page,
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
  }

  Rect of(WidgetTester t, String name) => t.getRect(find.byKey(ValueKey(name)));

  Future<String> tap(
    WidgetTester t,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    did.clear();
    await t.tapAt(at, kind: kind);
    await t.pump(const Duration(milliseconds: 400));
    return did.join(' ');
  }

  // [by] points outside each side of [box].
  Map<String, Offset> beside(Rect box, double by) => {
    'above': Offset(box.center.dx, box.top - by),
    'below': Offset(box.center.dx, box.bottom + by),
    'before': Offset(box.left - by, box.center.dy),
    'after': Offset(box.right + by, box.center.dy),
  };

  testWidgets('alone it answers up to 18 points round it', (t) async {
    await show(t, Center(child: small('One')));
    final box = of(t, 'One');
    expect(box.height, 28);
    for (final MapEntry(:key, :value) in beside(box, 17.9).entries) {
      expect(await tap(t, value), 'One', reason: key);
    }
    for (final MapEntry(:key, :value) in beside(box, 19).entries) {
      expect(await tap(t, value), '', reason: key);
    }
  });

  testWidgets('a chip, a link and a round button too', (t) async {
    await show(
      t,
      Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GlassChip(
            key: const ValueKey('chip'),
            label: const Text('Chip'),
            selected: false,
            onSelected: (_) => did.add('chip'),
          ),
          GlassLink(
            key: const ValueKey('link'),
            onPressed: () => did.add('link'),
            child: const Text('Link'),
          ),
          GlassButton.round(
            key: const ValueKey('round'),
            onPressed: () => did.add('round'),
            semanticLabel: 'Round',
            icon: const SizedBox(width: 20, height: 20),
          ),
        ],
      ),
    );
    for (final name in ['chip', 'link', 'round']) {
      final box = t.getRect(find.byKey(ValueKey(name)));
      expect(await tap(t, Offset(box.center.dx, box.top - 10)), name);
      expect(await tap(t, Offset(box.right + 10, box.center.dy)), name);
    }
  });

  testWidgets('in a row that can be tapped it has 12 above and 10 beside', (
    t,
  ) async {
    await show(
      t,
      Center(
        child: Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => did.add('row'),
            child: SizedBox(
              height: 90,
              width: 402,
              child: Center(child: small('One')),
            ),
          ),
        ),
      ),
    );
    final box = of(t, 'One'), up = beside(box, 11.9), side = beside(box, 9.9);
    expect(await tap(t, up['above']!), 'One');
    expect(await tap(t, up['below']!), 'One');
    expect(await tap(t, side['before']!), 'One');
    expect(await tap(t, side['after']!), 'One');
    final past = beside(box, 13);
    for (final MapEntry(:key, :value) in past.entries) {
      expect(await tap(t, value), 'row', reason: key);
    }
  });

  testWidgets('two share the gap between them', (t) async {
    await show(
      t,
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [small('One'), small('Two')],
        ),
      ),
    );
    final one = of(t, 'One'), y = one.center.dy;
    expect(await tap(t, Offset(one.right + 5, y)), 'One');
    expect(await tap(t, Offset(one.right + 7, y)), 'Two');
  });

  testWidgets('glass that unfolds does so too', (t) async {
    var open = false;
    final key = GlobalKey();
    await show(
      t,
      Align(
        alignment: const Alignment(0, -.6),
        child: StatefulBuilder(
          key: key,
          builder: (context, setState) => GlassUnfold(
            open: open,
            onOpenChanged: (on) => setState(() => open = on),
            content: (_) => const SizedBox(
              width: 200,
              height: 100,
              child: Text('Unfolded'),
            ),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Open'),
            ),
          ),
        ),
      ),
    );
    final box = t.getRect(find.byKey(key));
    await tap(t, Offset(box.center.dx, box.bottom + 15));
    await t.pumpAndSettle();
    expect(open, isTrue);
    expect(find.text('Unfolded'), findsOneWidget);
  });

  testWidgets('a menu and a split button answer only on themselves', (t) async {
    await show(
      t,
      Align(
        alignment: const Alignment(0, -.6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            GlassMenu(
              key: const ValueKey('menu'),
              items: [GlassMenuItem(label: 'Rename', onPressed: () {})],
              child: const Text('More'),
            ),
            small('One'),
            const SizedBox(width: 30),
            GlassSplitButton(
              key: const ValueKey('split'),
              label: const Text('Send'),
              onPressed: () => did.add('send'),
              items: [GlassMenuItem(label: 'Later', onPressed: () {})],
            ),
          ],
        ),
      ),
    );
    final menu = t.getRect(find.byKey(const ValueKey('menu'))),
        split = t.getRect(find.byKey(const ValueKey('split')));
    for (final box in [menu, split]) {
      expect(await tap(t, Offset(box.center.dx, box.top - 12)), '');
      expect(await tap(t, Offset(box.center.dx, box.bottom + 12)), '');
    }
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
    expect(find.text('Later'), findsNothing);
    // The place between it and a button is the button's.
    expect(await tap(t, Offset(menu.right + 6, menu.center.dy)), 'One');
    expect(await tap(t, menu.center), '');
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
  });

  testWidgets('round the glass of a tab bar\'s accessory nobody answers', (
    t,
  ) async {
    await show(
      t,
      Align(
        alignment: Alignment.bottomCenter,
        child: GlassTabBar(
          index: 0,
          onChanged: (_) {},
          accessory: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GlassButton.onGlass(
                key: const ValueKey('play'),
                onPressed: () => did.add('play'),
                child: const Text('Play'),
              ),
            ],
          ),
          tabs: const [
            GlassTab(label: 'One'),
            GlassTab(label: 'Two'),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    final box = of(t, 'play');
    expect(await tap(t, box.center), 'play');
    final glass = t.getRect(
      find
          .ancestor(
            of: find.byKey(const ValueKey('play')),
            matching: find.byType(Glass),
          )
          .first,
    );
    expect(box.top - glass.top + 3, lessThan(18));
    expect(await tap(t, Offset(box.center.dx, glass.top - 3)), '');
  });

  testWidgets('what takes the touch itself keeps it, heard or not', (t) async {
    await show(
      t,
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTap: () => did.add('own'),
              child: const SizedBox(width: 200, height: 60),
            ),
            small('One'),
          ],
        ),
      ),
    );
    final box = of(t, 'One');
    expect(await tap(t, Offset(box.center.dx, box.top - 4)), 'own');
    expect(await tap(t, Offset(box.center.dx, box.bottom + 4)), 'One');
  });

  testWidgets('one that is off doesn\'t answer, nor keep another from it', (
    t,
  ) async {
    await show(
      t,
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [small('Off', on: false), small('On')],
        ),
      ),
    );
    final off = of(t, 'Off');
    expect(await tap(t, Offset(off.right + 5, off.center.dy)), 'On');
  });

  testWidgets('a mouse with a Mac\'s sizes finds what is under it', (t) async {
    await show(t, Center(child: small('One')), mac: true);
    final box = of(t, 'One');
    for (final at in beside(box, 4).values) {
      expect(await tap(t, at, kind: PointerDeviceKind.mouse), '');
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a trackpad on an iPad presses it up to 15 points off', (
    t,
  ) async {
    await show(t, Center(child: small('One')));
    final box = of(t, 'One');
    for (final MapEntry(:key, :value) in beside(box, 14.9).entries) {
      expect(
        await tap(t, value, kind: PointerDeviceKind.mouse),
        'One',
        reason: key,
      );
    }
    for (final MapEntry(:key, :value) in beside(box, 17).entries) {
      expect(
        await tap(t, value, kind: PointerDeviceKind.mouse),
        '',
        reason: key,
      );
    }
  });

  group('in a list', () {
    late ScrollController scroll;
    Future<void> list(WidgetTester t, {bool bar = false}) {
      scroll = ScrollController();
      addTearDown(scroll.dispose);
      return show(
        t,
        Stack(
          children: [
            ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 300),
                Center(child: small('One')),
                const SizedBox(height: 1500),
              ],
            ),
            if (bar)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 100,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => did.add('cover'),
                ),
              ),
          ],
        ),
      );
    }

    testWidgets('it is pressed, and a drag from there scrolls', (t) async {
      await list(t);
      final at = of(t, 'One').bottomCenter + const Offset(0, 10);
      expect(await tap(t, at), 'One');
      did.clear();
      await t.dragFrom(at, const Offset(0, -150));
      await t.pumpAndSettle();
      expect(scroll.offset, greaterThan(100));
      expect(did, isEmpty);
    });

    testWidgets('under a cover it isn\'t', (t) async {
      await list(t, bar: true);
      // Its foot is 4 points under the cover's edge.
      scroll.jumpTo(300 + 28 - 96);
      await t.pump();
      expect(of(t, 'One').bottom, 96);
      expect(await tap(t, const Offset(201, 104)), '');
      scroll.jumpTo(300 - 100);
      await t.pump();
      // Its top is at the cover's edge.
      expect(await tap(t, const Offset(201, 96)), 'cover');
      expect(await tap(t, const Offset(201, 104)), 'One');
    });
  });

  testWidgets('under a sheet it isn\'t, on a sheet it is', (t) async {
    late BuildContext context;
    await show(
      t,
      Builder(
        builder: (c) {
          context = c;
          return Center(child: small('One'));
        },
      ),
    );
    final box = of(t, 'One');
    unawaited(
      showGlassSheet<void>(
        context,
        builder: (_) =>
            SizedBox(height: 300, child: Center(child: small('Two'))),
      ),
    );
    await t.pumpAndSettle();
    final two = of(t, 'Two');
    expect(await tap(t, Offset(two.center.dx, two.top - 10)), 'Two');
    did.clear();
    await t.tapAt(Offset(box.center.dx, box.top - 10));
    await t.pumpAndSettle();
    expect(did, isEmpty);
  });

  testWidgets(
    'it is pressed as a button is, and let go of far away it isn\'t',
    (t) async {
      await show(t, Center(child: small('One')));
      final box = of(t, 'One'),
          at = Offset(box.center.dx, box.top - 10),
          finger = await t.startGesture(at);
      await t.pump(const Duration(milliseconds: 200));
      await finger.moveBy(const Offset(0, -40));
      await t.pump();
      await finger.up();
      await t.pump();
      expect(did, ['One']);
      did.clear();
      final other = await t.startGesture(at);
      await t.pump(const Duration(milliseconds: 200));
      await other.moveBy(const Offset(0, -90));
      await t.pump();
      await other.up();
      await t.pump(const Duration(milliseconds: 400));
      expect(did, isEmpty);
    },
  );

  testWidgets('one that grows out of nothing has no place beside it yet', (
    t,
  ) async {
    for (final (scale, answers) in [(0.0, ''), (.0001, ''), (1.0, 'One')]) {
      await show(
        t,
        Center(
          child: Transform.scale(scale: scale, child: small('One')),
        ),
      );
      final box = of(t, 'One');
      expect(await tap(t, box.centerRight + const Offset(6, 0)), answers);
    }
  });

  testWidgets('words that can be marked keep a double tap close to it', (
    t,
  ) async {
    final marked = <String?>[];
    await show(
      t,
      Center(
        child: GlassSelectionArea(
          onSelectionChanged: (now) => marked.add(now?.plainText),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [const Text('Heather moor'), small('One')],
          ),
        ),
      ),
    );
    final words = t.getRect(find.text('Heather moor')),
        last = words.bottomLeft + const Offset(20, -2);
    expect(of(t, 'One').top - last.dy, lessThan(18));
    await t.tapAt(last);
    await t.pump(const Duration(milliseconds: 80));
    await t.tapAt(last);
    await t.pump(const Duration(milliseconds: 400));
    expect(did, isEmpty);
    expect(marked.last, 'Heather');
    // Beside both it is the button's, and ends what is marked.
    await t.pump(const Duration(seconds: 1));
    expect(await tap(t, of(t, 'One').centerRight + const Offset(12, 0)), 'One');
    expect(marked.last, isNull);
  });

  testWidgets('five hundred on a page cost a tap little', (t) async {
    await show(
      t,
      Wrap(
        children: [
          for (var i = 0; i < 500; i++)
            SizedBox(
              width: 16,
              height: 26,
              child: GlassButton(
                size: GlassButtonSize.small,
                onPressed: () => did.add('$i'),
                child: const SizedBox(width: 2),
              ),
            ),
        ],
      ),
    );
    final watch = Stopwatch()..start();
    for (var i = 0; i < 100; i++) {
      t.binding.hitTestInView(
        HitTestResult(),
        const Offset(200, 800),
        t.view.viewId,
      );
    }
    debugPrint('500 buttons: ${watch.elapsedMicroseconds / 100} µs a touch');
    // In a debug build, which is some ten times slower than an app.
    expect(watch.elapsedMicroseconds / 100, lessThan(30000));
  });
}
