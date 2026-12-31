import 'dart:ui' show CheckedState;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Icons side by side, headings, and rows that leave the menu open, in a finger's menus. The numbers are Apple's, from the menu's own corner:
// an iPhone's and an iPad's of iOS 27.2.
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  GlassMenuItem item(
    String label, {
    bool icon = true,
    bool? checked,
    bool closes = true,
    bool red = false,
    VoidCallback? act,
  }) => GlassMenuItem(
    label: label,
    icon: icon ? const SizedBox.square(dimension: 20) : null,
    checked: checked,
    closeOnActivate: closes,
    isDestructiveAction: red,
    onPressed: () {
      chosen.add(label);
      act?.call();
    },
  );
  List<GlassMenuItem> all({bool hidden = true, VoidCallback? toggle}) => [
    GlassMenuItem.icons([item('Copy'), item('Share'), item('Print')]),
    item('Rename'),
    item('Move'),
    const GlassMenuItem.heading('Show'),
    item('Hidden', icon: false, checked: hidden, closes: false, act: toggle),
    item('Endings', icon: false, checked: false, closes: false),
    const GlassMenuItem.divider(),
    item('Delete', red: true),
  ];

  const phone = Size(402, 874), pad = Size(834, 1210), key = Key('button');

  Future<void> show(
    WidgetTester t,
    List<GlassMenuItem> Function(StateSetter set) items, {
    Size size = phone,
    bool held = false,
    bool foot = false,
    double text = 1,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    const button = SizedBox.square(
      key: key,
      dimension: 48,
      child: ColoredBox(color: Color(0xFF606060)),
    );
    await t.pumpWidget(
      GlassApp(
        home: MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(text)),
          child: Directionality(
            textDirection: way,
            child: GlassScope(
              child: Padding(
                padding: const EdgeInsets.all(60),
                child: Align(
                  alignment: foot
                      ? AlignmentDirectional.bottomEnd
                      : AlignmentDirectional.topEnd,
                  child: StatefulBuilder(
                    builder: (context, set) => held
                        ? GlassContextMenu(items: items(set), child: button)
                        : GlassMenu(
                            semanticLabel: 'More',
                            items: items(set),
                            child: button,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (held) {
      final finger = await t.startGesture(t.getCenter(find.byKey(key)));
      await t.pump(const Duration(milliseconds: 800));
      await finger.up();
    } else {
      await t.tap(find.byKey(key));
    }
    await t.pumpAndSettle();
  }

  // Where a row is in the menu, whose rows lie [side] in from its edges.
  Rect at(WidgetTester t, String label, {double side = 10}) {
    final row = find
        .ancestor(of: find.text(label), matching: find.byType(GlassRow))
        .first;
    final all = find.ancestor(of: row, matching: find.byType(GlassRows)).first;
    final menu = t.getRect(all).inflate(side);
    return t.getRect(row).shift(-menu.topLeft);
  }

  double high(WidgetTester t, {double side = 10}) =>
      t.getSize(find.byType(GlassRows)).height + 2 * side;
  bool isOn(WidgetTester t, String label) =>
      t.getSemantics(find.text(label)).flagsCollection.isChecked ==
      CheckedState.isTrue;
  Matcher near(double to) => moreOrLessEquals(to, epsilon: .1);

  for (final held in [false, true]) {
    final name = held ? 'a context menu' : 'a menu';
    testWidgets("$name stands as Apple's on a phone", (t) async {
      await show(t, (_) => all(), held: held);
      expect(
        at(t, 'Copy'),
        rectMoreOrLessEquals(const Rect.fromLTWH(10, 10, 74, 57), epsilon: .1),
      );
      expect(at(t, 'Print').right, near(240));
      expect(at(t, 'Rename').top, near(88));
      expect(at(t, 'Hidden').top, near(221.3));
      expect(at(t, 'Delete').top, near(326.3));
      expect(high(t), near(378.3));
    });

    testWidgets("$name stands as Apple's on an iPad", (t) async {
      await show(t, (_) => all(), size: pad, held: held);
      Rect row(String label) => at(t, label, side: 8);
      expect(
        row('Copy'),
        rectMoreOrLessEquals(const Rect.fromLTWH(8, 8, 65.33, 52), epsilon: .1),
      );
      expect(row('Rename').top, near(77));
      expect(row('Hidden').top, near(196.5));
      expect(row('Delete').top, near(289.5));
      expect(high(t, side: 8), near(335.5));
    });
  }

  testWidgets(
    'opened upwards the icons are at the foot, a heading over its rows',
    (t) async {
      await show(t, (_) => all(), foot: true);
      expect(at(t, 'Delete').top, near(10));
      expect(at(t, 'Endings').top, near(101.3));
      expect(at(t, 'Hidden').top, near(143.3));
      expect(at(t, 'Move').top, near(206.3));
      expect(at(t, 'Rename').top, near(248.3));
      expect(at(t, 'Copy').bottom, near(368.3));
      expect(
        t.getRect(find.text('Show')).bottom,
        lessThan(t.getRect(find.text('Endings')).top),
      );
    },
  );

  testWidgets('four stand without labels, the rest are rows under them', (
    t,
  ) async {
    await show(
      t,
      (_) => [
        GlassMenuItem.icons([
          for (final label in [
            'Cut',
            'Copy',
            'Paste',
            'Share',
            'Print',
            'Lock',
          ])
            item(label),
        ]),
        item('Rename'),
      ],
    );
    for (final label in ['Cut', 'Copy', 'Paste', 'Share']) {
      expect(find.text(label), findsNothing);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(at(t, 'Print').top, near(51.7));
    expect(at(t, 'Lock').top, near(93.7));
    expect(at(t, 'Rename').top, near(156.7));
  });

  testWidgets('a label on two lines makes all of them higher', (t) async {
    await show(
      t,
      (_) => [
        GlassMenuItem.icons([item('Copy'), item('Add to Favourites')]),
        item('Rename'),
      ],
    );
    expect(at(t, 'Copy').height, near(73));
    expect(at(t, 'Rename').top, near(104));
  });

  testWidgets('at the largest text sizes those with labels are rows', (
    t,
  ) async {
    await show(t, (_) => all(), text: 28 / 17);
    expect(at(t, 'Copy').left, at(t, 'Rename').left);
    expect(at(t, 'Copy').bottom, near(at(t, 'Share').top));
  });

  testWidgets('at the largest text sizes four stay side by side', (t) async {
    await show(
      t,
      (_) => [
        GlassMenuItem.icons([
          for (final label in ['Cut', 'Copy', 'Paste', 'Share']) item(label),
        ]),
        item('Rename'),
      ],
      text: 28 / 17,
    );
    expect(find.text('Cut'), findsNothing);
    expect(find.bySemanticsLabel('Cut'), findsOneWidget);
    expect(find.text('Rename'), findsOneWidget);
  });

  testWidgets('a tap on a heading leaves the menu', (t) async {
    final semantics = t.ensureSemantics();
    await show(t, (_) => all());
    await t.tap(find.text('Show'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    expect(chosen, isEmpty);
    expect(
      t.getSemantics(find.text('Show')),
      isSemantics(label: 'Show', isHeader: true),
    );
    semantics.dispose();
  });

  for (final (name, held, size) in [
    ('a menu', false, phone),
    ('a menu on an iPad', false, pad),
    ('a context menu', true, phone),
    ('a context menu on an iPad', true, pad),
  ]) {
    testWidgets('$name stays open after a row that says so, with its check', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      var hidden = true;
      await show(
        t,
        (set) => all(hidden: hidden, toggle: () => set(() => hidden = !hidden)),
        size: size,
        held: held,
      );
      bool on() => isOn(t, 'Hidden');
      expect(on(), isTrue);
      await t.tap(find.text('Hidden'));
      await t.pumpAndSettle();
      expect(on(), isFalse);
      expect(chosen, ['Hidden']);
      await t.tap(find.text('Copy'));
      await t.pumpAndSettle();
      expect(chosen, ['Hidden', 'Copy']);
      expect(find.text('Hidden'), findsNothing);
      semantics.dispose();
    });

    testWidgets('$name goes on with an open submenu whose row stays', (
      t,
    ) async {
      var on = false;
      await show(
        t,
        (set) => [
          item('Rename'),
          GlassMenuItem.submenu(
            label: 'View',
            items: [
              item(
                on ? 'Grid is on' : 'Grid is off',
                icon: false,
                closes: false,
                act: () => set(() => on = !on),
              ),
            ],
          ),
        ],
        size: size,
        held: held,
      );
      await t.tap(find.text('View'));
      await t.pumpAndSettle();
      await t.tap(find.text('Grid is off'));
      await t.pumpAndSettle();
      expect(find.text('Grid is on'), findsOneWidget);
    });
  }

  // One of several: the app says which, and the menu asks for it.
  testWidgets('showGlassMenu asks its builder again after a row that stays', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    var by = 'Name', asked = 0;
    Future<void> open(BuildContext context, {required bool builder}) {
      List<GlassMenuItem> rows(BuildContext _) {
        asked++;
        return [
          const GlassMenuItem.heading('Sort by'),
          for (final way in ['Name', 'Date', 'Size'])
            GlassMenuItem(
              label: way,
              checked: by == way,
              closeOnActivate: false,
              onPressed: () => by = way,
            ),
        ];
      }

      return builder
          ? showGlassMenu(context, itemBuilder: rows)
          : showGlassMenu(context, items: rows(context));
    }

    for (final builder in [true, false]) {
      by = 'Name';
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = phone;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        GlassApp(
          key: ValueKey(builder),
          home: Center(
            child: Builder(
              builder: (context) => GlassButton(
                onPressed: () => open(context, builder: builder),
                child: const Text('Sort'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Sort'));
      await t.pumpAndSettle();
      List<String> on() => [
        for (final way in ['Name', 'Date', 'Size'])
          if (isOn(t, way)) way,
      ];
      expect(on(), ['Name']);
      asked = 0;
      await t.tap(find.text('Date'));
      await t.pumpAndSettle();
      expect(by, 'Date');
      expect(on(), [builder ? 'Date' : 'Name']);
      expect(asked, builder ? 1 : 0);
      if (builder) {
        await t.tap(find.text('Size'));
        await t.pumpAndSettle();
        expect(on(), ['Size']);
      }
      await t.tapAt(const Offset(20, 800));
      await t.pumpAndSettle();
      expect(find.text('Date'), findsNothing);
    }
    semantics.dispose();
  });

  testWidgets('a finger goes from icon to icon and on to a row', (t) async {
    await show(t, (_) => all());
    final finger = await t.startGesture(t.getCenter(find.text('Copy')));
    await t.pump(const Duration(milliseconds: 200));
    await finger.moveTo(t.getCenter(find.text('Print')));
    await t.pumpAndSettle();
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, ['Print']);
    await t.tap(find.byKey(key));
    await t.pumpAndSettle();
    await finger.down(t.getCenter(find.text('Copy')));
    await t.pump(const Duration(milliseconds: 200));
    await finger.moveTo(t.getCenter(find.text('Move')));
    await t.pumpAndSettle();
    await finger.up();
    await t.pumpAndSettle();
    expect(chosen, ['Print', 'Move']);
  });

  // The row that has the keyboard.
  String? keyed() {
    String? label;
    FocusManager.instance.primaryFocus?.context?.visitChildElements((e) {
      void look(Element e) {
        if (label != null) return;
        if (e.widget case Text(:final data?)) label = data;
        e.visitChildren(look);
      }

      look(e);
    });
    return label;
  }

  for (final way in TextDirection.values) {
    testWidgets(
      'the arrows go along the icons and back to the same one, ${way.name}',
      (t) async {
        final on = way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft,
            back = way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight;
        await show(t, (_) => all(), way: way, size: pad);
        Future<String?> press(LogicalKeyboardKey key) async {
          await t.sendKeyEvent(key);
          await t.pumpAndSettle();
          return keyed();
        }

        expect(await press(LogicalKeyboardKey.arrowDown), 'Copy');
        expect(await press(on), 'Share');
        expect(await press(on), 'Print');
        expect(await press(back), 'Share');
        expect(await press(LogicalKeyboardKey.arrowDown), 'Rename');
        expect(await press(LogicalKeyboardKey.arrowUp), 'Share');
        await press(LogicalKeyboardKey.arrowDown);
        await press(LogicalKeyboardKey.arrowDown);
        // Over the heading.
        expect(await press(LogicalKeyboardKey.arrowDown), 'Hidden');
        expect(await press(LogicalKeyboardKey.enter), 'Hidden');
        expect(chosen, ['Hidden']);
        expect(await press(LogicalKeyboardKey.arrowDown), 'Endings');
      },
    );
  }

  testWidgets('the keys stay on the row they chose as the check goes to it', (
    t,
  ) async {
    var by = 'Name';
    await show(
      t,
      (set) => [
        const GlassMenuItem.heading('Sort by'),
        for (final way in ['Name', 'Date', 'Size'])
          item(
            way,
            icon: false,
            checked: by == way,
            closes: false,
            act: () => set(() => by = way),
          ),
      ],
      size: pad,
    );
    for (final (key, to) in [
      (LogicalKeyboardKey.arrowDown, 'Name'),
      (LogicalKeyboardKey.arrowDown, 'Date'),
      (LogicalKeyboardKey.enter, 'Date'),
      (LogicalKeyboardKey.arrowDown, 'Size'),
      (LogicalKeyboardKey.enter, 'Size'),
      (LogicalKeyboardKey.arrowUp, 'Date'),
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
      expect(keyed(), to);
    }
    expect(by, 'Size');
  });

  testWidgets('opened upwards the arrows go by what one sees', (t) async {
    await show(t, (_) => all(), foot: true, size: pad);
    for (final (key, to) in [
      (LogicalKeyboardKey.arrowDown, 'Delete'),
      (LogicalKeyboardKey.arrowDown, 'Endings'),
      (LogicalKeyboardKey.arrowDown, 'Hidden'),
      (LogicalKeyboardKey.arrowDown, 'Move'),
      (LogicalKeyboardKey.arrowDown, 'Rename'),
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
      expect(keyed(), to);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(['Copy', 'Share', 'Print'], contains(keyed()));
  });

  testWidgets('in a submenu the arrow back goes to the icon before, then out', (
    t,
  ) async {
    await show(
      t,
      (_) => [
        item('Rename'),
        GlassMenuItem.submenu(
          label: 'Send',
          items: [
            GlassMenuItem.icons([item('Copy'), item('Share')]),
          ],
        ),
      ],
      size: pad,
    );
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowRight,
    ]) {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }
    expect(keyed(), 'Share');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(keyed(), 'Copy');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(find.text('Copy'), findsNothing);
  });

  testWidgets('a screen reader hears which icon is on and which is off', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(
      t,
      (_) => [
        GlassMenuItem.icons([
          item('Pinned', checked: true),
          const GlassMenuItem(
            label: 'Print',
            icon: SizedBox.square(dimension: 20),
            onPressed: null,
          ),
        ]),
      ],
    );
    expect(
      t.getSemantics(find.text('Pinned')),
      isSemantics(label: 'Pinned', isChecked: true, hasTapAction: true),
    );
    expect(
      t.getSemantics(find.text('Print')),
      isSemantics(label: 'Print', isEnabled: false, hasTapAction: false),
    );
    semantics.dispose();
  });
}
