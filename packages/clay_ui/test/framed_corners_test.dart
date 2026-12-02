// Fills inside a framed group take the group's outer corners: under the
// roundest corners (Puffy toy's, 1.5 times Clay's) and under bevelled ones,
// the first and the last cell of each group, chosen, held or lit, stay
// inside the frame's outline, by day and by night, left to right and right
// to left (goldens/framed_corners, at device pixel ratio 2).
library;

import 'dart:convert';
import 'dart:io';

import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : clayRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

ClayThemeData _round(Brightness brightness) {
  const own = ClayThemeData.defaultShapeScheme;
  final c = own.corners;
  return ClayThemeData.clay(brightness).copyWith(
    shapeScheme: own.copyWith(
      depth: 1.6,
      corners: c.copyWith(
        extraSmall: c.extraSmall * 1.5,
        small: c.small * 1.5,
        medium: c.medium * 1.5,
        large: c.large * 1.5,
        extraLarge: c.extraLarge * 1.5,
      ),
    ),
  );
}

ClayThemeData _bevel(Brightness brightness) {
  const own = ClayThemeData.defaultShapeScheme;
  return ClayThemeData.clay(brightness).copyWith(
    shapeScheme: own.copyWith(
      corners: own.corners.copyWith(style: RawCornerStyle.bevel),
    ),
  );
}

const _words = ['All', 'Music', 'Talks', 'Film'];

class _Table extends StatefulWidget {
  const _Table({required this.last});

  final bool last;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  late final ClayTableController<String> _table = ClayTableController<String>(
    rows: const ['Low Tide', 'Field Notes', 'Static Bloom'],
    columns: const [
      ClayDataColumn(id: 'title', label: 'Title'),
      ClayDataColumn(id: 'hall', label: 'Hall'),
    ],
  );

  @override
  void initState() {
    super.initState();
    _table.toggle(widget.last ? 'Static Bloom' : 'Low Tide');
  }

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    child: ClayDataTable<String>(
      controller: _table,
      cell: (row, column) => column == 'title' ? row : 'Hall 4',
    ),
  );
}

typedef _Case = ({
  String id,
  double height,
  Widget Function(bool last) build,
  // Where fingers hold down: a cell of the first group and of the last.
  List<Offset> Function(WidgetTester tester, TextDirection direction)? held,
});

Rect _boxOf(WidgetTester tester, Type type, int i) =>
    tester.getRect(find.byType(type).at(i));

final _cases = <_Case>[
  (
    id: 'segmented',
    height: 220,
    build: (last) => ClaySegmentedButton<String>(
      segments: [for (final w in _words) ClaySegment(value: w, label: Text(w))],
      selected: last ? 'Film' : 'All',
      onChanged: (_) {},
      expanded: false,
    ),
    held: null,
  ),
  (
    id: 'tabs',
    height: 220,
    build: (last) => ClayTabBar(
      tabs: [for (final w in _words) Text(w)],
      selectedIndex: last ? 3 : 0,
      onTap: (_) {},
      expand: false,
    ),
    held: null,
  ),
  (
    id: 'toggles',
    height: 220,
    build: (last) => ClayToggleGroup<String>(
      toggles: [for (final w in _words) ClayToggle(value: w, label: Text(w))],
      selected: {last ? 'Film' : 'All'},
      onSelectionChanged: (_) {},
    ),
    held: null,
  ),
  (
    id: 'button_group',
    height: 220,
    build: (last) => ClayButtonGroup(
      items: [
        for (final w in _words)
          ClayButtonGroupItem(label: Text(w), onPressed: () {}),
      ],
    ),
    held: (tester, _) => [
      tester.getCenter(find.text('All').first),
      tester.getCenter(find.text('Film').last),
    ],
  ),
  (
    id: 'pagination',
    height: 220,
    build: (last) =>
        ClayPagination(page: last ? 5 : 1, pageCount: 5, onPageChanged: (_) {}),
    held: (tester, direction) {
      final rtl = direction == TextDirection.rtl;
      final first = _boxOf(tester, ClayPagination, 0);
      final last = _boxOf(tester, ClayPagination, 1);
      return [
        Offset(rtl ? first.left + 20 : first.right - 20, first.center.dy),
        Offset(rtl ? last.right - 20 : last.left + 20, last.center.dy),
      ];
    },
  ),
  (
    id: 'list_group',
    height: 520,
    build: (last) => ClayGroup(
      children: [
        ClayListTile(
          title: const Text('Low Tide'),
          selected: !last,
          onTap: () {},
        ),
        ClayListTile(title: const Text('Field Notes'), onTap: () {}),
        ClayListTile(
          title: const Text('Static Bloom'),
          selected: last,
          onTap: () {},
        ),
      ],
    ),
    held: null,
  ),
  (id: 'table', height: 600, build: (last) => _Table(last: last), held: null),
  (
    id: 'menu',
    height: 460,
    build: (last) => Builder(
      builder: (context) => clayMenuPanel(context, [
        ClayMenuRow(
          label: const Text('Share'),
          states: {
            if (!last) ...{WidgetState.hovered, WidgetState.focused},
          },
        ),
        const ClayMenuRow(label: Text('Copy link'), states: {}),
        ClayMenuRow(
          label: const Text('Delete'),
          states: {
            if (last) ...{WidgetState.hovered, WidgetState.focused},
          },
        ),
      ], width: 220),
    ),
    held: null,
  ),
  (
    id: 'calendar',
    height: 1000,
    build: (last) => ClayCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2026, 12, 31),
      // Sunday 1 November opens its month's grid; Saturday 31 October
      // closes its month's.
      selectedDate: last ? DateTime(2026, 10, 31) : DateTime(2026, 11),
      currentDate: DateTime(2026, 6, 15),
      onDateChanged: (_) {},
    ),
    held: null,
  ),
];

void main() {
  setUpAll(_loadFonts);

  for (final (shape, themeOf) in [('round', _round), ('bevel', _bevel)]) {
    for (final c in _cases) {
      for (final direction in TextDirection.values) {
        for (final brightness in Brightness.values) {
          final name = '${shape}_${c.id}_${direction.name}_${brightness.name}';
          testWidgets(
            '$name keeps its fills inside the frame',
            (tester) async {
              tester.view.physicalSize = Size(440, c.height) * 2;
              tester.view.devicePixelRatio = 2;
              addTearDown(tester.view.reset);
              final theme = themeOf(brightness);
              await tester.pumpWidget(
                ClayApp(
                  debugShowCheckedModeBanner: false,
                  theme: theme,
                  darkTheme: theme,
                  brightness: brightness,
                  home: Directionality(
                    textDirection: direction,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.topStart,
                            child: c.build(false),
                          ),
                          const SizedBox(height: 28),
                          Align(
                            alignment: AlignmentDirectional.topStart,
                            child: c.build(true),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final held = <TestGesture>[];
              for (final at
                  in c.held?.call(tester, direction) ?? const <Offset>[]) {
                held.add(await tester.startGesture(at));
              }
              await tester.pumpAndSettle();
              await expectLater(
                find.byType(WidgetsApp).first,
                matchesGoldenFile('goldens/framed_corners/$name.png'),
              );
              for (final g in held) {
                await g.up();
              }
              await tester.pumpAndSettle();
            },
            skip: !_recorded,
            tags: const ['goldens'],
          );
        }
      }
    }
  }
}
