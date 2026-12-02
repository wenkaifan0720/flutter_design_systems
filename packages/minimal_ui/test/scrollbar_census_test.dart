// Addendum 2, C2: one scrollbar per scroll view on a desktop, under
// MinimalApp and under MaterialApp with MinimalHost alike. An app's own
// ListView takes Minimal's thin bar (never Material's, never Flutter's
// grey); the scroll area's own bar turns the host's off; a menu, a
// combobox's and a select's options, a side sheet and a long dialog each
// show one bar at most. Each check prints a census line.
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

bool _isBar(Widget w) =>
    w is RawScrollbar || '${w.runtimeType}'.startsWith('RawScrollArea');

bool _isViewport(Element e) =>
    e is RenderObjectElement && e.renderObject is RenderAbstractViewport;

/// The bars that stand for [scrollable]: the scroll behaviour's, between it
/// and its viewport, and a scroll area's round it, below any outer view.
List<Widget> _barsOf(Element scrollable) {
  final bars = <Widget>[];
  void down(Element e) => e.visitChildren((c) {
    if (c.widget is Scrollable || _isViewport(c)) return;
    if (_isBar(c.widget)) bars.add(c.widget);
    down(c);
  });
  down(scrollable);
  scrollable.visitAncestorElements((a) {
    if (a.widget is Scrollable || _isViewport(a)) return false;
    if (_isBar(a.widget)) bars.add(a.widget);
    return true;
  });
  return bars;
}

/// Every scroll view on screen has one bar at most, none of Material's or
/// Cupertino's; the one round [named] has exactly one, Minimal's.
void _check(WidgetTester tester, String host, String part, String named) {
  final views = find.byType(Scrollable).evaluate().toList();
  for (final view in views) {
    final bars = _barsOf(view);
    expect(bars.length, lessThanOrEqualTo(1), reason: '$host $part: $bars');
    for (final bar in bars) {
      expect('${bar.runtimeType}', isNot(contains('Material')));
      expect('${bar.runtimeType}', isNot(contains('Cupertino')));
    }
  }
  final target = find
      .ancestor(of: find.text(named), matching: find.byType(Scrollable))
      .first
      .evaluate()
      .single;
  final bars = _barsOf(target);
  final theme = MinimalTheme.of(target);
  // ignore: avoid_print
  print(
    'C2 $host $part: ${views.length} scroll views, each one bar at most; '
    'its own: ${[for (final b in bars) b is RawScrollbar ? 'RawScrollbar(thumb ${b.thumbColor == theme.borderStrong ? 'borderStrong' : b.thumbColor}, ${b.thickness} px)' : b.runtimeType]}',
  );
  expect(bars, hasLength(1), reason: '$host $part');
  final bar = bars.single;
  if (bar is RawScrollbar) {
    expect(bar.runtimeType, RawScrollbar);
    expect(bar.thumbColor, theme.borderStrong);
  }
}

Widget _page() => Builder(
  builder: (context) => MinimalScaffold(
    body: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 120,
            child: ListView(
              children: [for (var i = 0; i < 40; i++) Text('Row $i')],
            ),
          ),
          MinimalScrollArea(
            height: 120,
            child: Column(
              children: [for (var i = 0; i < 40; i++) Text('Note $i')],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: MinimalMenu.button(
              const Icon(LucideIcons.arrowDownUp),
              text: const Text('Sort'),
              semanticLabel: 'Sort',
              items: [
                for (var i = 0; i < 30; i++)
                  MinimalMenuItem('Item $i', onPressed: () {}),
              ],
            ),
          ),
          MinimalCombobox<String>(
            labelText: 'City',
            options: [for (var i = 0; i < 30; i++) 'City $i'],
            onSelected: (_) {},
          ),
          MinimalSelect<String>(
            labelText: 'Option',
            value: 'o0',
            options: [
              for (var i = 0; i < 30; i++)
                MinimalSelectOption('o$i', 'Option $i'),
            ],
            onChanged: (_) {},
          ),
          MinimalButton(
            onPressed: () => showMinimalSheet<void>(
              context,
              title: const Text('Long'),
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (var i = 0; i < 80; i++) Text('Line $i')],
              ),
            ),
            child: const Text('Sheet'),
          ),
          MinimalButton(
            onPressed: () => showMinimalDialog<void>(
              context,
              builder: (context) => MinimalDialog(
                title: const Text('Long'),
                message: Text(
                  [for (var i = 0; i < 80; i++) 'Para $i'].join('\n'),
                ),
                confirmLabel: const Text('Done'),
              ),
            ),
            child: const Text('Dialog'),
          ),
        ],
      ),
    ),
  ),
);

Widget _host(String host) => host == 'MinimalApp'
    ? MinimalApp(brightness: Brightness.light, home: _page())
    : MaterialApp(
        builder: (context, child) =>
            MinimalHost(brightness: Brightness.light, child: child!),
        home: _page(),
      );

void main() {
  for (final host in ['MinimalApp', 'MaterialApp+MinimalHost']) {
    testWidgets('one bar per scroll view under $host', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view
        ..physicalSize = const Size(1000, 2200)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(host));
      await tester.pumpAndSettle();
      _check(tester, host, 'ListView', 'Row 0');
      _check(tester, host, 'scroll area', 'Note 0');

      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      _check(tester, host, 'menu', 'Item 0');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      _check(tester, host, 'combobox options', 'City 0');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Option 0'));
      await tester.pumpAndSettle();
      _check(tester, host, 'select options', 'Option 1');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sheet'));
      await tester.pumpAndSettle();
      _check(tester, host, 'side sheet', 'Line 0');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dialog'));
      await tester.pumpAndSettle();
      _check(tester, host, 'long dialog', 'Long');
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
