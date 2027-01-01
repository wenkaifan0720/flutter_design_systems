import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

List<String>? _order;
final _saved = <List<String>>[];
final _pressed = <String>[];
bool? _found;
bool _stays = true;

Widget _app({
  TextDirection way = TextDirection.ltr,
  GlassDevice device = GlassDevice.desktop,
  bool still = false,
  bool saves = true,
  double? wide,
}) => GlassApp(
  device: device,
  home: Directionality(
    textDirection: way,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: wide,
                child: GlassNavigationBar(
                  trailing: [
                    GlassCustomizableGroup(
                      order: _order,
                      onOrderChanged: !saves
                          ? null
                          : (ids) => setState(() {
                              _order = ids;
                              _saved.add(ids);
                            }),
                      items: [
                        for (final id in ['a', 'b', 'c', 'd', 'e'])
                          GlassCustomizableItem(
                            id: id,
                            removable: id != 'b' || !_stays,
                            shownAtFirst: id != 'e',
                            item: GlassBarItem(
                              icon: SizedBox.square(
                                key: ValueKey('icon $id'),
                                dimension: 20,
                              ),
                              semanticLabel: id,
                              onPressed: () => _pressed.add(id),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Builder(
                builder: (context) => GlassButton(
                  onPressed: () =>
                      _found = GlassCustomizableGroup.customize(context),
                  child: const Text('View menu'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

Finder _icon(String id) => find.byKey(ValueKey('icon $id'));

List<String> _seen(WidgetTester tester) {
  final ids = [
    for (final id in ['a', 'b', 'c', 'd', 'e'])
      if (_icon(id).evaluate().isNotEmpty) id,
  ];
  return ids..sort(
    (a, b) => tester
        .getCenter(_icon(a).first)
        .dx
        .compareTo(tester.getCenter(_icon(b).first).dx),
  );
}

Future<TestGesture> _hold(WidgetTester tester, String id) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
  return tester.startGesture(
    tester.getCenter(_icon(id)),
    kind: PointerDeviceKind.mouse,
  );
}

void main() {
  setUp(() {
    _order = null;
    _saved.clear();
    _pressed.clear();
  });
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  testWidgets('the order: the app\'s, ids it does not know, and what stays', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    expect(_seen(tester), ['a', 'b', 'c', 'd']);
    _order = ['e', 'gone', 'c', 'e'];
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(_seen(tester), ['e', 'c', 'b']);
  }, variant: mac);

  for (final way in TextDirection.values) {
    testWidgets('makes room in the frame the pointer moves in, $way', (
      tester,
    ) async {
      await tester.pumpWidget(_app(way: way));
      await tester.pumpAndSettle();
      final a = tester.getCenter(_icon('a')),
          b = tester.getCenter(_icon('b')),
          c = tester.getCenter(_icon('c')),
          step = b - a;
      final mouse = await _hold(tester, 'a');
      await mouse.moveBy(step * .2);
      await mouse.moveBy(step * .9);
      await tester.pump();
      // Drawn from where it was, on its way already, while the carried one is under the pointer.
      expect(
        tester.getCenter(_icon('b')).dx,
        moreOrLessEquals(b.dx, epsilon: .5),
      );
      expect(
        tester.getCenter(_icon('a').last).dx,
        moreOrLessEquals(a.dx + step.dx * 1.1),
      );
      await tester.pump(const Duration(milliseconds: 60));
      final going = tester.getCenter(_icon('b')).dx;
      expect((going - b.dx) / (a.dx - b.dx), inExclusiveRange(.05, .95));
      expect(
        tester.getCenter(_icon('c')).dx,
        moreOrLessEquals(c.dx, epsilon: .5),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester.getCenter(_icon('b')).dx,
        moreOrLessEquals(a.dx, epsilon: .5),
      );
      expect(_saved, isEmpty);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_saved, [
        ['b', 'a', 'c', 'd'],
      ]);
      expect(tester.getCenter(_icon('a')).dx, moreOrLessEquals(b.dx));
      expect(_pressed, isEmpty);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    }, variant: mac);
  }

  testWidgets('out of the bar takes it away, but not one that stays', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    for (final id in ['b', 'c']) {
      final mouse = await _hold(tester, id);
      await mouse.moveBy(const Offset(0, 30));
      await mouse.moveBy(const Offset(0, 90));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    }
    expect(_saved, [
      ['a', 'b', 'd'],
    ]);
    expect(_seen(tester), ['a', 'b', 'd']);
  }, variant: mac);

  testWidgets('the glass goes along with the line, from the width it had', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    double wide() => tester.getSize(find.byType(GlassButtonGroup).first).width;
    final four = wide();
    final mouse = await _hold(tester, 'd');
    await mouse.moveBy(const Offset(0, 30));
    await mouse.moveBy(const Offset(0, 90));
    await tester.pump();
    expect(wide(), moreOrLessEquals(four, epsilon: .5));
    await tester.pump(const Duration(milliseconds: 60));
    expect(wide(), inExclusiveRange(four - 35, four - 1));
    await tester.pump(const Duration(seconds: 1));
    expect(wide(), moreOrLessEquals(four - 36, epsilon: .5));
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
  }, variant: mac);

  testWidgets('without the key a button is a button, and a phone\'s stays', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(_icon('a'), kind: PointerDeviceKind.mouse);
    expect(_pressed, ['a']);
    await tester.pumpWidget(_app(device: GlassDevice.mobile));
    await tester.pumpAndSettle();
    final mouse = await _hold(tester, 'a');
    await mouse.moveBy(const Offset(60, 0));
    await mouse.up();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pumpAndSettle();
    expect(_saved, isEmpty);
  }, variant: mac);

  testWidgets(
    'a carry that is broken off changes nothing; less motion goes at once',
    (tester) async {
      await tester.pumpWidget(_app(still: true));
      await tester.pumpAndSettle();
      final a = tester.getCenter(_icon('a')),
          step = tester.getCenter(_icon('b')) - a;
      final mouse = await _hold(tester, 'a');
      await mouse.moveBy(step * .2);
      await mouse.moveBy(step * .9);
      await tester.pump();
      expect(tester.getCenter(_icon('b')).dx, moreOrLessEquals(a.dx));
      await mouse.cancel();
      await tester.pumpAndSettle();
      expect(_saved, isEmpty);
      expect(_seen(tester), ['a', 'b', 'c', 'd']);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    },
    variant: mac,
  );

  Future<void> ask(WidgetTester tester, String id) async {
    await tester.tapAt(
      tester.getCenter(_icon(id)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
  }

  Future<void> palette(WidgetTester tester) async {
    await tester.tap(find.text('View menu'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_found, isTrue);
  }

  Finder tile(String id) => find.text(id);

  testWidgets('a right click takes an item out, or opens the palette', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await ask(tester, 'b');
    expect(find.text('Remove from Toolbar'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await ask(tester, 'c');
    await tester.tap(find.text('Remove from Toolbar'));
    await tester.pumpAndSettle();
    expect(_saved, [
      ['a', 'b', 'd'],
    ]);
    await ask(tester, 'a');
    await tester.tap(find.text('Customize Toolbar…'));
    await tester.pumpAndSettle();
    expect(find.text('Use Default Set'), findsOne);
    // A tap on what is missing brings it back; the page behind waits.
    await tester.tap(tile('c'));
    await tester.pumpAndSettle();
    expect(_order, ['a', 'b', 'd', 'c']);
    await tester.tap(tile('a'));
    await tester.pumpAndSettle();
    expect(_order, ['b', 'd', 'c']);
    await tester.tap(find.text('Use Default Set'));
    await tester.pumpAndSettle();
    expect(_order, ['a', 'b', 'c', 'd']);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Use Default Set'), findsNothing);
    expect(_pressed, isEmpty);
  }, variant: mac);

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('an item comes out of the palette into the bar, $kind', (
      tester,
    ) async {
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await palette(tester);
      final b = tester.getCenter(_icon('b').first),
          from = tester.getCenter(_icon('e'));
      final pointer = await tester.startGesture(from, kind: kind);
      await pointer.moveBy(const Offset(0, -25));
      await pointer.moveTo(b.translate(2, 0));
      await tester.pump();
      // Still where it was seen, and under the pointer.
      expect(
        tester.getCenter(_icon('b').first).dx,
        moreOrLessEquals(b.dx, epsilon: .5),
      );
      expect(
        tester.getCenter(_icon('e').last).dx,
        moreOrLessEquals(b.dx + 2, epsilon: .5),
      );
      await tester.pumpAndSettle();
      expect(_saved, isEmpty);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(_order, ['a', 'b', 'e', 'c', 'd']);
      // In the bar a press carries without a key now, and out of it.
      final out = await tester.startGesture(
        tester.getCenter(_icon('e').first),
        kind: kind,
      );
      await out.moveBy(const Offset(0, 25));
      await out.moveBy(const Offset(0, 100));
      await tester.pumpAndSettle();
      await out.up();
      await tester.pumpAndSettle();
      expect(_order, ['a', 'b', 'c', 'd']);
      expect(_pressed, isEmpty);
      // Let go of on the page, one from the palette goes back to it.
      _saved.clear();
      final back = await tester.startGesture(from, kind: kind);
      await back.moveBy(const Offset(30, 30));
      await back.moveBy(const Offset(30, 30));
      await back.up();
      await tester.pumpAndSettle();
      expect(_saved, isEmpty);
    }, variant: mac);
  }

  testWidgets('Escape while carrying puts the item back, and only that', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final was = tester.getCenter(_icon('c'));
    // Along the bar, and out of it.
    for (final by in const [Offset(-40, 0), Offset(0, 100)]) {
      final mouse = await _hold(tester, 'c');
      await mouse.moveBy(by / 2);
      await mouse.moveBy(by / 2);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      // What the pointer does after that counts for nothing.
      await mouse.moveBy(const Offset(-60, 0));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      expect(_seen(tester), ['a', 'b', 'c', 'd']);
      expect(tester.getCenter(_icon('c')), was);
      expect(_saved, isEmpty);
    }
    await palette(tester);
    final mouse = await tester.startGesture(
      tester.getCenter(_icon('e')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(was);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_saved, isEmpty);
    expect(find.text('Use Default Set'), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Use Default Set'), findsNothing);
  }, variant: mac);

  testWidgets('a saved order of another version gives a sensible bar', (
    tester,
  ) async {
    // Saved with an item that is gone since, before e came and before b couldn't be taken out.
    _order = ['gone', 'd', 'a'];
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(_seen(tester), ['d', 'a', 'b']);
    // The new one waits in the palette, and what is saved next has only ids that there are.
    await palette(tester);
    await tester.tap(tile('e'));
    await tester.pumpAndSettle();
    expect(_order, ['d', 'a', 'b', 'e']);
    // Nothing known in it: what may not go is there.
    _order = ['gone'];
    await tester.pumpWidget(_app(still: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(_seen(tester), ['b']);
  }, variant: mac);

  testWidgets('the keys do it all in the list', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await palette(tester);
    await tester.tap(find.text('Show as List'));
    await tester.pumpAndSettle();
    Future<void> to(String label) async {
      for (var i = 0; i < 40; i++) {
        final on = FocusManager.instance.primaryFocus?.context;
        if (on != null &&
            find
                .descendant(
                  of: find.bySemanticsLabel(label),
                  matching: find.byElementPredicate((e) => e == on),
                )
                .evaluate()
                .isNotEmpty) {
          return;
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      fail('no way to $label');
    }

    expect({
      for (final row in find.byType(GlassListRow).evaluate()) row.size!.height,
    }, hasLength(1));
    await to('Remove from Toolbar, a');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_order, ['b', 'c', 'd']);
    await to('Add, e');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_order, ['b', 'c', 'd', 'e']);
    await to('Remove from Toolbar, d');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect(_order, ['b', 'd', 'c', 'e']);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Show as Icons'), findsNothing);
  }, variant: mac);

  testWidgets('of a saved order nothing is left: the first set again', (
    tester,
  ) async {
    _stays = false;
    addTearDown(() => _stays = true);
    // An empty bar would have no way back.
    for (final order in [
      ['gone'],
      <String>[],
    ]) {
      _order = order;
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(_seen(tester), ['a', 'b', 'c', 'd']);
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: mac);

  testWidgets('the palette is as large as the bar, and its signs grow with the '
      'words', (tester) async {
    // A part of the page with a device of its own, and a size of text.
    Widget part(double scale) => GlassApp(
      device: GlassDevice.mobile,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: GlassDeviceScope(
        device: GlassDevice.desktop,
        child: Column(
          children: [
            GlassToolbar(
              children: [
                GlassCustomizableGroup(
                  order: const ['a'],
                  onOrderChanged: (_) {},
                  items: [
                    for (final id in ['a', 'b'])
                      GlassCustomizableItem(
                        id: id,
                        item: GlassBarItem(
                          icon: Builder(
                            builder: (context) => SizedBox.square(
                              key: ValueKey('icon $id'),
                              // As an icon that grows with the text.
                              dimension: MediaQuery.textScalerOf(context)
                                  .scale(IconTheme.of(context).size!),
                            ),
                          ),
                          semanticLabel: id,
                          onPressed: () {},
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Builder(
              builder: (context) => GlassButton(
                onPressed: () => GlassCustomizableGroup.customize(context),
                child: const Text('View menu'),
              ),
            ),
          ],
        ),
      ),
    );
    Future<double> sign(double scale) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(part(scale));
      await tester.tap(find.text('View menu'));
      await tester.pumpAndSettle();
      // Only the palette has the one that isn't in the bar.
      return tester.getSize(_icon('b')).width;
    }

    expect(await sign(1), 20);
    expect(await sign(1.5), 30);
    expect(await sign(2), 32);
  });

  testWidgets('in the list an item without a sign is in line with the others', (
    tester,
  ) async {
    await tester.pumpWidget(
      GlassApp(
        device: GlassDevice.desktop,
        home: Builder(
          builder: (context) => Column(
            children: [
              GlassToolbar(
                children: [
                  GlassCustomizableGroup(
                    order: const ['a'],
                    onOrderChanged: (_) {},
                    items: [
                      for (final id in ['a', 'b', 'c'])
                        GlassCustomizableItem(
                          id: id,
                          item: GlassBarItem(
                            icon: id == 'b'
                                ? null
                                : const SizedBox.square(dimension: 18),
                            label: id == 'b' ? const Text('Share') : null,
                            semanticLabel: id == 'b' ? null : 'Tool $id',
                            onPressed: () {},
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              GlassButton(
                onPressed: () => GlassCustomizableGroup.customize(context),
                child: const Text('View menu'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('View menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show as List'));
    await tester.pumpAndSettle();
    final without = tester.getRect(find.text('Share')),
        other = tester.getRect(find.text('Tool c'));
    expect(without.left, other.left);
    double high(String name) => tester
        .getSize(
          find.ancestor(
            of: find.text(name),
            matching: find.byType(GlassListRow),
          ),
        )
        .height;
    expect(high('Share'), high('Tool c'));
  });

  testWidgets('the last one stays', (tester) async {
    _order = ['b'];
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await palette(tester);
    await tester.tap(tile('b'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_saved, isEmpty);
  }, variant: mac);

  testWidgets('in a narrow bar the others wait in the menu, in their order', (
    tester,
  ) async {
    _order = ['a', 'b', 'c', 'd', 'e'];
    await tester.pumpWidget(_app(wide: 170));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('More'), findsOne);
    final a = tester.getCenter(_icon('a')), b = tester.getCenter(_icon('b'));
    final mouse = await _hold(tester, 'a');
    await mouse.moveBy((b - a) * .2);
    await mouse.moveBy((b - a) * .9);
    await tester.pumpAndSettle();
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    expect(_order, ['b', 'a', 'c', 'd', 'e']);
  }, variant: mac);

  testWidgets('an iPad has the command in its menu, an iPhone has none', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1024, 768);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(device: GlassDevice.mobile));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customize Toolbar'));
    await tester.pumpAndSettle();
    expect(find.text('Use Default Set'), findsOne);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(device: GlassDevice.mobile, saves: false));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('More'), findsNothing);
    tester.view.physicalSize = const Size(402, 874);
    await tester.pumpWidget(_app(device: GlassDevice.mobile));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('More'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
