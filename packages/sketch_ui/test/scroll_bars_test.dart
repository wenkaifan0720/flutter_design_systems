// One scrollbar per scroll view (addendum 2, C2), on macOS, under SketchApp
// and under MaterialApp with SketchHost in its builder: a page's list, a
// scroll area, a menu, a select's and a combobox's options, a bottom sheet,
// a long dialog, a table and a tree. Every vertical scroll view that runs
// past its box shows exactly one bar, Sketch's pencil thumb (a scroll
// area's own thumb, or the scroll behaviour's), never Material's; a
// horizontal one shows none. With SKETCH_PROOF_OUT set it writes the counts
// there (scroll_bars.json) and a picture of the scroll area and the menu
// under each host. Sketch's calendar steps month by month: it has no year
// list to scroll; a tree lays its rows in a column, in the page's scroll
// view.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scrollbar;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

final String? _out = Platform.environment['SKETCH_PROOF_OUT'];

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : sketchRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

// The bars that paint [scrollable]: the scroll behaviour's (a RawScrollbar
// it builds round its viewport) and a scroll area's own thumb round it.
int _barsOf(Element scrollable) {
  var n = 0;
  void visit(Element e) {
    if (e.widget is Scrollable) return;
    if (e.widget is RawScrollbar) n++;
    e.visitChildren(visit);
  }

  scrollable.visitChildren(visit);
  var area = false;
  scrollable.visitAncestorElements((a) {
    if (a.widget is Scrollable) return false;
    if (a.widget is RawScrollArea) {
      area = true;
      return false;
    }
    return true;
  });
  return n + (area ? 1 : 0);
}

List<Widget> _lines(int n, String what) => [
  for (var i = 0; i < n; i++) Text('$what $i'),
];

typedef _Part = ({
  Widget Function(ScrollController scroll) body,
  Future<void> Function(WidgetTester tester) open,
});

Future<void> _none(WidgetTester tester) async {}

final _parts = <String, _Part>{
  'page list': (
    body: (_) =>
        SizedBox(height: 300, child: ListView(children: _lines(60, 'Note'))),
    open: _none,
  ),
  'scroll area': (
    body: (scroll) => SizedBox(
      height: 300,
      child: SketchScrollArea(
        controller: scroll,
        child: SingleChildScrollView(
          controller: scroll,
          child: ListBody(children: _lines(60, 'Line')),
        ),
      ),
    ),
    open: _none,
  ),
  'menu': (
    body: (_) => SketchMenu(
      items: [
        for (var i = 0; i < 40; i++)
          SketchMenuItem(label: 'Shelf $i', onPressed: () {}),
      ],
      builder: (context, toggle, open) =>
          SketchButton(onPressed: toggle, child: const Text('Move to')),
    ),
    open: (tester) async {
      await tester.tap(find.text('Move to'));
      await tester.pumpAndSettle();
    },
  ),
  'select': (
    body: (_) => SketchSelect<int>(
      labelText: 'Shelf',
      items: [
        for (var i = 0; i < 40; i++)
          SketchSelectItem(value: i, label: 'Shelf $i'),
      ],
      value: 0,
      onChanged: (_) {},
    ),
    open: (tester) async {
      await tester.tap(find.text('Shelf 0'));
      await tester.pumpAndSettle();
    },
  ),
  'combobox': (
    body: (_) => SketchCombobox<String>(
      labelText: 'Author',
      options: [for (var i = 0; i < 40; i++) 'Author $i'],
      onSelected: (_) {},
    ),
    open: (tester) async {
      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Au');
      await tester.pumpAndSettle();
    },
  ),
  'bottom sheet': (
    body: (_) => Builder(
      builder: (context) => SketchButton(
        onPressed: () => showSketchBottomSheet<void>(
          context: context,
          title: const Text('Sort by'),
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: _lines(60, 'Order'),
          ),
        ),
        child: const Text('Sort'),
      ),
    ),
    open: (tester) async {
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
    },
  ),
  'long dialog': (
    body: (_) => Builder(
      builder: (context) => SketchButton(
        onPressed: () => showSketchDialog<void>(
          context: context,
          builder: (context) => SketchDialog(
            title: const Text('Terms'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: _lines(80, 'Clause'),
            ),
          ),
        ),
        child: const Text('Read the terms'),
      ),
    ),
    open: (tester) async {
      await tester.tap(find.text('Read the terms'));
      await tester.pumpAndSettle();
    },
  ),
  'table': (
    body: (_) => SizedBox(
      height: 300,
      child: SingleChildScrollView(
        child: SketchTable(
          columns: const [
            SketchTableColumn('Book', flex: 2),
            SketchTableColumn('Author', flex: 2),
            SketchTableColumn('Pages', numeric: true),
          ],
          rows: [
            for (var i = 0; i < 40; i++) ['Book $i', 'Author $i', '${100 + i}'],
          ],
        ),
      ),
    ),
    open: _none,
  ),
  'tree': (
    // A tree lays its rows in a column: it scrolls in the page's scroll
    // view, whose bar is the scroll behaviour's.
    body: (_) => const SizedBox(
      height: 300,
      child: SingleChildScrollView(child: _Shelves()),
    ),
    open: _none,
  ),
};

class _Shelves extends StatefulWidget {
  const _Shelves();

  @override
  State<_Shelves> createState() => _ShelvesState();
}

class _ShelvesState extends State<_Shelves> {
  final _tree = SketchTreeController<String>(
    roots: [for (var i = 0; i < 30; i++) 'Shelf $i'],
    childrenOf: (n) =>
        !n.contains('/') ? ['$n / Novels', '$n / Poems'] : const [],
  )..expandAll();

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SketchTree<String>(controller: _tree, labelOf: (n) => n);
}

void main() {
  final counts = <Map<String, Object?>>[];
  setUpAll(() async {
    if (_out != null) await _loadFonts();
  });
  tearDownAll(() {
    final out = _out;
    if (out == null) return;
    Directory(out).createSync(recursive: true);
    File('$out/scroll_bars.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(counts));
  });

  for (final host in ['SketchApp', 'MaterialApp + SketchHost']) {
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets('$host: $name shows one bar a scroll view', (tester) async {
        tester.view
          ..physicalSize = const Size(390, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        final page = SketchScreen(
          scroll: false,
          topBar: const SketchAppBar(title: Text('Shelf')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.topCenter,
              child: part.body(scroll),
            ),
          ),
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('shot'),
            child: host == 'SketchApp'
                ? SketchApp(debugShowCheckedModeBanner: false, home: page)
                : MaterialApp(
                    debugShowCheckedModeBanner: false,
                    builder: (context, child) => SketchHost(child: child!),
                    home: page,
                  ),
          ),
        );
        await tester.pumpAndSettle();
        await part.open(tester);
        expect(
          find.byType(Scrollbar),
          findsNothing,
          reason: "never Material's",
        );
        final views = <Map<String, Object?>>[];
        for (final e in find.byType(Scrollable).evaluate()) {
          final state = (e as StatefulElement).state as ScrollableState;
          if (!state.position.hasContentDimensions) continue;
          final axis = axisDirectionToAxis(state.position.axisDirection);
          final runs = state.position.maxScrollExtent > 0;
          final bars = _barsOf(e);
          views.add({
            'axis': axis.name,
            'runsPast': runs,
            'extent': state.position.maxScrollExtent.round(),
            'bars': bars,
          });
          if (axis == Axis.vertical && runs) {
            expect(bars, 1, reason: '$name: one bar on a vertical scroll view');
          } else if (axis == Axis.horizontal) {
            expect(bars, 0, reason: '$name: no bar on a horizontal one');
          }
        }
        for (final bar in tester.widgetList<RawScrollbar>(
          find.byType(RawScrollbar),
        )) {
          expect(bar.shape, isNotNull, reason: "Sketch's pencil thumb");
        }
        counts.add({'host': host, 'part': name, 'scrollViews': views});
        expect(
          views.where((v) => v['axis'] == 'vertical' && v['runsPast'] == true),
          isNotEmpty,
          reason: '$name runs past its box, so its bar is tested',
        );
        final out = _out;
        if (out != null && (name == 'scroll area' || name == 'menu')) {
          // Scrolled a little under the pointer, so the thumb shows.
          final target = name == 'menu'
              ? tester.getCenter(find.text('Shelf 3'))
              : tester.getCenter(find.text('Line 3'));
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          addTearDown(mouse.removePointer);
          await mouse.addPointer(location: target);
          await tester.pump();
          await tester.sendEventToBinding(
            PointerScrollEvent(
              position: target,
              scrollDelta: const Offset(0, 80),
            ),
          );
          // The thumb fades in over 300 ms and stays 600 ms after the scroll.
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 300));
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('shot')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            Directory('$out/scroll').createSync(recursive: true);
            final file =
                '${host.startsWith('Sketch') ? 'sketchapp' : 'materialapp'}_'
                '${name.replaceAll(' ', '_')}.png';
            File('$out/scroll/$file')
                .writeAsBytesSync(png!.buffer.asUint8List());
            image.dispose();
          });
          await tester.pumpAndSettle();
        }
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
