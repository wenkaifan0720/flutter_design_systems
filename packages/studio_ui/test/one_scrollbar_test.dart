// One scroll bar to a view (addendum 2, C2): every scroll view of Studio's
// scrollable parts shows one bar on a desktop, under StudioApp (Studio's
// thin slot, StudioScrollBehavior) and under a MaterialApp that mounts
// StudioHost (Material's), and a scroll area wears its own and asks for none
// (ui_core 1.0.1's RawScrollArea turns the app's bar off for its view). The
// date picker's calendar doesn't scroll.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

import 'support/plain_page.dart';

final _lines = [for (var i = 0; i < 80; i++) Text('line $i of the log')];

List<Map<String, Object?>> _bars() {
  final out = <Map<String, Object?>>[];
  for (final e in find.byWidgetPredicate((w) => w is Scrollable).evaluate()) {
    final position = ((e as StatefulElement).state as ScrollableState).position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      continue;
    }
    final host = <String>[];
    void down(Element x) {
      x.visitChildren((c) {
        if (c.widget is Scrollable) return;
        if (c.widget is RawScrollbar) {
          final path = <String>[];
          c.visitAncestorElements((a) {
            if (a == e) return false;
            path.add(a.widget.runtimeType.toString());
            return path.length < 14;
          });
          host.add('${c.widget.runtimeType} <- ${path.join(' <- ')}');
        }
        down(c);
      });
    }

    down(e);
    final own = <String>[];
    e.visitAncestorElements((a) {
      // A bar past an outer viewport is the outer view's.
      if (a.widget is Scrollable || a.renderObject is RenderAbstractViewport) {
        return false;
      }
      final t = a.widget.runtimeType.toString();
      if (a.widget is RawScrollbar || t.startsWith('RawScrollArea')) {
        own.add(t);
      }
      return true;
    });
    out.add({
      'axis': position.axisDirection.name,
      'host': host,
      'own': own,
      'bars': host.length + own.length,
    });
  }
  return out;
}

typedef _Part = ({
  String name,
  Widget Function(BuildContext context) build,
  String? open,
});

List<_Part> _parts(
  StudioTableController<int> table,
  StudioTreeController<String> tree,
) => [
  (
    name: 'app list',
    build: (context) =>
        SizedBox(height: 240, child: ListView(children: _lines)),
    open: null,
  ),
  (name: 'scroll area', build: (context) => const _Area(), open: null),
  (
    name: 'menu',
    build: (context) => StudioMenu(
      items: [
        for (var i = 0; i < 40; i++)
          StudioMenuItem(label: Text('action $i'), onPressed: () {}),
      ],
      builder: (context, toggle, open) =>
          StudioButton(const Text('More'), onPressed: toggle),
    ),
    open: 'More',
  ),
  (
    name: 'select',
    build: (context) => StudioSelect<int>(
      labelText: 'Option',
      value: 0,
      items: [
        for (var i = 0; i < 40; i++)
          StudioSelectItem(value: i, label: 'option $i'),
      ],
      onChanged: (_) {},
    ),
    open: 'option 0',
  ),
  (
    name: 'combobox',
    build: (context) => StudioCombobox<String>(
      labelText: 'Branch',
      labelOf: (s) => s,
      options: [for (var i = 0; i < 40; i++) 'branch-$i'],
    ),
    open: '@field',
  ),
  (
    name: 'dialog',
    build: (context) => StudioButton(
      const Text('Log'),
      onPressed: () => showStudioDialog<void>(
        context: context,
        builder: (context) => StudioDialog(
          title: const Text('Log'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _lines,
          ),
        ),
      ),
    ),
    open: 'Log',
  ),
  (
    name: 'sheet',
    build: (context) => StudioButton(
      const Text('Sheet'),
      onPressed: () => showStudioBottomSheet<void>(
        context: context,
        builder: (context) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _lines,
          ),
        ),
      ),
    ),
    open: 'Sheet',
  ),
  (
    name: 'side sheet',
    build: (context) => StudioButton(
      const Text('Side'),
      onPressed: () => showStudioSideSheet<void>(
        context: context,
        title: 'Side',
        builder: (context) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _lines,
          ),
        ),
      ),
    ),
    open: 'Side',
  ),
  (
    name: 'table',
    build: (context) => SizedBox(
      height: 300,
      child: SingleChildScrollView(
        child: StudioDataTable<int>(
          controller: table,
          cell: (r, id) => '$id $r',
        ),
      ),
    ),
    open: null,
  ),
  (
    name: 'tree',
    build: (context) => SizedBox(
      height: 300,
      child: SingleChildScrollView(
        child: StudioTree<String>(controller: tree, labelOf: (x) => x),
      ),
    ),
    open: null,
  ),
  (
    name: 'command palette',
    build: (context) => StudioButton(
      const Text('Palette'),
      onPressed: () => showStudioCommandPalette(
        context,
        commands: [
          for (var i = 0; i < 40; i++)
            StudioCommand(label: 'command $i', onPressed: () {}),
        ],
      ),
    ),
    open: 'Palette',
  ),
  (
    name: 'date picker',
    build: (context) => StudioDatePicker(
      labelText: 'Release',
      value: DateTime(2026, 11, 29),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      onChanged: (_) {},
    ),
    open: '@field',
  ),
];

class _Area extends StatefulWidget {
  const _Area();
  @override
  State<_Area> createState() => _AreaState();
}

class _AreaState extends State<_Area> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    child: StudioScrollArea(
      controller: _scroll,
      child: ListView(controller: _scroll, children: _lines),
    ),
  );
}

void main() {
  setUpAll(studioLoadFonts);

  for (final host in ['StudioApp', 'MaterialApp+StudioHost']) {
    for (final name in [
      'app list',
      'scroll area',
      'menu',
      'select',
      'combobox',
      'dialog',
      'sheet',
      'side sheet',
      'table',
      'tree',
      'command palette',
      'date picker',
    ]) {
      testWidgets('$name under $host: one bar to each scroll view', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(900, 600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final table = StudioTableController<int>(
          rows: [for (var i = 0; i < 60; i++) i],
          rowKey: (r) => r,
          columns: const [
            StudioDataColumn<int>(id: 'take', label: 'Take'),
            StudioDataColumn<int>(id: 'note', label: 'Note', flex: 3),
          ],
        );
        addTearDown(table.dispose);
        final tree = StudioTreeController<String>(
          roots: [for (var i = 0; i < 40; i++) 'folder $i'],
          childrenOf: (x) => const [],
        );
        addTearDown(tree.dispose);
        final part = _parts(table, tree).singleWhere((p) => p.name == name);
        final home = Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: 420, child: Builder(builder: part.build)),
          ),
        );
        await tester.pumpWidget(
          host == 'StudioApp'
              ? StudioApp(debugShowCheckedModeBanner: false, home: home)
              : WidgetsApp(
                  color: const Color(0xFF000000),
                  pageRouteBuilder: studioPages,
                  debugShowCheckedModeBanner: false,
                  builder: (context, child) => StudioHost(child: child!),
                  home: home,
                ),
        );
        await tester.pumpAndSettle();
        if (part.open == '@field') {
          final field = find.byType(EditableText);
          await tester.tap(
            field.evaluate().isNotEmpty
                ? field.first
                : find.text('Release').first,
          );
          await tester.pumpAndSettle();
          if (part.name == 'date picker') {
            final year = find.textContaining('2026');
            if (year.evaluate().isNotEmpty) {
              await tester.tap(year.last);
              await tester.pumpAndSettle();
            }
          }
        } else if (part.open != null) {
          await tester.tap(find.text(part.open!).first);
          await tester.pumpAndSettle();
        }
        final views = _bars();
        // ignore: avoid_print
        print('C2|$host|$name|${views.map((v) => v['bars']).join(',')}');
        if (name == 'date picker') {
          expect(views, isEmpty, reason: 'the calendar does not scroll');
        } else {
          expect(views, isNotEmpty, reason: '$name scrolls');
        }
        for (final v in views) {
          expect(v['bars'], 1, reason: '$name under $host: $v');
        }
        // Close what opened before the next part.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle(const Duration(seconds: 2));
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}
