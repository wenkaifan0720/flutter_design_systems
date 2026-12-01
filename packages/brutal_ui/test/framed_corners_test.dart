// Fills inside a framed group take the group's outer corners: under a
// rounded theme (16 px corners, as the Pop sticker preset's), the first and
// the last cell of each group, chosen, pressed or lit, stay inside the
// frame's outline, by day and by night, left to right and right to left
// (goldens/framed_corners, at device pixel ratio 2).
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:brutal_ui/brutal_ui.dart';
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
      family.startsWith('packages/') ? family : brutalRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

BrutalThemeData _rounded(Brightness brightness) {
  final base = brightness == Brightness.dark
      ? BrutalThemeData.dark()
      : BrutalThemeData.light();
  const pill = BrutalStyle(shape: WidgetStatePropertyAll(StadiumBorder()));
  return base.copyWith(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadow: const BrutalShadow(
      offset: Offset(6, 6),
      fill: BrutalShadowFill.hatched,
      weight: 3,
    ),
    press: BrutalPress.lift,
    lettering: BrutalLettering.asWritten,
    filledButtonStyle: pill,
    framedButtonStyle: pill,
    chipStyle: pill,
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
  late final BrutalTableController<String> _table =
      BrutalTableController<String>(
        rows: const ['Low Tide', 'Field Notes', 'Static Bloom'],
        columns: const [
          BrutalDataColumn(id: 'title', label: 'Title'),
          BrutalDataColumn(id: 'hall', label: 'Hall'),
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
    height: 220,
    child: BrutalDataTable<String>(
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

final _cases = <_Case>[
  (
    id: 'segmented',
    height: 200,
    build: (last) => BrutalSegmentedButton<String>(
      segments: [
        for (final w in _words) BrutalSegment(value: w, label: Text(w)),
      ],
      value: last ? 'Film' : 'All',
      onChanged: (_) {},
      expand: false,
    ),
    held: null,
  ),
  (
    id: 'tabs',
    height: 200,
    build: (last) => BrutalTabBar(
      tabs: [for (final w in _words) Text(w)],
      selectedIndex: last ? 3 : 0,
      onTap: (_) {},
      expand: false,
    ),
    held: null,
  ),
  (
    id: 'toggles',
    height: 200,
    build: (last) => BrutalToggleGroup<String>(
      options: _words,
      selected: {last ? 'Film' : 'All'},
      onSelectionChanged: (_) {},
      labelOf: (w) => w,
    ),
    held: null,
  ),
  (
    id: 'button_group',
    height: 200,
    build: (last) => BrutalButtonGroup(
      items: [
        for (final w in _words)
          BrutalButtonGroupItem(label: Text(w), onPressed: () {}),
      ],
    ),
    held: (tester, _) => [
      tester.getCenter(find.text('All').first),
      tester.getCenter(find.text('Film').last),
    ],
  ),
  (
    id: 'pagination',
    height: 200,
    build: (last) => BrutalPagination(
      page: last ? 5 : 1,
      pageCount: 5,
      onPageChanged: (_) {},
    ),
    // Next held on the first page, back on the last: the strip's end cells.
    held: (tester, direction) {
      Rect strip(int i) => tester.getRect(
        find
            .descendant(
              of: find.byType(BrutalPagination).at(i),
              matching: find.byType(BrutalSurface),
            )
            .first,
      );
      final rtl = direction == TextDirection.rtl;
      final first = strip(0), last = strip(1);
      return [
        Offset(rtl ? first.left + 16 : first.right - 16, first.center.dy),
        Offset(rtl ? last.right - 16 : last.left + 16, last.center.dy),
      ];
    },
  ),
  (
    id: 'list_group',
    height: 520,
    build: (last) => BrutalListGroup(
      children: [
        BrutalListTile(
          title: const Text('Low Tide'),
          selected: !last,
          onTap: () {},
        ),
        BrutalListTile(title: const Text('Field Notes'), onTap: () {}),
        BrutalListTile(
          title: const Text('Static Bloom'),
          selected: last,
          onTap: () {},
        ),
      ],
    ),
    held: null,
  ),
  (id: 'table', height: 560, build: (last) => _Table(last: last), held: null),
  (
    id: 'menu',
    height: 440,
    build: (last) => BrutalMenuPanel(
      children: [
        BrutalMenuRow(
          label: const Text('Share'),
          states: {if (!last) WidgetState.selected},
        ),
        const BrutalMenuRow(label: Text('Copy link'), states: {}),
        BrutalMenuRow(
          label: const Text('Delete'),
          states: {if (last) WidgetState.selected},
        ),
      ],
    ),
    held: null,
  ),
  (
    id: 'calendar',
    height: 1000,
    build: (last) => BrutalCalendar(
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

  for (final c in _cases) {
    for (final direction in TextDirection.values) {
      for (final brightness in Brightness.values) {
        final name = '${c.id}_${direction.name}_${brightness.name}';
        testWidgets(
          '$name keeps its fills inside the frame',
          (tester) async {
            tester.view.physicalSize = Size(420, c.height) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            final theme = _rounded(brightness);
            await tester.pumpWidget(
              BrutalApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                darkTheme: theme,
                brightness: brightness,
                home: Directionality(
                  textDirection: direction,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.topStart,
                          child: c.build(false),
                        ),
                        const SizedBox(height: 24),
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
