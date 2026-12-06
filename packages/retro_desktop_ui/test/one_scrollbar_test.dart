// One scrollbar to a scroll view (addendum C2): on a desktop, every scrollable part shows exactly one bar, the look's,
// under RetroDesktopApp and under MaterialApp with RetroDesktopHost: an app's own list (the theme's scroll behaviour),
// the scroll area (its view's bar is the area's alone, the app's turned off by the look as ui_core 1.0.1 does), a long window body, a
// text area, the tables and the tree (as tall as their rows, in the page's scroll), a menu, a select's list, a
// combobox's, the side sheet, the sheet at the foot, a long dialog and the date picker (a month at a time: nothing
// scrolls). A bar is a RawScrollbar (Material's and Cupertino's are kinds of it) or a RawScrollArea with nothing
// but the scroll view between them.
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(String host, Widget home) => host == 'RetroDesktopApp'
    ? RetroDesktopApp(
        brightness: Brightness.light,
        debugShowCheckedModeBanner: false,
        home: home,
      )
    : MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (context, child) =>
            RetroDesktopHost(brightness: Brightness.light, child: child!),
        home: home,
      );

// Each scroll view with somewhere to go, and how many bars draw over it.
Map<String, int> _bars(WidgetTester tester) {
  final out = <String, int>{};
  var i = 0;
  for (final element in find.byType(Scrollable).evaluate()) {
    final state = (element as StatefulElement).state as ScrollableState;
    final position = state.position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      continue;
    }
    // A field's one line scrolls with its caret, never with a bar, as Flutter's do.
    if (element.findAncestorWidgetOfExactType<EditableText>()?.maxLines == 1) {
      continue;
    }
    var bars = 0;
    // The bar a scroll behaviour builds stands inside the Scrollable, around what it scrolls.
    void inside(Element at) => at.visitChildElements((child) {
      final widget = child.widget;
      if (widget is Scrollable) return;
      if (widget is RawScrollbar) bars++;
      if (child.renderObject is RenderAbstractViewport) return;
      inside(child);
    });
    inside(element);
    // The bar a part puts round its scroll view stands outside it, with no other scroll view between.
    element.visitAncestorElements((above) {
      final widget = above.widget;
      if (widget is Scrollable) return false;
      if (widget is RawScrollbar || widget is RawScrollArea) bars++;
      return true;
    });
    out['${state.widget.axis.name} ${i++} (${state.widget.controller?.runtimeType ?? 'own'})'] =
        bars;
  }
  return out;
}

const _many = 60;

final _words = [for (var i = 0; i < _many; i++) 'Book $i'];

// The parts, each placed (or opened) so that it scrolls.
final Map<String, Future<void> Function(WidgetTester tester, String host)>
_parts = {
  'an app\'s own ListView': (tester, host) async {
    await tester.pumpWidget(
      _host(host, ListView(children: [for (final w in _words) Text(w)])),
    );
  },
  'RetroDesktopScrollArea': (tester, host) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _host(
        host,
        Center(
          child: SizedBox(
            width: 300,
            height: 240,
            child: RetroDesktopScrollArea(
              controller: scroll,
              child: ListView(
                controller: scroll,
                children: [for (final w in _words) Text(w)],
              ),
            ),
          ),
        ),
      ),
    );
  },
  'a long window (RetroDesktopScaffold)': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        RetroDesktopScaffold(
          appBar: const RetroDesktopAppBar(title: Text('Books')),
          body: RetroDesktopSections(
            children: [
              for (final w in _words) RetroDesktopListTile(title: Text(w)),
            ],
          ),
        ),
      ),
    );
  },
  'RetroDesktopTextArea': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Center(
          child: SizedBox(
            width: 320,
            child: RetroDesktopTextArea(
              labelText: 'Notes',
              lines: 4,
              initialValue: _words.join('\n'),
            ),
          ),
        ),
      ),
    );
  },
  'RetroDesktopDataTable': (tester, host) async {
    final rows = RawDataTableController<Map<String, String>>(
      rows: [
        for (var i = 0; i < _many; i++) {'id': '$i', 'item': 'Chair $i'},
      ],
      columns: const [
        RawDataColumn(id: 'id', label: 'No.'),
        RawDataColumn(id: 'item', label: 'Item'),
        RawDataColumn(id: 'maker', label: 'Maker'),
        RawDataColumn(id: 'wood', label: 'Wood'),
      ],
    );
    addTearDown(rows.dispose);
    await tester.pumpWidget(
      _host(
        host,
        // A table stands as tall as its rows: the page scrolls it, and a table narrower than its columns scrolls
        // sideways itself.
        Center(
          child: SizedBox(
            width: 160,
            height: 300,
            child: ListView(
              children: [
                RetroDesktopDataTable<Map<String, String>>(
                  controller: rows,
                  cellText: (row, column) => row[column.id] ?? '',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
  'RetroDesktopListTable': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        // The list table holds its rows, a page of them as the period's list view did: the page scrolls it.
        Center(
          child: SizedBox(
            width: 420,
            height: 300,
            child: ListView(
              children: [
                RetroDesktopListTable(
                  label: 'Notes',
                  columns: const [RetroDesktopListTableColumn('Name')],
                  rows: [
                    for (final w in _words) RetroDesktopListTableRow(title: w),
                  ],
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
  'RetroDesktopTreeView': (tester, host) async {
    final tree = RawTreeController<String>(
      roots: _words,
      childrenOf: (name) => const [],
    );
    addTearDown(tree.dispose);
    await tester.pumpWidget(
      _host(
        host,
        // A tree stands as tall as its rows: the page scrolls it.
        Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: ListView(
              children: [
                RetroDesktopTreeView<String>(
                  controller: tree,
                  labelOf: (name) => name,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  },
  'a menu (RetroDesktopMenuAnchor)': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Align(
          alignment: Alignment.topCenter,
          child: RetroDesktopMenuAnchor<String>(
            items: [for (final w in _words) RetroDesktopMenuItem(w, w)],
            builder: (context, open) =>
                RetroDesktopButton(const Text('Open'), onPressed: open),
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
  },
  'a select\'s list': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 300,
            child: RetroDesktopSelect(
              labelText: 'Book',
              value: _words.first,
              options: [for (final w in _words) RetroDesktopOption(w, w)],
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text(_words.first));
  },
  'a combobox\'s list': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 300,
            child: RetroDesktopCombobox<String>(
              labelText: 'Book',
              options: _words,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.enterText(find.byType(EditableText), 'Book');
  },
  'the side sheet': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Builder(
          builder: (context) => RetroDesktopButton(
            const Text('Open'),
            onPressed: () => showRetroDesktopSheet<void>(
              context,
              title: 'Order',
              builder: (context) => RetroDesktopSections(
                children: [
                  for (final w in [..._words, ..._words, ..._words]) Text(w),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
  },
  'the sheet at the foot': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Builder(
          builder: (context) => RetroDesktopButton(
            const Text('Open'),
            onPressed: () => showRetroDesktopBottomSheet<void>(
              context,
              builder: (context) => RetroDesktopBottomSheet(
                title: const Text('Order'),
                child: Column(children: [for (final w in _words) Text(w)]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
  },
  'a long dialog': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Builder(
          builder: (context) => RetroDesktopButton(
            const Text('Open'),
            onPressed: () => showRetroDesktopDialog<void>(
              context,
              builder: (context) => RetroDesktopDialog(
                title: const Text('Terms'),
                message: Text(
                  List.filled(
                    40,
                    'Every line of the terms, read to its end.',
                  ).join(' '),
                ),
                actions: const [
                  RetroDesktopDialogAction(
                    Text('Agree'),
                    value: true,
                    isDefaultAction: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
  },
  'the date picker': (tester, host) async {
    await tester.pumpWidget(
      _host(
        host,
        Builder(
          builder: (context) => RetroDesktopButton(
            const Text('Open'),
            onPressed: () => showRetroDesktopDatePicker(
              context,
              value: DateTime(2026, 11, 20),
              today: DateTime(2026, 11, 2),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
  },
};

void main() {
  for (final host in ['RetroDesktopApp', 'MaterialApp + RetroDesktopHost']) {
    for (final MapEntry(key: name, value: place) in _parts.entries) {
      testWidgets(
        '$name under $host shows one bar to each scroll view',
        variant: const TargetPlatformVariant({TargetPlatform.macOS}),
        (tester) async {
          tester.view
            ..physicalSize = const Size(1280, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await place(tester, host);
          await tester.pumpAndSettle();
          final bars = _bars(tester);
          expect(tester.takeException(), isNull);
          // Everything here scrolls but the date picker (a month at a time), and no scroll view runs past the screen
          // (a side sheet laid out at its own height once did, with nothing to scroll).
          if (name != 'the date picker') {
            expect(bars, isNotEmpty, reason: '$name scrolls');
          }
          for (final element in find.byType(Scrollable).evaluate()) {
            final box = element.renderObject! as RenderBox;
            final rect = box.localToGlobal(Offset.zero) & box.size;
            expect(
              rect.bottom,
              lessThanOrEqualTo(800),
              reason: '$name: a scroll view stays on the screen',
            );
          }
          for (final MapEntry(key: view, value: count) in bars.entries) {
            expect(count, 1, reason: '$name, $view');
          }
          // ignore: avoid_print
          print('C2 $host | $name | $bars');
        },
      );
    }
  }
}
