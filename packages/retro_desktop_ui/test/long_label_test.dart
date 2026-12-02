// Long labels at large text (the family's floor): a label of about 40 characters in a tree row, a list row, a list
// table row, a menu item (an anchor's and the menu bar's), a select's option and its field, and a tab is never cut
// mid-word with no ellipsis, at 200% text, left to right and right to left, under RetroDesktopApp on its desk. Each
// ellipsizes (a tree row, a list table row, a tab) or its row grows with the words (a list row, a menu item, a select's
// option and field). A screen reader hears the whole label.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'gallery_support.dart' show loadBundledFonts;

const _long = 'Quarterly reconciliation of shelf records'; // 41 characters

String _r(Rect r) =>
    '(${r.left.toStringAsFixed(1)}, ${r.top.toStringAsFixed(1)}, ${r.width.toStringAsFixed(1)} x ${r.height.toStringAsFixed(1)})';

Rect _global(RenderBox b) =>
    MatrixUtils.transformRect(b.getTransformTo(null), Offset.zero & b.size);

// What a reader would see wrong with each paragraph that shows the long label: cut at its last line or its one line
// with no ellipsis, outside what holds it (a row that does not grow), or wider than the scroll view it sits in.
List<String> _cuts(WidgetTester tester, String where, List<String> how) {
  final out = <String>[];
  for (final p in tester.allRenderObjects.whereType<RenderParagraph>()) {
    if (!p.attached || !p.hasSize) continue;
    final words = p.text.toPlainText(includeSemanticsLabels: false);
    if (!words.contains('Quarterly')) continue;
    final ellipsis = p.overflow == TextOverflow.ellipsis;
    final full = p.getMaxIntrinsicWidth(double.infinity);
    final box = _global(p);
    how.add(
      ellipsis
          ? (p.didExceedMaxLines ? 'ellipsis' : 'whole')
          : (p.softWrap ? 'grows' : 'one line'),
    );
    // ignore: avoid_print
    print(
      'LONG $where: words ${_r(box)}, ${full.toStringAsFixed(0)} wide on one line, '
      '${how.last}${p.didExceedMaxLines ? ' (cut)' : ''}',
    );
    if (p.didExceedMaxLines && !ellipsis) {
      out.add('$where: cut at its last line, no ellipsis');
    }
    if (!p.softWrap && !ellipsis && full > p.size.width + 0.5) {
      out.add(
        '$where: one line ${full.toStringAsFixed(1)} wide in ${p.size.width.toStringAsFixed(1)}, no ellipsis',
      );
    }
    // The capitals' centring moves a label's line box by a pixel or two inside its face, never by a line.
    final slack = p.preferredLineHeight * .25;
    for (
      RenderObject? a = p.parent;
      a != null && a is! RenderView;
      a = a.parent
    ) {
      // A scroll view shows words wider than itself only in part, however far it scrolls.
      if (a is RenderAbstractViewport) {
        final v = a as RenderBox;
        if (box.width > v.size.width + .5) {
          out.add('$where: words wider than their scroll view');
        }
        break;
      }
      if (a is! RenderBox || !a.hasSize) continue;
      final r = _global(a);
      if (box.left < r.left - .5 ||
          box.right > r.right + .5 ||
          box.top < r.top - slack ||
          box.bottom > r.bottom + slack) {
        out.add('$where: words ${_r(box)} outside ${a.runtimeType} ${_r(r)}');
        break;
      }
    }
  }
  return out;
}

class _Tree extends StatefulWidget {
  const _Tree();
  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  late final _tree = RawTreeController<String>(
    roots: const [_long, 'Pictures'],
    childrenOf: (n) => n == _long ? const ['Letters: $_long'] : const [],
    expanded: const [_long],
  );
  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RetroDesktopTreeView<String>(controller: _tree, labelOf: (n) => n);
}

// Each part, how to open it, and what it does with a long label.
final Map<String, (Widget, String?, String)> _parts = {
  'tree row': (const SizedBox(height: 400, child: _Tree()), null, 'ellipsis'),
  'list row': (
    RetroDesktopSections(
      children: [
        RetroDesktopListTile(
          title: const Text(_long),
          subtitle: const Text(_long),
          onPressed: () {},
        ),
      ],
    ),
    null,
    'grows',
  ),
  'list table row': (
    RetroDesktopListTable(
      label: 'Books',
      columns: const [
        RetroDesktopListTableColumn('Name'),
        RetroDesktopListTableColumn('Shelf'),
      ],
      rows: const [
        RetroDesktopListTableRow(title: _long, cells: [('1', null)]),
      ],
      onSelected: (_) {},
    ),
    null,
    'ellipsis',
  ),
  'menu item': (
    RetroDesktopMenuAnchor<String>(
      items: const [
        RetroDesktopMenuItem('a', _long),
        RetroDesktopMenuItem('b', 'Open'),
      ],
      builder: (context, open) =>
          RetroDesktopButton(const Text('Menu'), onPressed: open),
      onSelected: (_) {},
    ),
    'Menu',
    'grows',
  ),
  'menu bar item': (
    RetroDesktopMenuBar(
      menus: [
        RawMenuEntry(
          label: 'File',
          children: [RawMenuEntry(label: _long, onPressed: () {})],
        ),
      ],
    ),
    'File',
    'grows',
  ),
  'select option': (
    RetroDesktopSelect<String>(
      labelText: 'Book',
      value: 'b',
      options: const [
        RetroDesktopOption('a', _long),
        RetroDesktopOption('b', 'Short'),
      ],
      onChanged: (_) {},
    ),
    'Short',
    'grows',
  ),
  'select field': (
    RetroDesktopSelect<String>(
      labelText: 'Book',
      value: 'a',
      options: const [
        RetroDesktopOption('a', _long),
        RetroDesktopOption('b', 'Short'),
      ],
      onChanged: (_) {},
    ),
    null,
    'grows',
  ),
  'tab': (
    RetroDesktopTabBar(
      tabs: const [Text(_long), Text('Later')],
      onChanged: (_) {},
      child: const SizedBox(height: 40),
    ),
    null,
    'ellipsis',
  ),
};

Widget _app(TextDirection direction, Widget part) => RetroDesktopApp(
  debugShowCheckedModeBanner: false,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: const TextScaler.linear(2)),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: RetroDesktopScaffold(
    appBar: const RetroDesktopAppBar(title: Text('Shelf')),
    body: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(width: 420, child: part),
    ),
  ),
);

bool _heard(WidgetTester tester) {
  final words = RegExp(RegExp.escape(_long));
  return find.semantics.byLabel(words).evaluate().isNotEmpty ||
      find.semantics.byValue(words).evaluate().isNotEmpty;
}

void main() {
  setUpAll(loadBundledFonts);
  for (final direction in TextDirection.values) {
    for (final MapEntry(key: name, value: (part, open, expected))
        in _parts.entries) {
      testWidgets(
        '$name: a long label at 200% ${direction.name} is never cut mid-word',
        variant: const TargetPlatformVariant({TargetPlatform.macOS}),
        (tester) async {
          tester.view
            ..physicalSize = const Size(900, 700)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final semantics = tester.ensureSemantics();
          await tester.pumpWidget(_app(direction, part));
          await tester.pumpAndSettle();
          if (open != null) {
            await tester.tap(find.text(open));
            await tester.pumpAndSettle();
          }
          final how = <String>[];
          expect(_cuts(tester, '$name ${direction.name}', how), isEmpty);
          expect(how, contains(expected), reason: name);
          expect(
            _heard(tester),
            isTrue,
            reason: '$name: the whole label to a screen reader',
          );
          expect(tester.takeException(), isNull);
          semantics.dispose();
        },
      );
    }
  }
}
