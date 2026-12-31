// With solid glass (the theme's opaqueMaterials, or the platform's high contrast) nothing behind a part shows through
// where its words stand: also in the parts whose glass is a wash laid straight on the page. Each is drawn over two pages
// of different colours, and what stands round its words must be the same over both.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

const _pages = [Color(0xFF8A2030), Color(0xFF1F6B4A)];

final _stock = RawDataTableController<(String, int)>(
  rows: const [('Paper', 4), ('Ink', 7)],
  rowKey: (item) => item.$1,
  columns: const [
    RawDataColumn(id: 'item', label: 'Item'),
    RawDataColumn(id: 'units', label: 'Units', numeric: true),
  ],
);

/// Each part with a word of it that stands on its glass.
final Map<String, (Widget, String)> _parts = {
  'toolbar': (
    FrostedButtonGroup(
      items: [
        FrostedButtonGroupItem(label: const Text('Out'), onPressed: () {}),
        FrostedButtonGroupItem(label: const Text('In'), onPressed: () {}),
      ],
    ),
    'Out',
  ),
  'tabs': (
    FrostedTabBar(
      tabs: const [Text('Overview'), Text('Activity')],
      selectedIndex: 0,
      onChanged: (_) {},
    ),
    'Overview',
  ),
  'toggle group': (
    FrostedToggleGroup<String>(
      segments: const [
        FrostedButtonSegment('list', Text('List')),
        FrostedButtonSegment('grid', Text('Grid')),
      ],
      selected: const {'list'},
      onSelectionChanged: (_) {},
    ),
    'Grid',
  ),
  'table': (
    const FrostedTable(
      columns: [FrostedTableColumn(Text('Item'))],
      rows: [
        ['Paper'],
      ],
    ),
    'Paper',
  ),
  'data table': (
    FrostedDataTable<(String, int)>(
      controller: _stock,
      cellBuilder: (context, item, column) =>
          Text(column.id == 'item' ? item.$1 : '${item.$2}'),
    ),
    'Paper',
  ),
  'navigation rail': (
    SizedBox(
      height: 300,
      child: FrostedNavigationRail(
        items: const [
          FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
          FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    ),
    'Search',
  ),
  'pagination': (
    FrostedPagination(pageCount: 3, selectedIndex: 0, onChanged: (_) {}),
    '1',
  ),
  'menu bar': (
    FrostedMenuBar(
      menus: [
        RawMenuEntry(
          label: 'Edit',
          children: [RawMenuEntry(label: 'Undo', onPressed: () {})],
        ),
      ],
    ),
    'Edit',
  ),
  'keyboard key': (const FrostedKbd('Esc'), 'Esc'),
  'time picker': (
    FrostedTimePicker(
      value: const FrostedTime(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
    '30',
  ),
  'split button': (
    FrostedSplitButton(
      glass: true,
      label: const Text('Save'),
      onPressed: () {},
      actions: [
        FrostedSplitAction(label: const Text('Copy'), onPressed: () {}),
      ],
    ),
    'Save',
  ),
};

Future<ByteData> _over(
  WidgetTester tester,
  FrostedThemeData theme,
  Color page,
  Widget part, {
  bool contrast = false,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    FrostedApp(
      theme: theme,
      darkTheme: theme,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(highContrast: contrast),
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: page,
              child: Center(child: SizedBox(width: 380, child: part)),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final data = await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return data!;
}

void main() {
  tearDownAll(_stock.dispose);
  for (final MapEntry(key: name, value: (part, word)) in _parts.entries) {
    testWidgets('$name lets nothing through with solid glass', (tester) async {
      tester.view.physicalSize = const Size(440, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final brightness in Brightness.values) {
        final theme = FrostedThemeData.opal(brightness);
        for (final contrast in [false, true]) {
          final given = theme.copyWith(opaqueMaterials: !contrast);
          final one = await _over(
            tester,
            given,
            _pages.first,
            part,
            contrast: contrast,
          );
          final two = await _over(
            tester,
            given,
            _pages.last,
            part,
            contrast: contrast,
          );
          // The word and 2 px round it: the test font fills the word's own box.
          final at = tester.getRect(find.text(word).first).inflate(2);
          var most = 0;
          for (var y = at.top.ceil(); y < at.bottom.floor(); y++) {
            for (var x = at.left.ceil(); x < at.right.floor(); x++) {
              for (var c = 0; c < 3; c++) {
                final i = (y * 440 + x) * 4 + c;
                final d = (one.getUint8(i) - two.getUint8(i)).abs();
                if (d > most) most = d;
              }
            }
          }
          expect(
            most,
            lessThan(3),
            reason:
                '$name, ${brightness.name}, '
                '${contrast ? 'high contrast' : 'opaqueMaterials'}',
          );
        }
      }
    });
  }
}
