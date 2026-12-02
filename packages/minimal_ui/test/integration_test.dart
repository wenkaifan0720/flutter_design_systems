import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:minimal_ui/minimal_host.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final _light = MinimalThemeData.standard(Brightness.light);
final _dark = MinimalThemeData.standard(Brightness.dark);

Widget _app(Widget child, {double width = 390}) => MaterialApp(
  builder: (context, child) => MinimalHost(
    light: _light,
    dark: _dark,
    brightness: Brightness.light,
    child: child!,
  ),
  home: MinimalScaffold(
    padding: EdgeInsets.zero,
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

/// [child] under a larger text scale.
Widget _scaled(Widget child, [double scale = 1.3]) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child,
  ),
);

void main() {
  group('MinimalHitTarget', () {
    testWidgets('hands a 28 px strip its tap-floor targets', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The column holds the margin: only the strip hugs the pill.
              const SizedBox(height: 40),
              MinimalHitTarget(
                line: 28,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MinimalPressable(
                      onPressed: () => taps++,
                      semanticLabel: 'Pill',
                      child: const SizedBox(width: 60, height: 28),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      );
      final pill = tester.getRect(find.bySemanticsLabel('Pill'));
      await tester.tapAt(pill.topCenter - const Offset(0, 7));
      await tester.tapAt(pill.bottomCenter + const Offset(0, 7));
      expect(taps, 2);
    });

    testWidgets('without it, a hugging strip cuts the margin off', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              SizedBox(
                height: 28,
                child: MinimalPressable(
                  onPressed: () => taps++,
                  semanticLabel: 'Pill',
                  child: const SizedBox(width: 60, height: 28),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      );
      final pill = tester.getRect(find.bySemanticsLabel('Pill'));
      await tester.tapAt(pill.topCenter - const Offset(0, 7));
      expect(taps, 0);
    });
  });

  group('MinimalListTile', () {
    testWidgets('a leading control keeps its whole tap target', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          MinimalListSection(
            children: [
              MinimalListTile(
                title: const Text('Drink water'),
                leading: MinimalStatusIcon(
                  MinimalTaskStatus.todo,
                  semanticLabel: 'Drink water status',
                  onPressed: () => taps++,
                ),
                meta: const Text('10d'),
              ),
            ],
          ),
        ),
      );
      final glyph = tester.getCenter(
        find.bySemanticsLabel('Drink water status'),
      );
      // 19 px from the glyph's centre, inward, up and down: inside its
      // target (the tap floor), which stands on the start keyline and reaches
      // inward,
      // outside the 20 px content line.
      await tester.tapAt(glyph + const Offset(19, 0));
      await tester.tapAt(glyph - const Offset(0, 19));
      await tester.tapAt(glyph + const Offset(0, 19));
      expect(taps, 3);
    });

    testWidgets('below prints a widget line; metaWidth fixes the figure', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          MinimalListSection(
            children: [
              for (final meta in ['4d', '12d'])
                MinimalListTile(
                  key: ValueKey(meta),
                  title: Text('Row $meta'),
                  below: const Text('HAB-12'),
                  trailing: const SizedBox(key: Key('dots'), width: 40),
                  meta: Text(meta),
                  metaWidth: 30,
                  metaLabel: '$meta streak',
                ),
            ],
          ),
        ),
      );
      expect(find.text('HAB-12'), findsNWidgets(2));
      final dots = find.byKey(const Key('dots'));
      expect(tester.getTopLeft(dots.first).dx, tester.getTopLeft(dots.last).dx);
      expect(find.bySemanticsLabel('4d streak'), findsOneWidget);
    });

    testWidgets('a tappable row draws its focus ring inside its edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          MinimalListSection(
            children: [
              MinimalListTile(title: const Text('Meditate'), onTap: () {}),
            ],
          ),
        ),
      );
      final pressable = tester.widget<MinimalPressable>(
        find.byType(MinimalPressable),
      );
      expect(pressable.focusInside, isTrue);
    });
  });

  group('MinimalPressable semantics', () {
    testWidgets('selected and focusable land on the control node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Row(
            children: [
              MinimalIconButton(
                const Icon(LucideIcons.star),
                semanticLabel: 'Favourite',
                selected: true,
                onPressed: () {},
              ),
              MinimalPressable(
                onPressed: () {},
                focusable: false,
                semanticLabel: 'Segment',
                child: const SizedBox(width: 40, height: 40),
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Favourite')),
        matchesSemantics(
          label: 'Favourite',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasSelectedState: true,
          isSelected: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Segment')),
        matchesSemantics(
          label: 'Segment',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  // An on/off icon button says what Flutter's IconButton(isSelected:) says:
  // a button, selected or not, with no on/off switch state.
  testWidgets('an on/off icon button reads as IconButton(isSelected:)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Row(
          children: [
            for (final on in const [true, false]) ...[
              MinimalIconButton(
                const Icon(LucideIcons.star),
                semanticLabel: 'Minimal $on',
                selected: on,
                onPressed: () {},
              ),
              IconButton(
                key: ValueKey('Flutter $on'),
                icon: const Icon(Icons.star),
                isSelected: on,
                onPressed: () {},
              ),
            ],
          ],
        ),
      ),
    );
    for (final on in const [true, false]) {
      final minimal = tester
          .getSemantics(find.bySemanticsLabel('Minimal $on'))
          .getSemanticsData()
          .flagsCollection;
      final flutter = tester
          .getSemantics(find.byKey(ValueKey('Flutter $on')))
          .getSemanticsData()
          .flagsCollection;
      expect(flutter.isButton, isTrue);
      expect(flutter.isSelected, on ? Tristate.isTrue : Tristate.isFalse);
      expect(flutter.isToggled, Tristate.none);
      for (final (name, mine, theirs) in [
        ('button', minimal.isButton, flutter.isButton),
        ('selected', minimal.isSelected, flutter.isSelected),
        ('toggled', minimal.isToggled, flutter.isToggled),
        ('checked', minimal.isChecked, flutter.isChecked),
        ('enabled', minimal.isEnabled, flutter.isEnabled),
      ]) {
        expect(mine, theirs, reason: '$name, on: $on');
      }
    }
    handle.dispose();
  });

  group('MinimalSwitch labelled', () {
    testWidgets('a tap on the words flips it', (tester) async {
      var on = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.centerLeft,
              child: MinimalSwitch(
                value: on,
                label: const Text('Create another'),
                showLabel: true,
                onChanged: (v) => setState(() => on = v),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Create another'));
      await tester.pump();
      expect(on, isTrue);
    });
  });

  group('MinimalPropertyPill items', () {
    testWidgets('opens its own anchored menu', (tester) async {
      String group = 'Evening';
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => MinimalPropertyBar(
              pills: [
                MinimalPropertyPill(
                  icon: const Icon(LucideIcons.folder),
                  label: group,
                  name: 'Group',
                  hasValue: true,
                  items: [
                    for (final g in const ['Morning', 'Evening'])
                      MinimalMenuItem(
                        g,
                        selected: g == group,
                        onPressed: () => setState(() => group = g),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Evening'));
      await tester.pumpAndSettle();
      final pill = tester.getRect(find.bySemanticsLabel('Group, Evening'));
      final morning = tester.getRect(find.text('Morning'));
      expect(morning.top, greaterThan(pill.bottom));
      await tester.tap(find.text('Morning'));
      await tester.pumpAndSettle();
      expect(group, 'Morning');
    });
  });

  group('MinimalMenu', () {
    // The caps print the platform's symbols (a Mac's ⌘); a screen reader
    // hears the keys' names.
    testWidgets('prints a shortcut as key caps', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => MinimalMenu(
              semanticLabel: 'Actions',
              items: [
                MinimalMenuItem(
                  'Copy ID',
                  shortcut: const SingleActivator(
                    LogicalKeyboardKey.keyC,
                    meta: true,
                  ),
                  onPressed: () {},
                ),
              ],
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(MinimalKbd), findsNWidgets(2));
      expect(
        find.byWidgetPredicate((w) => w is MinimalKbd && w.keyLabel == '⌘'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'Shortcut Command\+C')),
        findsOneWidget,
      );
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('the text pill carries a disclosure chevron', (tester) async {
      await tester.pumpWidget(
        _app(
          MinimalMenu.button(
            const Icon(LucideIcons.calendarDays),
            text: const Text('Today'),
            semanticLabel: 'Date range',
            items: [MinimalMenuItem('Today', onPressed: () {})],
          ),
        ),
      );
      final icons = tester.widgetList<MinimalIcon>(find.byType(MinimalIcon));
      expect(icons.length, 2);
    });
  });

  group('MinimalPriorityIcon', () {
    testWidgets('announces the priority', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Row(
            children: [
              MinimalPriorityIcon(MinimalPriority.high),
              MinimalPriorityIcon(MinimalPriority.none),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('High priority'), findsOneWidget);
      expect(find.bySemanticsLabel('No priority'), findsOneWidget);
      handle.dispose();
    });
  });

  group('MinimalTable', () {
    testWidgets('a badge column grows with the text scale', (tester) async {
      await tester.pumpWidget(
        _app(
          _scaled(
            const MinimalTable(
              columns: [
                MinimalColumn('Name'),
                MinimalColumn('Status', width: 84, alignEnd: true),
              ],
              rows: [
                MinimalTableRow([
                  MinimalCell('Hanna'),
                  MinimalCell.badge('Ready', tone: MinimalTone.success),
                ]),
              ],
            ),
          ),
        ),
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('Ready'),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a pinned sortable header takes taps across its band', (
      tester,
    ) async {
      final sorted = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MinimalHost(
            light: _light,
            dark: _dark,
            brightness: Brightness.light,
            child: child!,
          ),
          home: MinimalScaffold(
            padding: EdgeInsets.zero,
            scroll: false,
            body: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
                MinimalTable.sliver(
                  columns: const [
                    MinimalColumn('#', width: 54, mono: true, sortable: true),
                    MinimalColumn('Customer'),
                  ],
                  onSort: (column, _) => sorted.add(column),
                  rows: const [
                    MinimalTableRow([
                      MinimalCell('1047'),
                      MinimalCell('Hanna'),
                    ]),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      // The pinned band stands the floor tall: its top row sorts.
      final header = tester.getRect(find.bySemanticsLabel('#, sort'));
      expect(header.height, MinimalLayout.tapTargets.touch.height);
      await tester.tapAt(header.topCenter + const Offset(0, 2));
      expect(sorted, [0]);
    });
  });

  group('MinimalBottomSheet footer', () {
    testWidgets('the actions drop under a long accessory', (tester) async {
      await tester.pumpWidget(
        _app(
          const MinimalBottomSheet(
            title: Text('New habit'),
            leading: MinimalSheetAction.cancel(Text('Cancel')),
            trailing: MinimalSheetAction(
              Text('Create habit'),
              isDefaultAction: true,
              onPressed: _confirm,
            ),
            accessory: MinimalSwitch(
              value: false,
              label: Text('Create another habit after this one'),
              showLabel: true,
            ),
            child: SizedBox(height: 40),
          ),
          width: 300,
        ),
      );
      expect(tester.takeException(), isNull);
      final accessory = tester.getRect(
        find.text('Create another habit after this one'),
      );
      final create = tester.getRect(find.text('Create habit'));
      expect(create.top, greaterThan(accessory.bottom));
    });
  });

  group('MinimalBottomSheet header', () {
    testWidgets('a lone title names the sheet; after a pill it is a crumb', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Column(
            children: [
              MinimalBottomSheet(
                title: Text('Filters'),
                child: SizedBox(height: 8),
              ),
              MinimalBottomSheet(
                title: Text('New habit'),
                subtitle: Text('Habits'),
                child: SizedBox(height: 8),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lone = tester.widget<Text>(find.text('Filters')).style;
      expect(lone?.color, _light.h3.color);
      expect(lone?.fontWeight, _light.h3.fontWeight);
      expect(lone?.fontSize, _light.h3.fontSize);
      final crumb = tester.widget<Text>(find.text('New habit')).style;
      expect(crumb?.color, _light.mutedForeground);
      expect(crumb?.fontSize, _light.bodySmall.fontSize);
    });
  });

  group('MinimalPreview under', () {
    testWidgets('a sheet stands over the page it was raised from', (
      tester,
    ) async {
      await tester.pumpWidget(
        MinimalPreview(
          light: _light,
          dark: _dark,
          brightness: Brightness.light,
          presentation: MinimalPresentation.sheet,
          tabs: const [
            MinimalNavItem(Icon(LucideIcons.calendarCheck), 'Today'),
            MinimalNavItem(Icon(LucideIcons.settings), 'Settings'),
          ],
          under: const MinimalScaffold(
            topBar: MinimalAppBar(title: 'Habit list'),
            body: SizedBox.shrink(),
          ),
          child: const MinimalScaffold(
            topBar: MinimalAppBar(title: 'New habit', subtitle: 'Habits'),
            body: SizedBox(height: 80),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Habit list'), findsOneWidget);
      expect(find.text('New habit'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    // The route under a preview's own app stands a modal barrier, which
    // hides from a screen reader whatever painted before it in its
    // semantics container: on material_ui's MaterialApp a preview took the
    // heading above it, and the page before that, out of the semantics.
    testWidgets('on a page, what stands before it stays with a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              const Text('Screens'),
              SizedBox(
                height: 400,
                child: MinimalPreview(
                  light: _light,
                  dark: _dark,
                  brightness: Brightness.light,
                  child: const MinimalScaffold(
                    topBar: MinimalAppBar(title: 'Today'),
                    body: SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Screens'), findsOneWidget);
      expect(find.bySemanticsLabel('Today'), findsWidgets);
      semantics.dispose();
    });
  });

  group('MinimalAppBar titleTrailing', () {
    testWidgets('stands a control beside a root title', (tester) async {
      await tester.pumpWidget(
        _app(
          MinimalAppBar(
            title: 'Orders',
            titleTrailing: MinimalMenu.button(
              const Icon(LucideIcons.calendarDays),
              text: const Text('Today'),
              semanticLabel: 'Date range',
              items: [MinimalMenuItem('Today', onPressed: () {})],
            ),
          ),
        ),
      );
      final title = tester.getRect(find.text('Orders'));
      final range = tester.getRect(find.text('Today'));
      expect(range.left, greaterThan(title.right));
    });
  });
}

/// A sheet's confirming action that does nothing here.
void _confirm() {}
