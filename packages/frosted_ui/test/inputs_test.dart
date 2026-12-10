// Frosted's inputs, one test each: the page owns every value through `value`
// and `onChanged`, and a null callback leaves the control inert.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';
import 'package:frosted_ui/src/frosted/parts/sliding_pill.dart';
import 'package:frosted_ui/src/frosted/parts/well.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawTextField;

/// Pumps [child] across a phone's page, the gutter (16) in from each side,
/// in Frosted's light; nothing may throw.
Future<void> _pump(WidgetTester t, Widget child, {double gutter = 16}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      home: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      ),
    ),
  );
  expect(t.takeException(), isNull);
}

/// The node a screen reader lands on for [label].
SemanticsNode _node(WidgetTester t, String label) =>
    t.getSemantics(find.bySemanticsLabel(label));

/// The node that steps (a number field's) named [label] first (the field's
/// sign follows its name), if one does.
SemanticsNode? _stepper(WidgetTester t, String label) {
  final nodes = find.semantics.byPredicate((node) {
    final data = node.getSemanticsData();
    return data.label.startsWith(label) &&
        (data.hasAction(SemanticsAction.increase) ||
            data.hasAction(SemanticsAction.decrease));
  }).evaluate();
  return nodes.isEmpty ? null : nodes.first;
}

/// A control that keeps the value its callback hands back, as a page does.
class _Owner<T> extends StatefulWidget {
  const _Owner(this.initial, this.builder, {this.seen});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;
  final List<T>? seen;

  @override
  State<_Owner<T>> createState() => _OwnerState<T>();
}

class _OwnerState<T> extends State<_Owner<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) => widget.builder(_value, (v) {
    widget.seen?.add(v);
    setState(() => _value = v);
  });
}

const _scopes = [
  FrostedFilterOption('all', Text('All'), key: ValueKey('search-again')),
  FrostedFilterOption('in', Text('Money in')),
  FrostedFilterOption('out', Text('Money out')),
];

const _ranges = [
  FrostedButtonSegment('1m', Text('1M')),
  FrostedButtonSegment('3m', Text('3M')),
  FrostedButtonSegment('1y', Text('1Y')),
  FrostedButtonSegment('all', Text('All')),
];

const _icons = [
  FrostedIconChoice(Icon(LucideIcons.plane), 'Plane'),
  FrostedIconChoice(Icon(LucideIcons.shield), 'Shield'),
  FrostedIconChoice(Icon(LucideIcons.bike), 'Bike'),
  FrostedIconChoice(Icon(LucideIcons.house), 'House'),
  FrostedIconChoice(Icon(LucideIcons.car), 'Car'),
  FrostedIconChoice(Icon(LucideIcons.gift), 'Gift', key: ValueKey('gift')),
  FrostedIconChoice(Icon(LucideIcons.heart), 'Heart'),
];

void main() {
  setUp(
    () =>
        TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        ),
  );
  tearDown(
    () => TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue(),
  );

  testWidgets('FrostedSearchLink opens the search; without a tap it is inert', (
    t,
  ) async {
    var opens = 0;
    await _pump(
      t,
      Column(
        children: [
          FrostedSearchLink(
            hintText: 'Search activity',
            onPressed: () => opens++,
          ),
          const FrostedSearchLink(
            hintText: 'Search',
            value: 'Blue Fern',
            labelText: 'Search, Blue Fern typed',
            onPressed: null,
          ),
        ],
      ),
    );
    expect(find.text('Search activity'), findsOneWidget);
    expect(find.text('Blue Fern'), findsOneWidget);
    expect(
      _node(t, 'Search activity'),
      isSemantics(isLink: true, isEnabled: true, hasTapAction: true),
    );
    expect(
      _node(t, 'Search, Blue Fern typed'),
      isSemantics(isEnabled: false, hasTapAction: false, value: 'Blue Fern'),
    );
    // The pill stands at the source's 44, over the finger's floor (40).
    expect(t.getSize(find.byType(FrostedSearchLink).first).height, 44);
    expect(
      FrostedThemeData.defaultTapTargets.touch.height,
      lessThanOrEqualTo(44),
    );
    await t.tap(find.text('Search activity'));
    await t.tap(find.text('Blue Fern'));
    expect(opens, 1);
  });

  testWidgets('FrostedSearchField hands each edit back and clears to nothing', (
    t,
  ) async {
    final seen = <String>[];
    await _pump(
      t,
      _Owner<String>(
        'Blue Fern',
        (value, set) => FrostedSearchField(
          value: value,
          hintText: 'Search activity',
          onChanged: set,
        ),
        seen: seen,
      ),
    );
    expect(find.text('Blue Fern'), findsOneWidget);
    expect(_node(t, 'Search activity'), isSemantics(isTextField: true));
    // The source's 44, over the finger's floor (40).
    expect(t.getSize(find.byType(FrostedSearchField)).height, 44);
    await t.enterText(find.byType(RawTextField), 'Blue');
    await t.pump();
    expect(seen, ['Blue']);
    await t.tap(find.bySemanticsLabel('Clear'));
    await t.pump();
    expect(seen, ['Blue', '']);
    expect(find.bySemanticsLabel('Clear'), findsNothing);
  });

  testWidgets('FrostedSearchField with onClear: the clear is a keyed link that '
      'leads there and leaves the words', (t) async {
    final seen = <String>[];
    var cleared = 0;
    const key = ValueKey('clear-search');
    await _pump(
      t,
      FrostedSearchField(
        value: 'Blue Fern',
        hintText: 'Search activity',
        onChanged: seen.add,
        onClear: () => cleared++,
        clearKey: key,
      ),
    );
    expect(
      _node(t, 'Clear'),
      isSemantics(isLink: true, isEnabled: true, hasTapAction: true),
    );
    // The 28 round stands 6 into the pill's inset, 10 from its end.
    final pill = t.getRect(find.byType(FrostedSearchField));
    // The link itself spans the touch target; the round is drawn inside it.
    final clear = t.getRect(
      find
          .descendant(
            of: find.byKey(key),
            matching: find.byWidgetPredicate(
              (w) => w is SizedBox && w.width == 28,
            ),
          )
          .first,
    );
    expect(clear.width, 28);
    expect(pill.right - clear.right, closeTo(10, 1));
    await t.tap(find.byKey(key));
    await t.pump();
    expect(cleared, 1);
    expect(seen, isEmpty);
    expect(find.text('Blue Fern'), findsOneWidget);
  });

  testWidgets(
    'FrostedFilterChipGroup choose one; with no callback none moves',
    (t) async {
      final seen = <String>[];
      await _pump(
        t,
        Column(
          children: [
            _Owner<String>(
              'all',
              (value, set) => FrostedFilterChipGroup(
                options: _scopes,
                value: value,
                onChanged: set,
              ),
              seen: seen,
            ),
            const FrostedFilterChipGroup(
              options: [
                FrostedFilterOption('card', Text('Tide Card')),
                FrostedFilterOption('every', Text('Everyday')),
              ],
              value: 'every',
              semanticLabel: 'Accounts',
              onChanged: null,
            ),
          ],
        ),
      );
      expect(_node(t, 'All'), isSemantics(isChecked: true, isEnabled: true));
      expect(_node(t, 'Money in'), isSemantics(isChecked: false));
      expect(t.getSize(find.text('All')).height, lessThanOrEqualTo(32));
      // A 32 chip in its touch target.
      expect(
        t.getSize(find.widgetWithText(FrostedPressable, 'All')).height,
        FrostedThemeData.defaultTapTargets.touch.height,
      );
      await t.tap(find.text('Money in'));
      await t.pump();
      expect(seen, ['in']);
      expect(_node(t, 'Money in'), isSemantics(isChecked: true));
      expect(
        _node(t, 'Everyday'),
        isSemantics(isChecked: true, isEnabled: false),
      );
      await t.tap(find.text('Tide Card'));
      await t.pump();
      expect(seen, ['in']);
      expect(find.bySemanticsLabel('Filters'), findsOneWidget);
      expect(find.bySemanticsLabel('Accounts'), findsOneWidget);
    },
  );

  testWidgets(
    'FrostedFilterChipGroup key a chip by its word; on a phone the row '
    'runs under the gutters, from 1024 wide it stands at its own width',
    (t) async {
      final seen = <String>[];
      Widget chips() => FrostedFilterChipGroup(
        options: _scopes,
        value: 'in',
        onChanged: seen.add,
      );
      await _pump(t, chips());
      await t.tap(find.byKey(const ValueKey('search-again')));
      expect(seen, ['all']);
      final phoneRow = t.getRect(find.byType(SingleChildScrollView));
      expect(phoneRow.left, 0);
      expect(phoneRow.right, 390);
      const wide = Size(FrostedBreakpoints.wide, 900);
      t.view.physicalSize = wide;
      await t.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          home: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [chips()],
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final all = t.getRect(find.byKey(const ValueKey('search-again')));
      final last = t.getRect(
        find.widgetWithText(FrostedPressable, 'Money out'),
      );
      final row = t.getRect(find.byType(FrostedFilterChipGroup<String>));
      expect(all.left, 32);
      expect(row.left, 32);
      expect(row.right, last.right);
      expect(row.width, lessThan(wide.width - 64));
    },
  );

  testWidgets(
    'FrostedSegmentedButton picks one of its words, named as a group; fill '
    "takes the field's width, 36 tall",
    (t) async {
      final seen = <String>[];
      await _pump(
        t,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Owner<String>(
              '1y',
              (value, set) => FrostedSegmentedButton(
                segments: _ranges,
                value: value,
                label: 'Range',
                onChanged: set,
              ),
              seen: seen,
            ),
            // Words that fit one row in this font (a wider set stacks: the
            // next test).
            FrostedSegmentedButton(
              segments: const [
                FrostedButtonSegment('now', Text('Now')),
                FrostedButtonSegment('later', Text('Later')),
                FrostedButtonSegment('day', Text('Pick a day')),
              ],
              value: 'now',
              label: 'When',
              fill: true,
              onChanged: (_) {},
            ),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Range'), findsOneWidget);
      expect(_node(t, '1Y'), isSemantics(isChecked: true));
      await t.tap(find.text('3M'));
      await t.pump();
      expect(seen, ['3m']);
      expect(_node(t, '3M'), isSemantics(isChecked: true));
      expect(_node(t, '1Y'), isSemantics(isChecked: false));
      final range = t.getSize(
        find
            .descendant(
              of: find.byType(FrostedSegmentedButton<String>).first,
              matching: find.byType(FrostedSlidingPill),
            )
            .first,
      );
      // Each segment stands in its touch target round its face; the strip
      // is drawn as a band at the faces' height and its 3 inset round them.
      final target = FrostedThemeData.defaultTapTargets.touch.height;
      Size face(String word) => t.getSize(
        find
            .descendant(
              of: find.widgetWithText(FrostedPressable, word),
              matching: find.byType(FrostedGlass),
            )
            .first,
      );
      Size band(Finder strip) => t.getSize(
        find.descendant(of: strip, matching: find.byType(FrostedGlass)).first,
      );
      // The strip stands at the medium control height (44), over the floor;
      // its segments 2 inside it.
      final medium = FrostedControlHeights.look.medium;
      expect(range.height, medium - 4);
      expect(range.width, lessThan(358 - 6));
      expect(
        t.getSize(find.widgetWithText(FrostedPressable, '1Y')).height,
        target,
      );
      expect(face('1Y').height, medium - 4);
      expect(
        band(find.byType(FrostedSegmentedButton<String>).first).height,
        medium,
      );
      final when = t.getSize(find.byType(FrostedSegmentedButton<String>).last);
      expect(when.width, 358);
      // Filled or not, its band stands at the medium height, over the
      // finger's floor (40).
      expect(when.height, medium);
      expect(target, lessThanOrEqualTo(medium));
      expect(
        band(find.byType(FrostedSegmentedButton<String>).last).height,
        medium,
      );
      expect(
        t.getSize(find.widgetWithText(FrostedPressable, 'Now')).height,
        target,
      );
      expect(face('Now').height, medium - 4);
    },
  );

  testWidgets(
    'FrostedSegmentedButton fill shares the pill by its words: three unequal '
    'labels in a 358 field each keep their whole word, 40 tall, the slack '
    'shared equally; words too wide for one row stack, each whole',
    (t) async {
      Widget pill(List<String> labels) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FrostedSegmentedButton(
            segments: [
              for (final l in labels) FrostedButtonSegment(l, Text(l)),
            ],
            value: labels.first,
            label: 'When',
            fill: true,
            labelled: true,
            onChanged: (_) {},
          ),
        ],
      );
      // The test font draws every glyph 14 wide at 14: Now 42, Later 70,
      // Pick a day 140; with the 10 inset either side, 62, 90 and 160 of
      // their own. The pill's 358 less its 2 inset either side and the two 2
      // gaps leaves 350: 38 of slack, 12.67 to each.
      const fitting = ['Now', 'Later', 'Pick a day'];
      await _pump(t, pill(fitting));
      final widths = <double>[];
      for (final label in fitting) {
        final segment = t.getSize(find.widgetWithText(FrostedPressable, label));
        final word = t.renderObject<RenderParagraph>(find.text(label));
        expect(
          word.size.width,
          moreOrLessEquals(word.textSize.width, epsilon: 0.1),
          reason: '$label is drawn whole',
        );
        // A 40 face in its touch target.
        expect(
          segment.height,
          FrostedThemeData.defaultTapTargets.touch.height,
          reason: label,
        );
        expect(
          t
              .getSize(
                find
                    .descendant(
                      of: find.widgetWithText(FrostedPressable, label),
                      matching: find.byType(FrostedGlass),
                    )
                    .first,
              )
              .height,
          FrostedControlHeights.look.medium - 4,
          reason: label,
        );
        widths.add(segment.width);
      }
      expect(widths[0], moreOrLessEquals(74.67, epsilon: 0.1));
      expect(widths[1], moreOrLessEquals(102.67, epsilon: 0.1));
      expect(widths[2], moreOrLessEquals(172.67, epsilon: 0.1));
      expect(t.getSize(find.byType(FrostedSegmentedButton<String>)).width, 358);
      // Today, Tomorrow and Choose a date are 90, 132 and 202 of their own in
      // this font, 424 for the 350: too wide for one row, they stack, each the
      // pill's width and its whole word.
      const wide = ['Today', 'Tomorrow', 'Choose a date'];
      await _pump(t, pill(wide));
      final stacked = [
        for (final l in wide)
          t.getRect(find.widgetWithText(FrostedPressable, l)),
      ];
      for (var i = 0; i < wide.length; i++) {
        final word = t.renderObject<RenderParagraph>(find.text(wide[i]));
        expect(
          word.size.width,
          moreOrLessEquals(word.textSize.width, epsilon: 0.1),
          reason: '${wide[i]} is drawn whole',
        );
        expect(stacked[i].width, stacked[0].width, reason: wide[i]);
        expect(stacked[i].left, stacked[0].left, reason: wide[i]);
        expect(
          stacked[i].height,
          FrostedThemeData.defaultTapTargets.touch.height,
        );
        if (i > 0) {
          expect(stacked[i].top, greaterThanOrEqualTo(stacked[i - 1].bottom));
        }
      }
      expect(t.getSize(find.byType(FrostedSegmentedButton<String>)).width, 358);
    },
  );

  testWidgets('FrostedSwitch flips and says so; without a callback it is '
      'dimmed and paused', (t) async {
    final seen = <bool>[];
    await _pump(
      t,
      Row(
        children: [
          _Owner<bool>(
            false,
            (value, set) => FrostedSwitch(
              value: value,
              semanticLabel: 'Weekly summary',
              onChanged: set,
            ),
            seen: seen,
          ),
          const FrostedSwitch(
            value: true,
            semanticLabel: 'Contactless',
            onChanged: null,
          ),
        ],
      ),
    );
    expect(
      _node(t, 'Weekly summary'),
      isSemantics(isToggled: false, isEnabled: true, hasTapAction: true),
    );
    // A live switch stands in its touch target round its 44 × 26 track:
    // the floor's 40 tall, the track's 44 wide.
    expect(
      t.getSize(find.byType(FrostedSwitch).first),
      Size(44, FrostedThemeData.defaultTapTargets.touch.height),
    );
    await t.tap(find.bySemanticsLabel('Weekly summary'));
    await t.pump();
    expect(seen, [true]);
    expect(_node(t, 'Weekly summary'), isSemantics(isToggled: true));
    expect(
      _node(t, 'Contactless'),
      isSemantics(isToggled: true, isEnabled: false, hasTapAction: false),
    );
    await t.tap(find.bySemanticsLabel('Contactless'));
    await t.pump();
    expect(seen, [true]);
  });

  testWidgets('FrostedSwitch read only shows its value at full strength and '
      'takes no input', (t) async {
    await _pump(
      t,
      const Row(
        children: [
          FrostedSwitch(
            value: true,
            semanticLabel: 'Auto-save',
            onChanged: null,
            readOnly: true,
          ),
          FrostedSwitch(
            value: true,
            semanticLabel: 'Contactless',
            onChanged: null,
          ),
        ],
      ),
    );
    expect(
      _node(t, 'Auto-save'),
      isSemantics(
        isToggled: true,
        isEnabled: true,
        isReadOnly: true,
        isFocusable: false,
        hasTapAction: false,
      ),
    );
    Finder faded(String label) => find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is FrostedSwitch && w.semanticLabel == label,
      ),
      matching: find.byWidgetPredicate(
        // A dim, not the unlit focus light (0).
        (w) => w is AnimatedOpacity && w.opacity > 0 && w.opacity < 1,
      ),
    );
    expect(faded('Auto-save'), findsNothing);
    expect(faded('Contactless'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Auto-save'));
    await t.pump();
    expect(t.takeException(), isNull);
    expect(_node(t, 'Auto-save'), isSemantics(isToggled: true));
  });

  testWidgets('FrostedSwitchRow is one switch named by its title; its words '
      'flip it too', (t) async {
    final seen = <bool>[];
    await _pump(
      t,
      _Owner<bool>(
        true,
        (value, set) => FrostedSwitchRow(
          label: const Text('Face ID'),
          note: const Text('To open Tide and approve payments'),
          value: value,
          onChanged: set,
        ),
        seen: seen,
      ),
    );
    expect(find.text('Face ID'), findsOneWidget);
    expect(
      _node(t, 'Face ID'),
      isSemantics(
        isToggled: true,
        hint: 'To open Tide and approve payments',
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Face ID'), findsOneWidget);
    // The title's line and its sub pass the 52 floor, as the source's do.
    expect(t.getSize(find.byType(FrostedSwitchRow)).height, greaterThan(52));
    await t.tap(find.text('Face ID'));
    await t.pump();
    expect(seen, [false]);
    await t.tap(find.byType(FrostedSwitch));
    await t.pump();
    expect(seen, [false, true]);
  });

  testWidgets('FrostedValueRow is a link with its value; disabled it dims and '
      'takes no tap', (t) async {
    var opens = 0;
    await _pump(
      t,
      Column(
        children: [
          FrostedValueRow(
            title: const Text('Change passcode'),
            onPressed: () => opens++,
          ),
          FrostedValueRow(
            title: const Text('Monthly spending limit'),
            subtitle: const Text(r'$1,259.82 spent in October'),
            value: const Text(r'$2,000'),
            enabled: false,
            onPressed: () => opens++,
          ),
        ],
      ),
    );
    expect(
      _node(t, 'Change passcode'),
      isSemantics(isLink: true, isEnabled: true, hasTapAction: true),
    );
    expect(
      _node(t, 'Monthly spending limit'),
      isSemantics(isEnabled: false, hasTapAction: false, value: r'$2,000'),
    );
    expect(find.byIcon(FrostedGlyphs.forward), findsNWidgets(2));
    final off = t.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(FrostedValueRow).last,
        matching: find.byWidgetPredicate(
          (w) => w is AnimatedOpacity && w.opacity > 0 && w.opacity < 1,
        ),
      ),
    );
    expect(off.opacity, 0.45);
    await t.tap(find.text('Change passcode'));
    await t.tap(find.text('Monthly spending limit'));
    expect(opens, 1);
  });

  testWidgets('FrostedSettingsGroup parts its rows with hairlines under its '
      'head', (t) async {
    await _pump(
      t,
      FrostedSettingsGroup(
        title: const Text('Security'),
        children: [
          FrostedSwitchRow(
            label: const Text('Face ID'),
            note: const Text('To open Tide and approve payments'),
            value: true,
            onChanged: (_) {},
          ),
          FrostedValueRow(
            title: const Text('Change passcode'),
            onPressed: () {},
          ),
          FrostedValueRow(
            title: const Text('Devices'),
            value: const Text('2'),
            onPressed: () {},
          ),
        ],
      ),
    );
    expect(find.text('Security'), findsOneWidget);
    expect(_node(t, 'Security'), isSemantics(isHeader: true));
    // `.set-row + .set-row { border-top: 1px }` in the page's border-box:
    // each row under another has the hairline at its own top, inside its
    // 52, flush with the row above.
    final lines = find.descendant(
      of: find.byType(FrostedSettingsGroup),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            ((w.decoration as BoxDecoration).border as Border?)?.top.width == 1,
      ),
    );
    expect(lines, findsNWidgets(2));
    final rows = find.byType(FrostedValueRow);
    final second = t.getRect(rows.first);
    final third = t.getRect(rows.last);
    expect(second.top, t.getRect(find.byType(FrostedSwitchRow)).bottom);
    expect(third.top, second.bottom);
    expect(third.height, FrostedChromeMetrics.settingRow);
    final head = t.getRect(find.text('Security'));
    final first = t.getRect(find.byType(FrostedSwitchRow));
    // The 20 line centred in the 24 head, then the 4: 6 under the words.
    expect(first.top - head.bottom, 6);
  });

  // A grid that measures its tiles and then stands each at what it measured
  // gave the rows back the height without the room under
  // the last one, and the column overflowed by that room.
  testWidgets('a settings group and a titled list section stood at the '
      'height they measured hold their rows', (t) async {
    final parts = <Widget>[
      FrostedSettingsGroup(
        title: const Text('Security'),
        children: [
          FrostedSwitchRow(
            label: const Text('Face ID'),
            value: true,
            onChanged: (_) {},
          ),
          FrostedValueRow(
            title: const Text('Devices'),
            value: const Text('2'),
            onPressed: () {},
          ),
        ],
      ),
      const FrostedListSection(
        title: Text('October'),
        tile: true,
        rows: [
          FrostedListTile(title: Text('Rent')),
          FrostedListTile(title: Text('Groceries')),
        ],
      ),
    ];
    for (final part in parts) {
      await _pump(t, part);
      final measured = t.getSize(find.byWidget(part)).height;
      await _pump(t, SizedBox(height: measured, child: part));
      expect(t.getSize(find.byWidget(part)).height, measured);
    }
  });

  testWidgets('FrostedQuickActions: four links across a tile, each named by '
      'its word', (t) async {
    final gone = <String>[];
    await _pump(
      t,
      FrostedQuickActions([
        FrostedQuickAction(
          const Icon(LucideIcons.arrowLeftRight),
          const Text('Transfer'),
          onPressed: () => gone.add('transfer'),
        ),
        FrostedQuickAction(
          const Icon(LucideIcons.receipt),
          const Text('Pay a bill'),
          onPressed: () => gone.add('bills'),
        ),
        FrostedQuickAction(
          const Icon(LucideIcons.piggyBank),
          const Text('Add to goal'),
          onPressed: () => gone.add('goal'),
        ),
        const FrostedQuickAction(
          Icon(LucideIcons.split),
          Text('Split'),
          onPressed: null,
        ),
      ]),
    );
    expect(find.bySemanticsLabel('Quick actions'), findsOneWidget);
    expect(
      _node(t, 'Transfer'),
      isSemantics(isLink: true, isEnabled: true, hasTapAction: true),
    );
    expect(_node(t, 'Split'), isSemantics(isEnabled: false));
    final tile = t.getRect(find.byType(FrostedQuickActions));
    final first = t.getRect(find.widgetWithText(FrostedPressable, 'Transfer'));
    final last = t.getRect(find.widgetWithText(FrostedPressable, 'Split'));
    expect(first.left - tile.left, closeTo(8, 1));
    expect(tile.right - last.right, closeTo(8, 1));
    expect(first.top - tile.top, closeTo(14, 1));
    expect(
      first.width,
      moreOrLessEquals((tile.width - 16 - 3 * 4) / 4, epsilon: 1),
    );
    expect(t.getSize(find.byIcon(LucideIcons.receipt)).width, 18);
    await t.tap(find.text('Pay a bill'));
    expect(gone, ['bills']);
  });

  testWidgets('FrostedIconPicker sets its glyphs six to a row in 44 wells; the '
      'picked one is checked, and a tap picks', (t) async {
    final seen = <String?>[];
    await _pump(
      t,
      _Owner<String?>(
        'Bike',
        (value, set) =>
            FrostedIconPicker(icons: _icons, value: value, onChanged: set),
        seen: seen,
      ),
    );
    Finder well(String label) => find.byWidgetPredicate(
      (w) => w is FrostedPressable && w.semanticLabel == label,
    );
    final wells = [for (final c in _icons) t.getRect(well(c.label))];
    const across = (358 - 5 * 8) / 6;
    for (var i = 0; i < _icons.length; i++) {
      expect(wells[i].width, moreOrLessEquals(across), reason: '$i');
      // Each 44 well stands over the finger's floor (40).
      expect(wells[i].height, 44, reason: '$i');
      expect(
        wells[i].left,
        moreOrLessEquals(16 + (i % 6) * (across + 8)),
        reason: '$i',
      );
    }
    // The wells stay 8 apart, each its own target (44, over the floor).
    expect(wells[6].top - wells[0].bottom, 8);
    Icon glyph(String label) => _drawnIcon(
      t,
      find.descendant(of: well(label), matching: find.byType(Icon)),
    );
    final th = t.element(find.byType(FrostedIconPicker)).frostedTheme;
    expect(glyph('Plane').size, 18);
    expect(t.getRect(find.byIcon(LucideIcons.plane)).center, wells[0].center);
    // The picked glyph is in the ink on glass, not white on an ink fill.
    expect(glyph('Bike').color, isSameColorAs(th.colorScheme.textPrimary));
    expect(glyph('Plane').color, isSameColorAs(th.colorScheme.textSecondary));
    expect(find.bySemanticsLabel('Icon'), findsOneWidget);
    expect(
      _node(t, 'Bike'),
      isSemantics(
        isButton: false,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    expect(_node(t, 'Gift'), isSemantics(isChecked: false));
    await t.tap(find.byKey(const ValueKey('gift')));
    await t.pump();
    expect(seen, ['Gift']);
    expect(_node(t, 'Gift'), isSemantics(isChecked: true));
    expect(_node(t, 'Bike'), isSemantics(isChecked: false));
    await _pump(
      t,
      const FrostedIconPicker(icons: _icons, value: null, onChanged: null),
    );
    expect(_node(t, 'Plane'), isSemantics(hasTapAction: false));
  });

  testWidgets('FrostedTextField hands each edit back; with no callback it is '
      'read only; the label stays as written', (t) async {
    final seen = <String>[];
    await _pump(
      t,
      Column(
        children: [
          FrostedTextField(
            labelText: 'Note',
            hintText: 'What it is for',
            helperText: 'Shows on the statement',
            onChanged: seen.add,
          ),
          const FrostedTextField(
            labelText: 'Account',
            value: 'Checking ·· 4821',
          ),
        ],
      ),
    );
    expect(find.text('Note'), findsOneWidget);
    expect(find.text('NOTE'), findsNothing);
    expect(find.text('What it is for'), findsOneWidget);
    expect(find.text('Shows on the statement'), findsOneWidget);
    expect(find.text('Checking ·· 4821'), findsOneWidget);
    // The field is named by its label, then the hint while it is empty.
    expect(
      t.getSemantics(find.byType(EditableText).first),
      isSemantics(label: 'Note\nWhat it is for', isTextField: true),
    );
    final label = t.getRect(find.text('Note'));
    final wells = find.descendant(
      of: find.byType(FrostedTextField).first,
      matching: find.byType(FrostedWell),
    );
    expect(t.getRect(wells).top - label.bottom, 8);
    expect(t.getSize(wells).height, FrostedControlHeights.look.medium);
    await t.enterText(find.byType(RawTextField).first, 'November top-up');
    expect(seen, ['November top-up']);
    final account = t.widget<RawTextField>(find.byType(RawTextField).last);
    expect(account.readOnly, isTrue);
  });

  testWidgets('FrostedAmountField takes digits and a point into a 64 well; '
      'small it is 48 on the centre line', (t) async {
    final seen = <String>[];
    await _pump(
      t,
      Column(
        children: [
          FrostedAmountField(labelText: 'Amount', onChanged: seen.add),
          const FrostedAmountField(
            labelText: 'Target',
            value: '1200',
            size: FrostedAmountFieldSize.small,
          ),
        ],
      ),
    );
    expect(find.text(r'$'), findsNWidgets(2));
    // The decorator keeps a second, offstage copy of the hint for its size.
    expect(find.text('0'), findsAtLeastNWidgets(1));
    expect(find.text('1200'), findsOneWidget);
    expect(
      t.getSemantics(find.byType(EditableText).first),
      // One node for the field: its label, the sign and the hint.
      isSemantics(label: 'Amount\n\$\n0', isTextField: true),
    );
    final wells = find.byType(FrostedWell);
    expect(t.getSize(wells.first).height, 64);
    expect(t.getSize(wells.last).height, 48);
    final sign = t.getRect(find.text(r'$').first);
    final well = t.getRect(wells.first);
    expect(sign.top - well.top, 18);
    expect(sign.left - well.left, 16);
    await t.enterText(find.byType(RawTextField).first, r'5a00.0$0');
    expect(seen, ['500.00']);
    final target = t.widget<RawTextField>(find.byType(RawTextField).last);
    expect(target.readOnly, isTrue);
  });

  testWidgets('FrostedPickerRow says its choice and opens the picker', (
    t,
  ) async {
    var opens = 0;
    await _pump(
      t,
      FrostedPickerRow(
        label: const Text('From'),
        leading: const FrostedIconMark(Icon(LucideIcons.wallet)),
        title: const Text('Everyday'),
        subtitle: const Text('Checking ·· 4821'),
        trailing: const FrostedAmount(6248.30, signed: false),
        onPressed: () => opens++,
      ),
    );
    expect(find.text('From'), findsOneWidget);
    expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
    expect(
      _node(t, 'From: Everyday, Checking ·· 4821'),
      isSemantics(isButton: true, hasTapAction: true),
    );
    final well = t.getRect(find.byType(FrostedPressable));
    expect(well.height, 60);
    expect(t.getRect(find.byType(FrostedIconMark)).left - well.left, 10);
    expect(
      well.right - t.getRect(find.byIcon(LucideIcons.chevronDown)).right,
      14,
    );
    await t.tap(find.text('Everyday'));
    expect(opens, 1);
  });

  testWidgets('FrostedNumberField steps to its step, stops at its floor and '
      'ceiling, and takes a typed figure as Return takes it', (t) async {
    final seen = <int>[];
    await _pump(
      t,
      _Owner<int>(
        250,
        (value, set) => FrostedNumberField(
          value: value,
          labelText: 'the budget',
          note: const Text('a month'),
          max: 260,
          money: true,
          onChanged: set,
        ),
        seen: seen,
      ),
    );
    expect(find.text('a month'), findsOneWidget);
    expect(find.text('250'), findsOneWidget);
    // The steps are the field's node's (ui_core's RawNumberField); the
    // rounds are for the eye and the finger.
    expect(
      _stepper(t, 'the budget'),
      isSemantics(label: 'the budget\n\$', value: '250'),
    );
    expect(find.bySemanticsLabel('Raise the budget'), findsNothing);
    // Each round a disc as tall as the 64 well beside it: one height in
    // the row.
    expect(
      t.getSize(
        find
            .ancestor(
              of: find.byIcon(FrostedGlyphs.add),
              matching: find.byType(SizedBox),
            )
            .first,
      ),
      const Size(64, 64),
    );
    // `.stepper .inp--amt { width: 3ch }`: three zeros' own advance, the
    // figure's tracking and tabular figures left out, as a ch is.
    final figure = t.widget<RawTextField>(find.byType(RawTextField)).style!;
    final room = TextPainter(
      text: TextSpan(
        text: '000',
        style: figure.copyWith(letterSpacing: 0, fontFeatures: const []),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    expect(
      t.getSize(find.byType(RawTextField)).width,
      moreOrLessEquals(room.width, epsilon: 0.01),
    );
    room.dispose();
    await t.tap(find.byIcon(FrostedGlyphs.add));
    await t.pump(const Duration(milliseconds: 500));
    expect(
      _stepper(
        t,
        'the budget',
      )!.getSemanticsData().hasAction(SemanticsAction.increase),
      isFalse,
      reason: 'at the ceiling',
    );
    await t.tap(find.byIcon(FrostedGlyphs.remove));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byIcon(FrostedGlyphs.remove));
    await t.pump(const Duration(milliseconds: 500));
    expect(seen, [260, 250, 240]);
    await t.enterText(find.byType(RawTextField), '9000');
    await t.pump();
    expect(
      seen.last,
      240,
      reason: 'over the ceiling: taken as Return takes it',
    );
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(seen.last, 260, reason: 'clamped to the ceiling');
    // Within the bounds a figure goes back as it is typed, so a Save that
    // takes no focus reads it.
    await t.enterText(find.byType(RawTextField), '25');
    await t.pump();
    expect(seen.last, 25, reason: 'within the bounds: as it is typed');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(seen.last, 25);
    await _pump(
      t,
      FrostedNumberField(
        value: 0,
        labelText: 'the budget',
        onChanged: seen.add,
      ),
    );
    final floor = _stepper(t, 'the budget')!.getSemanticsData();
    expect(floor.hasAction(SemanticsAction.decrease), isFalse);
    expect(floor.hasAction(SemanticsAction.increase), isTrue);
  });

  testWidgets('FrostedFormRow: a value and chevron make one link; a control '
      'keeps its own node; a bare row reads as one line', (t) async {
    var opens = 0;
    await _pump(
      t,
      Column(
        children: [
          FrostedFormRow(
            label: const Text('Currency'),
            leading: const Icon(LucideIcons.coins),
            value: const Text('USD'),
            onPressed: () => opens++,
          ),
          FrostedFormRow(
            label: const Text('Weekly summary'),
            detail: const Text('Every Sunday evening'),
            trailing: FrostedSwitch(
              value: true,
              semanticLabel: 'Summary alerts',
              onChanged: (_) {},
            ),
          ),
          const FrostedFormRow(
            label: Text('Member since'),
            value: Text('2021'),
          ),
        ],
      ),
    );
    expect(
      _node(t, 'Currency'),
      isSemantics(isLink: true, value: 'USD', hasTapAction: true),
    );
    expect(find.byIcon(FrostedGlyphs.forward), findsOneWidget);
    expect(find.byType(FrostedIconMark), findsOneWidget);
    expect(_node(t, 'Summary alerts'), isSemantics(isToggled: true));
    expect(find.text('Every Sunday evening'), findsOneWidget);
    expect(_node(t, 'Member since\n2021'), isSemantics(isLink: false));
    expect(t.getSize(find.byType(FrostedFormRow).first).height, 52);
    await t.tap(find.text('Currency'));
    expect(opens, 1);
  });
}

// The glyph as it is drawn: its own ink and size, else its IconTheme's (a
// part hands its glyph a size and an ink through IconTheme).
Icon _drawnIcon(WidgetTester t, Finder glyph) {
  final icon = t.widget<Icon>(glyph);
  final theme = IconTheme.of(t.element(glyph));
  return Icon(
    icon.icon,
    color: icon.color ?? theme.color,
    size: icon.size ?? theme.size,
  );
}
