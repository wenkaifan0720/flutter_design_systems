// C2 (family 1.0, addendum 2): one scrollbar per scroll view, on a desktop (macOS), under NeumorphicApp and under a
// MaterialApp with NeumorphicHost in its builder. For every scroll view on screen the bars that listen to it are
// counted (a RawScrollbar, the app's behaviour's or the look's own, or a RawScrollArea, whose nearest scroll view below
// it is that one: scroll notifications reach a bar from that depth). A part's long scroll view has exactly one; no
// scroll view has two. Under NeumorphicApp no bar is Material's or Cupertino's. With C2_SHOTS set to a directory, the
// scroll area and a menu are shot under each host, scrolled so the bar shows.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart';

/// Each scroll view on screen and the bars that listen to it.
Map<Element, List<String>> _bars() {
  final out = <Element, List<String>>{};
  for (final s in find.byType(Scrollable, skipOffstage: false).evaluate()) {
    out[s] = [];
  }
  // A bar hears the scroll of the first viewport below it (a notification's depth grows past each viewport); that
  // viewport belongs to its nearest scroll view.
  void first(Element e, void Function(Element) found) {
    e.visitChildElements((c) {
      if (c is RenderObjectElement &&
          c.renderObject is RenderAbstractViewport) {
        Element? owner;
        c.visitAncestorElements((a) {
          if (a.widget is Scrollable) {
            owner = a;
            return false;
          }
          return true;
        });
        if (owner != null) found(owner!);
        return;
      }
      first(c, found);
    });
  }

  for (final bar
      in find
          .byWidgetPredicate(
            (w) => w is RawScrollbar || w is RawScrollArea,
            skipOffstage: false,
          )
          .evaluate()) {
    first(bar, (s) => out[s]?.add(bar.widget.runtimeType.toString()));
  }
  return out;
}

typedef _Part = ({
  Widget Function(void Function(ChangeNotifier) own) home,
  Future<void> Function(WidgetTester tester)? open,
  String deep,
});

List<String> _rows(String name, int n) => [
  for (var i = 0; i < n; i++) '$name ${i + 1}',
];

Widget _opener(Future<void> Function(BuildContext context) open) => Builder(
  builder: (context) => Center(
    child: NeumorphicButton(
      onPressed: () => open(context),
      child: const Text('Open'),
    ),
  ),
);

Future<void> _tapOpen(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

final Map<String, _Part> _parts = {
  "an app's own list": (
    home: (own) =>
        ListView(children: [for (final r in _rows('Row', 60)) Text(r)]),
    open: null,
    deep: 'Row 2',
  ),
  'a scroll area': (
    home: (own) {
      final scroll = ScrollController();
      own(scroll);
      return Center(
        child: SizedBox(
          height: 300,
          width: 320,
          child: NeumorphicScrollArea(
            controller: scroll,
            semanticLabel: 'Rooms',
            child: ListView(
              controller: scroll,
              children: [for (final r in _rows('Room', 60)) Text(r)],
            ),
          ),
        ),
      );
    },
    open: null,
    deep: 'Room 2',
  ),
  "a select's options": (
    home: (own) => Center(
      child: SizedBox(
        width: 320,
        child: NeumorphicSelect<String>(
          labelText: 'Room',
          options: [
            for (final r in _rows('Room', 40))
              NeumorphicMenuItem(r, label: Text(r)),
          ],
          onChanged: (_) {},
        ),
      ),
    ),
    open: (tester) async {
      await tester.tap(find.byType(NeumorphicSelect<String>));
      await tester.pumpAndSettle();
    },
    deep: 'Room 2',
  ),
  "a combobox's options": (
    home: (own) => Center(
      child: SizedBox(
        width: 320,
        child: NeumorphicCombobox<String>(
          labelText: 'Town',
          options: _rows('Town', 40),
          onSelected: (_) {},
        ),
      ),
    ),
    open: (tester) async {
      await tester.tap(find.byType(NeumorphicCombobox<String>));
      await tester.pumpAndSettle();
    },
    deep: 'Town 2',
  ),
  'a menu': (
    home: (own) => _opener(
      (context) => showNeumorphicMenu<String>(
        context,
        anchor: const Rect.fromLTWH(100, 100, 40, 40),
        items: [
          for (final r in _rows('Action', 40))
            NeumorphicMenuItem(r, label: Text(r)),
        ],
      ),
    ),
    open: _tapOpen,
    deep: 'Action 2',
  ),
  'a sheet': (
    home: (own) => _opener(
      (context) => showNeumorphicSheet<void>(
        context,
        builder: (context, close) =>
            ListView(children: [for (final r in _rows('Note', 60)) Text(r)]),
      ),
    ),
    open: _tapOpen,
    deep: 'Note 2',
  ),
  'a dialog with long content': (
    home: (own) => _opener(
      (context) => showNeumorphicDialog<void>(
        context,
        builder: (context) => NeumorphicDialog(
          title: const Text('Terms'),
          content: [for (final r in _rows('Clause', 60)) Text(r)],
          actions: [
            NeumorphicButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    ),
    open: _tapOpen,
    deep: 'Clause 2',
  ),
};

final _stage = GlobalKey();

/// Shots for the READY: `--dart-define=C2_SHOTS=<directory>` writes them.
const _shots = String.fromEnvironment('C2_SHOTS');

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shots.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_stage),
  );
  final image = await tester.runAsync(() => boundary.toImage());
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  image!.dispose();
  File('$_shots/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  for (final hostName in ['NeumorphicApp', 'MaterialApp + NeumorphicHost']) {
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets(
        '$hostName, $name: one bar per scroll view',
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
        (tester) async {
          tester.view.physicalSize = const Size(900, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final home = part.home((owned) => addTearDown(owned.dispose));
          await tester.pumpWidget(
            RepaintBoundary(
              key: _stage,
              child: hostName == 'NeumorphicApp'
                  ? NeumorphicApp(home: home)
                  : MaterialApp(
                      builder: (context, child) =>
                          NeumorphicHost(child: child!),
                      home: home,
                    ),
            ),
          );
          await tester.pumpAndSettle();
          await part.open?.call(tester);
          final bars = _bars();
          final main = find
              .ancestor(
                of: find.text(part.deep, skipOffstage: false),
                matching: find.byType(Scrollable),
              )
              .evaluate()
              .first;
          final census = {
            for (final MapEntry(key: s, value: b) in bars.entries)
              if (b.isNotEmpty || s == main)
                '${identical(s, main) ? 'main ' : ''}${(s.widget as Scrollable).axisDirection.name}':
                    b,
          };
          debugPrint('C2BARS $hostName, $name: $census');
          for (final MapEntry(key: s, value: b) in bars.entries) {
            expect(
              b.length,
              lessThanOrEqualTo(1),
              reason: '$name: a scroll view with ${b.length} bars $b',
            );
            if (hostName == 'NeumorphicApp') {
              for (final kind in b) {
                expect(
                  kind,
                  isNot(
                    anyOf(
                      contains('Material'),
                      contains('Cupertino'),
                      equals('Scrollbar'),
                    ),
                  ),
                  reason: '$name: $kind',
                );
              }
            }
            if (identical(s, main)) {
              expect(
                b,
                hasLength(1),
                reason: '$name: its scroll view has one bar',
              );
            }
          }
          if (name == 'a scroll area' || name == 'a menu') {
            // A mouse over the view and its wheel turned, as on a desktop, past the bars' fade in: each bar shows as a
            // reader sees it while scrolling.
            final at = tester.getCenter(find.text(part.deep));
            final mouse = await tester.createGesture(
              kind: PointerDeviceKind.mouse,
            );
            await mouse.addPointer(location: at);
            await mouse.moveTo(at);
            for (var i = 0; i < 3; i++) {
              await tester.sendEventToBinding(
                PointerScrollEvent(
                  position: at,
                  scrollDelta: const Offset(0, 40),
                ),
              );
              await tester.pump(const Duration(milliseconds: 16));
            }
            for (var i = 0; i < 20; i++) {
              await tester.pump(const Duration(milliseconds: 16));
            }
            await _shot(
              tester,
              '${hostName == 'NeumorphicApp' ? 'app' : 'material'}-${name.replaceAll(' ', '-')}',
            );
            await mouse.removePointer();
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
