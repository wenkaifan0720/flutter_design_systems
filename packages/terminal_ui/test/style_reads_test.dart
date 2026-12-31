// Every part reads each RawStyle slot that applies to what it draws, as
// Material's parts do: the part's `style`, then its theme style, then
// Terminal's own drawing. For each part, each slot it reads changes its
// drawing, and its theme style draws exactly as the parameter does. (The
// control families' sizes, targets and mirroring: style_slots_test.)
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

typedef _Part = ({
  String name,
  Widget Function(TermStyle? style) build,
  TermComponentThemes Function(TermStyle style) themed,
  Set<String> slots,
});

// The slots each part reads, from the style-reads audit (padding, words,
// size and edge; colours have their own tests).
final List<_Part> _parts = [
  (
    name: 'pane',
    build: (s) => TermPane(
      title: const Text('logs'),
      style: s,
      child: const Text('ok then'),
    ),
    themed: (s) => TermComponentThemes(pane: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'dialog',
    build: (s) => TermDialog(
      title: const Text('delete?'),
      content: const Text('the run goes'),
      style: s,
    ),
    themed: (s) => TermComponentThemes(dialog: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'sheet',
    build: (s) => TermSheet(
      title: const Text('runs'),
      style: s,
      child: const Text('ok then'),
    ),
    themed: (s) => TermComponentThemes(sheet: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'side sheet',
    build: (s) => SizedBox(
      width: 300,
      height: 200,
      child: TermSideSheet(
        title: const Text('runs'),
        style: s,
        child: const Text('ok then'),
      ),
    ),
    themed: (s) => TermComponentThemes(sheet: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'command palette',
    build: (s) => SizedBox(
      width: 360,
      child: TermCommandPalette(
        commands: [
          RawCommand(label: 'deploy', onPressed: () {}),
          RawCommand(label: 'rerun', onPressed: () {}),
        ],
        maxLines: 4,
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(menu: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'banner',
    build: (s) => SizedBox(
      width: 360,
      child: TermBanner(message: const Text('disk almost full'), style: s),
    ),
    themed: (s) => TermComponentThemes(banner: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'empty state',
    build: (s) => SizedBox(
      width: 360,
      child: TermEmptyState(title: const Text('no runs yet'), style: s),
    ),
    themed: (s) => TermComponentThemes(emptyState: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'list tile',
    build: (s) => SizedBox(
      width: 360,
      child: TermListTile(
        title: const Text('atlas-api'),
        onTap: () {},
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(listTile: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'section header',
    build: (s) => SizedBox(
      width: 360,
      child: TermSectionHeader(title: const Text('recent'), style: s),
    ),
    themed: (s) => TermComponentThemes(sectionHeader: s),
    slots: const {'minimumSize', 'textStyle'},
  ),
  (
    name: 'disclosure',
    build: (s) => SizedBox(
      width: 360,
      child: TermDisclosure(
        title: const Text('details'),
        initiallyExpanded: true,
        style: s,
        child: const Text('more here'),
      ),
    ),
    themed: (s) => TermComponentThemes(disclosure: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'table',
    build: (s) => SizedBox(
      width: 360,
      child: TermTable(
        columns: const [
          TermColumn(label: 'run', cols: 6),
          TermColumn(label: 'took', cols: 7),
        ],
        rows: const [
          [Text('#1'), Text('2m')],
          [Text('#2'), Text('3m')],
        ],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(table: s),
    slots: const {'side', 'shape', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'timeline',
    build: (s) => SizedBox(
      width: 360,
      child: TermTimeline(
        entries: const [
          TermTimelineEntry(time: '14:02', title: Text('build passed')),
          TermTimelineEntry(time: '14:05', title: Text('deploy')),
        ],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(timeline: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'description list',
    build: (s) => SizedBox(
      width: 360,
      child: TermDescriptionList(
        items: const [('branch', 'main'), ('took', '2m')],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(descriptionList: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'divider',
    build: (s) => SizedBox(
      width: 360,
      child: TermDivider(label: const Text('today'), style: s),
    ),
    themed: (s) => TermComponentThemes(divider: s),
    slots: const {'side', 'shape', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'top bar',
    build: (s) => SizedBox(
      width: 360,
      child: TermTopBar(title: const Text('atlas-api'), style: s),
    ),
    themed: (s) => TermComponentThemes(topBar: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'status line',
    build: (s) => SizedBox(
      width: 360,
      child: TermStatusLine(
        segments: const [TermStatusSegment('main'), TermStatusSegment('ok')],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(statusLine: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'breadcrumb',
    build: (s) => TermBreadcrumb(
      crumbs: [
        (label: '~', onPressed: () {}),
        (label: 'runs', onPressed: null),
      ],
      style: s,
    ),
    themed: (s) => TermComponentThemes(breadcrumb: s),
    slots: const {'textStyle'},
  ),
  (
    name: 'pagination',
    build: (s) =>
        TermPagination(page: 2, pageCount: 4, onChanged: (_) {}, style: s),
    themed: (s) => TermComponentThemes(pagination: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'page dots',
    build: (s) => TermPageDots(count: 3, index: 1, onChanged: (_) {}, style: s),
    themed: (s) => TermComponentThemes(pagination: s),
    slots: const {'minimumSize', 'textStyle'},
  ),
  (
    name: 'side bar',
    build: (s) => SizedBox(
      width: 240,
      height: 200,
      child: TermSideBar(
        title: const Text('atlas'),
        destinations: const [
          TermNavigationDestination(label: Text('runs')),
          TermNavigationDestination(label: Text('logs')),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(sideBar: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'navigation rail',
    build: (s) => SizedBox(
      height: 200,
      child: TermNavigationRail(
        destinations: const [
          TermNavigationDestination(label: Text('runs')),
          TermNavigationDestination(label: Text('logs')),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(sideBar: s),
    slots: const {'side', 'shape', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'menu bar',
    build: (s) => SizedBox(
      width: 360,
      child: TermMenuBar(
        menus: [
          RawMenuEntry(
            label: 'run',
            children: [RawMenuEntry(label: 'rerun', onPressed: () {})],
          ),
        ],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(menuBar: s),
    slots: const {'side', 'shape', 'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'meter',
    build: (s) => SizedBox(
      width: 360,
      child: TermMeter(value: 0.7, label: const Text('disk'), style: s),
    ),
    themed: (s) => TermComponentThemes(meter: s),
    slots: const {'minimumSize', 'textStyle'},
  ),
  (
    name: 'progress bar',
    build: (s) =>
        SizedBox(width: 360, child: TermProgressBar(value: 0.4, style: s)),
    themed: (s) => TermComponentThemes(progress: s),
    slots: const {'minimumSize', 'textStyle'},
  ),
  (
    name: 'spinner',
    build: (s) => TermSpinner(style: s),
    themed: (s) => TermComponentThemes(spinner: s),
    slots: const {'minimumSize'},
  ),
  (
    name: 'skeleton',
    build: (s) => TermSkeleton(cols: 20, style: s),
    themed: (s) => TermComponentThemes(skeleton: s),
    slots: const {'minimumSize'},
  ),
  (
    name: 'status view',
    build: (s) => SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TermStatusView(
            status: TermStatus.error,
            title: const Text('no answer'),
            style: s,
          ),
        ],
      ),
    ),
    themed: (s) => TermComponentThemes(emptyState: s),
    slots: const {'minimumSize', 'textStyle'},
  ),
  (
    name: 'color picker',
    build: (s) => SizedBox(
      width: 360,
      child: TermColorPicker(
        controller: _forThisTest(RawColorController(const Color(0xFF3FB8C9))),
        lines: 6,
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(colorPicker: s),
    slots: const {'padding', 'minimumSize', 'textStyle'},
  ),
  (
    name: 'bar chart',
    build: (s) => SizedBox(
      width: 360,
      child: TermBarChart(bars: const [('api', 42), ('web', 18)], style: s),
    ),
    themed: (s) => TermComponentThemes(chart: s),
    slots: const {'minimumSize', 'textStyle'},
  ),
  (
    name: 'line chart',
    build: (s) => SizedBox(
      width: 360,
      child: TermLineChart(
        lines: 6,
        series: const [
          TermSeries(label: 'p95', values: [120, 135, 128, 160]),
        ],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(chart: s),
    slots: const {'padding', 'minimumSize'},
  ),
  (
    name: 'area chart',
    build: (s) => SizedBox(
      width: 360,
      child: TermAreaChart(
        lines: 6,
        series: const [
          TermSeries(label: 'req', values: [4, 9, 7, 12]),
        ],
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(chart: s),
    slots: const {'padding', 'minimumSize'},
  ),
  (
    name: 'reorderable list',
    build: (s) => SizedBox(
      width: 360,
      child: TermReorderableList<String>(
        items: const ['a', 'b'],
        onReorder: (_, _) {},
        labelOf: (v) => v,
        shrinkWrap: true,
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(listTile: s),
    slots: const {'side', 'shape', 'minimumSize', 'textStyle'},
  ),
];

const BorderSide _side = BorderSide(color: Color(0xFFE3C46F), width: 3);

// One app's value for each slot, set alone.
final Map<String, TermStyle> _one = {
  'padding': TermStyle.from(padding: const EdgeInsets.all(10)),
  'textStyle': TermStyle.from(
    textStyle: const TextStyle(fontSize: 22, letterSpacing: 4),
  ),
  'side': TermStyle.from(side: _side),
  'shape': TermStyle.from(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
    side: _side,
  ),
};

// An app's whole style: every slot above at once.
final TermStyle _app = TermStyle.from(
  padding: const EdgeInsets.all(10),
  textStyle: const TextStyle(letterSpacing: 4),
  minimumSize: const Size(0, 64),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(14)),
  ),
  side: _side,
);

const Key _shot = Key('shot');
const Key _screen = Key('screen');

// A fresh app each time, so no part carries its state (a spinner's frame, a
// spring) from one pump to the next.
Widget _host(Widget child, {TermThemeData? theme}) => RepaintBoundary(
  key: _screen,
  child: WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: termPages,
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    home: TermTheme(
      data: theme ?? TermThemeData.dark(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(0xFF101418),
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: RepaintBoundary(key: _shot, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _pump(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump(const Duration(seconds: 1));
}

typedef _Shot = ({ByteData bytes, int width, int height});

Future<_Shot> _pixels(WidgetTester tester, {Key key = _shot}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final shot = (bytes: bytes, width: image.width, height: image.height);
    image.dispose();
    return shot;
  }))!;
}

/// The share of pixels that differ between [a] and [b], or 1 when their
/// sizes differ.
double _apart(_Shot a, _Shot b) {
  if (a.width != b.width || a.height != b.height) return 1;
  var off = 0;
  for (var i = 0; i < a.width * a.height * 4; i += 4) {
    var d = 0;
    for (var c = 0; c < 4; c++) {
      d += (a.bytes.getUint8(i + c) - b.bytes.getUint8(i + c)).abs();
    }
    if (d > 24) off++;
  }
  return off / (a.width * a.height);
}

// Slots drawn only on the row a drag has lifted: tested mid-drag below.
const Map<String, Set<String>> _liftedOnly = {
  'reorderable list': {'side', 'shape'},
};

Widget _list(TermStyle? style) => SizedBox(
  width: 360,
  child: TermReorderableList<String>(
    items: const ['a', 'b', 'c'],
    onReorder: (_, _) {},
    labelOf: (v) => v,
    shrinkWrap: true,
    style: style,
  ),
);

Future<_Shot> _lifted(WidgetTester tester, TermStyle? style) async {
  await _pump(tester, _host(_list(style)));
  final drag = await tester.startGesture(
    tester.getCenter(find.text('≡').first),
  );
  // Held (a finger's lift) and moved past the slop (a pointer's drag).
  await tester.pump(const Duration(milliseconds: 700));
  await drag.moveBy(const Offset(0, 24));
  await tester.pump();
  await drag.moveBy(const Offset(0, 4));
  await tester.pump(const Duration(seconds: 1));
  // The lifted row stands in the overlay, over the whole screen.
  final shot = await _pixels(tester, key: _screen);
  await drag.up();
  await tester.pumpAndSettle();
  return shot;
}

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  setUpAll(loadFaces);

  for (final slot in ['side', 'shape']) {
    testWidgets('reorderable list: $slot draws round the lifted row', (
      tester,
    ) async {
      final plain = await _lifted(tester, null);
      final given = await _lifted(tester, _one[slot]);
      expect(_apart(plain, given), greaterThan(0.002));
    });
  }

  for (final part in _parts) {
    group(part.name, () {
      for (final slot in part.slots.difference(_liftedOnly[part.name] ?? {})) {
        testWidgets('$slot changes its drawing', (tester) async {
          await _pump(tester, _host(part.build(null)));
          final plain = await _pixels(tester);
          // A size: taller than the part (or each of its items) draws.
          final style =
              _one[slot] ??
              TermStyle.from(
                minimumSize: Size(
                  0,
                  tester.getSize(find.byKey(_shot)).height + 40,
                ),
              );
          await _pump(tester, _host(part.build(style)));
          final given = await _pixels(tester);
          expect(_apart(plain, given), greaterThan(0.002));
        });
      }

      testWidgets('the theme style draws as the parameter does', (
        tester,
      ) async {
        await _pump(tester, _host(part.build(_app)));
        final given = await _pixels(tester);
        await _pump(
          tester,
          _host(
            part.build(null),
            theme: TermThemeData.dark().copyWith(components: part.themed(_app)),
          ),
        );
        final themed = await _pixels(tester);
        expect(_apart(given, themed), 0);
      });
    });
  }
}
