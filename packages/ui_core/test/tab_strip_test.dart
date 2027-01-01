// Tabs that open, close and move: with the mouse, a finger, the keyboard and a
// screen reader.
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

class _Page extends StatefulWidget {
  const _Page({
    this.tabs = const ['a', 'b', 'c'],
    this.selected = 'a',
    this.equalWidths = true,
    this.fixed = const {},
    this.direction = TextDirection.ltr,
    this.hasButtons = true,
    this.other,
    this.hasField = false,
    this.refused,
    this.padding = EdgeInsets.zero,
    this.hasTrailing = false,
  });

  final List<String> tabs;
  final String? selected;
  final bool equalWidths, hasButtons, hasField, hasTrailing;
  // Those that can be neither closed nor dragged.
  final Set<String> fixed;
  final TextDirection direction;
  // The tabs of a second row in the same area.
  final List<String>? other;
  // One that neither row takes from the other.
  final String? refused;
  final EdgeInsets padding;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late List<String> tabs = [...widget.tabs];
  late List<String> other = [...?widget.other];
  late String? selected = widget.selected;
  double room = 800;
  final said = <String>[];
  final field = FocusNode();
  final typed = TextEditingController.fromValue(
    const TextEditingValue(
      text: 'text',
      selection: TextSelection.collapsed(offset: 4),
    ),
  );
  int opened = 0;

  void change(VoidCallback what) => setState(what);

  @override
  void dispose() {
    field.dispose();
    typed.dispose();
    super.dispose();
  }

  Widget row(List<String> tabs, {bool isOther = false}) => RawTabStrip<String>(
    tabs: tabs,
    selected: isOther ? null : selected,
    labelOf: (tab) => 'Tab $tab',
    semanticLabel: isOther ? 'Others' : 'Documents',
    equalWidths: widget.equalWidths,
    padding: widget.padding,
    trailing: !widget.hasTrailing
        ? null
        : SizedBox.square(key: ValueKey('add $isOther'), dimension: 32),
    onChanged: (tab) {
      said.add('select $tab');
      setState(() => selected = tab);
    },
    onClose: (tab, next) {
      said.add('close $tab, then $next');
      setState(() {
        tabs.remove(tab);
        selected = next;
      });
    },
    canClose: (tab) => !widget.fixed.contains(tab),
    canDrag: (tab) => !widget.fixed.contains(tab),
    onReorder: (from, to) {
      said.add('$from to $to');
      setState(() => tabs.insert(to, tabs.removeAt(from)));
    },
    onAccept: widget.other == null
        ? null
        : (drag, index) {
            said.add('${drag.taken} at $index');
            setState(() {
              (isOther ? this.tabs : other).remove(drag.taken);
              tabs.insert(index, drag.taken);
            });
          },
    onWillAccept: widget.refused == null
        ? null
        : (drag) => drag.taken != widget.refused,
    onAdd: () => setState(() => tabs.add('new${++opened}')),
    panelIdOf: (tab) => 'panel $tab',
    semanticActionsOf: (tab) => {
      const CustomSemanticsAction(label: 'Pin'): () => said.add('pin $tab'),
    },
    scrollButtonBuilder: widget.hasButtons
        ? (context, toStart, states) => SizedBox(
            key: ValueKey(toStart ? 'back' : 'on'),
            width: 30,
            height: 32,
            child: Text(states.contains(WidgetState.disabled) ? '-' : '>'),
          )
        : null,
    tabBuilder: (context, tab, details) => SizedBox(
      // It is only asked for tabs that are in the row.
      height: tabs.contains(tab) ? 32 : throw StateError(tab),
      child: Row(
        children: [
          Expanded(
            child: Text(
              [
                tab,
                if (details.states.contains(WidgetState.selected)) '*',
                if (details.states.contains(WidgetState.hovered)) 'h',
                if (details.states.contains(WidgetState.pressed)) 'p',
                if (details.states.contains(WidgetState.dragged)) 'd',
                if (details.isFeedback) 'f',
              ].join(),
              maxLines: 1,
            ),
          ),
          if (details.canClose)
            details.buildClose(
              (context, states, _) => Container(
                key: details.isFeedback ? null : ValueKey('close $tab'),
                width: 20,
                height: 20,
                color: const Color(0xFF808080),
              ),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget page = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: room,
          child: Row(children: [Flexible(child: row(tabs))]),
        ),
        if (widget.other != null) ...[
          const SizedBox(height: 100),
          SizedBox(
            width: room,
            child: Row(children: [Flexible(child: row(other, isOther: true))]),
          ),
        ],
        const SizedBox(height: 60),
        if (widget.hasField)
          SizedBox(
            width: 200,
            child: EditableText(
              controller: typed,
              focusNode: field,
              style: const TextStyle(fontSize: 14),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF000000),
            ),
          ),
      ],
    );
    if (widget.other != null) page = RawDragArea(child: page);
    return Directionality(textDirection: widget.direction, child: page);
  }
}

Future<_PageState> _pump(WidgetTester tester, _Page page) async {
  await tester.pumpWidget(harness(page));
  await tester.pumpAndSettle();
  return tester.state(find.byType(_Page));
}

Finder _tab(String tab) => find.byWidgetPredicate(
  (widget) => widget is RawDraggable<String> && widget.data == tab,
);

Rect _rect(WidgetTester tester, String tab) => tester.getRect(_tab(tab));

Finder _close(String tab) => find.byKey(ValueKey('close $tab'));

Future<TestGesture> _mouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  addTearDown(mouse.removePointer);
  await tester.pump();
  return mouse;
}

Future<void> _keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  for (final key in keys) {
    await tester.sendKeyDownEvent(key);
  }
  for (final key in keys.reversed) {
    await tester.sendKeyUpEvent(key);
  }
  await tester.pumpAndSettle();
}

const _control = LogicalKeyboardKey.controlLeft;
const _shift = LogicalKeyboardKey.shiftLeft;
const _alt = LogicalKeyboardKey.altLeft;
const _tabKey = LogicalKeyboardKey.tab;

void main() {
  group('the width', () {
    testWidgets('is shared, from the greatest to the least', (tester) async {
      final page = await _pump(tester, const _Page());
      expect(_rect(tester, 'b'), const Rect.fromLTWH(240, 0, 240, 32));
      page.change(() => page.tabs = [for (var i = 0; i < 6; i++) '$i']);
      await tester.pumpAndSettle();
      expect(_rect(tester, '5'), const Rect.fromLTWH(665, 0, 133, 32));
      expect(find.byKey(const ValueKey('on')), findsNothing);
      // In a window that changes they follow at once.
      page.change(() => page.room = 700);
      await tester.pump();
      expect(_rect(tester, '5').width, 116);
      page.change(() => page.tabs = [for (var i = 0; i < 9; i++) '$i']);
      await tester.pumpAndSettle();
      expect(_rect(tester, '1').width, 100);
      expect(find.byKey(const ValueKey('on')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('can be that of each tab', (tester) async {
      final page = await _pump(
        tester,
        const _Page(
          equalWidths: false,
          tabs: ['a', 'a longer name of it', 'c'],
        ),
      );
      final wide = _rect(tester, 'a longer name of it').width;
      expect(_rect(tester, 'a').width, 100);
      expect(wide, greaterThan(150));
      expect(_rect(tester, 'c').left, 100 + wide);
      expect(find.byKey(const ValueKey('on')), findsNothing);
      page.change(() => page.room = 300);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('on')), findsOneWidget);
      page.change(() => page.room = 800);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('on')), findsNothing);
    });

    testWidgets('stays after a close until the mouse leaves', (tester) async {
      final page = await _pump(
        tester,
        const _Page(tabs: ['a', 'b', 'c', 'd', 'e']),
      );
      expect(_rect(tester, 'b').width, 160);
      final at = tester.getCenter(_close('b'));
      final mouse = await _mouse(tester, at);
      await mouse.down(at);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(page.tabs, ['a', 'c', 'd', 'e']);
      expect(_rect(tester, 'c'), const Rect.fromLTWH(160, 0, 160, 32));
      expect(tester.getCenter(_close('c')), at);
      await mouse.moveTo(const Offset(400, 300));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final on = _rect(tester, 'c').width;
      expect(on, allOf(greaterThan(160), lessThan(200)), reason: 'glides');
      await tester.pumpAndSettle();
      expect(_rect(tester, 'c').width, 200);
    });

    testWidgets('grows behind the last tab, for its close button', (
      tester,
    ) async {
      await _pump(tester, const _Page(tabs: ['a', 'b', 'c', 'd', 'e']));
      final at = tester.getCenter(_close('e'));
      final mouse = await _mouse(tester, at);
      await mouse.down(at);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(_close('d')), at);
    });

    testWidgets('grows so too where the row had become shorter', (
      tester,
    ) async {
      await _pump(
        tester,
        const _Page(tabs: ['a', 'b', 'c', 'd', 'e', 'f', 'g']),
      );
      final mouse = await _mouse(tester, Offset.zero);
      Future<void> close(String tab) async {
        final at = tester.getCenter(_close(tab));
        await mouse.moveTo(at);
        await mouse.down(at);
        await mouse.up();
        await tester.pumpAndSettle();
      }

      await close('a');
      expect(_rect(tester, 'g').right, 6 * 114);
      await close('g');
      expect(_rect(tester, 'f').right, closeTo(6 * 114, 5));
    });

    testWidgets('makes room for new tabs while the mouse is there', (
      tester,
    ) async {
      final page = await _pump(
        tester,
        const _Page(tabs: ['a', 'b', 'c', 'd', 'e']),
      );
      final at = tester.getCenter(_close('b'));
      final mouse = await _mouse(tester, at);
      await mouse.down(at);
      await mouse.up();
      await tester.pumpAndSettle();
      page.change(() => page.tabs.addAll(['f', 'g']));
      await tester.pumpAndSettle();
      expect(_rect(tester, 'g').right, 798);
    });

    testWidgets('changes at once after a close with a finger', (tester) async {
      await _pump(tester, const _Page(tabs: ['a', 'b', 'c', 'd', 'e']));
      await tester.tap(_close('b'));
      await tester.pumpAndSettle();
      expect(_rect(tester, 'c').width, 200);
    });
  });

  group('a close', () {
    testWidgets('says which tab is next', (tester) async {
      final page = await _pump(tester, const _Page(selected: 'b'));
      await tester.tap(_close('a'));
      await tester.pumpAndSettle();
      await tester.tap(_close('b'));
      await tester.pumpAndSettle();
      await tester.tap(_close('c'));
      await tester.pumpAndSettle();
      expect(page.said, [
        'close a, then b',
        'close b, then c',
        'close c, then null',
      ]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('of the last one goes back', (tester) async {
      final page = await _pump(tester, const _Page(selected: 'c'));
      await tester.tap(_close('c'));
      expect(page.said, ['close c, then b']);
    });

    testWidgets('comes from the middle button, on the same tab', (
      tester,
    ) async {
      final page = await _pump(tester, const _Page(fixed: {'c'}));
      Future<void> middle(String from, String to) async {
        final mouse = await tester.startGesture(
          tester.getCenter(_tab(from)),
          kind: PointerDeviceKind.mouse,
          buttons: kMiddleMouseButton,
        );
        await mouse.moveTo(tester.getCenter(_tab(to)));
        await mouse.up();
        await tester.pumpAndSettle();
      }

      await middle('b', 'a');
      await middle('c', 'c');
      expect(page.said, isEmpty);
      await middle('b', 'b');
      expect(page.said, ['close b, then a']);
    });

    testWidgets('is a press of its own button, not of the tab', (tester) async {
      final page = await _pump(tester, const _Page());
      final mouse = await _mouse(tester, tester.getCenter(_close('b')));
      await mouse.down(tester.getCenter(_close('b')));
      await tester.pump();
      expect(find.text('bh'), findsOneWidget);
      // Nor does it drag the tab.
      await mouse.moveBy(const Offset(60, 0));
      await mouse.moveBy(const Offset(200, 0));
      await tester.pump();
      expect(find.textContaining('f'), findsNothing);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(page.said, isEmpty);
      await mouse.down(tester.getCenter(_tab('b')));
      await tester.pump();
      expect(find.text('bhp'), findsOneWidget);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(page.said, ['select b']);
    });

    testWidgets('with Delete gives the focus to the neighbour', (tester) async {
      final page = await _pump(tester, const _Page(fixed: {'c'}));
      await _keys(tester, [_tabKey]);
      await _keys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(page.said, isEmpty, reason: 'the arrows only move the focus');
      await _keys(tester, [LogicalKeyboardKey.delete]);
      expect(page.said, ['close b, then a']);
      await _keys(tester, [LogicalKeyboardKey.delete]);
      expect(page.tabs, ['a', 'c'], reason: 'c has the focus and stays');
      await _keys(tester, [LogicalKeyboardKey.space]);
      expect(page.said.last, 'select c');
    });

    testWidgets('comes from Backspace too, the key for it on a Mac', (
      tester,
    ) async {
      final page = await _pump(tester, const _Page(hasField: true));
      await _keys(tester, [_tabKey]);
      await _keys(tester, [LogicalKeyboardKey.backspace]);
      expect(page.said, ['close a, then b']);
      // In a field it only takes a letter.
      page.field.requestFocus();
      await tester.pump();
      await _keys(tester, [LogicalKeyboardKey.backspace]);
      expect(page.tabs, ['b', 'c']);
    });
  });

  group('the keys of the page', () {
    for (final platform in TargetPlatform.values) {
      testWidgets('on ${platform.name}', (tester) async {
        final page = await _pump(tester, const _Page(hasField: true));
        page.field.requestFocus();
        await tester.pump();
        await _keys(tester, [_control, _tabKey]);
        await _keys(tester, [_control, _shift, _tabKey]);
        await _keys(tester, [_control, _shift, _tabKey]);
        expect(page.said, ['select b', 'select a', 'select c']);
        expect(page.field.hasFocus, isTrue);
        final isApple =
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        final command = isApple ? LogicalKeyboardKey.metaLeft : _control;
        final not = isApple ? _control : LogicalKeyboardKey.metaLeft;
        page.said.clear();
        await _keys(tester, [not, LogicalKeyboardKey.keyW]);
        await _keys(tester, [not, LogicalKeyboardKey.keyT]);
        expect(page.said, isEmpty);
        expect(page.opened, 0);
        await _keys(tester, [command, LogicalKeyboardKey.keyW]);
        expect(page.said, ['close c, then b']);
        await _keys(tester, [command, LogicalKeyboardKey.keyT]);
        expect(page.opened, 1);
        await _keys(tester, [_control, LogicalKeyboardKey.f4]);
        expect(page.tabs, isApple ? ['a', 'b', 'new1'] : ['a', 'new1']);
      }, variant: TargetPlatformVariant.only(platform));
    }

    testWidgets('held on, close one tab only', (tester) async {
      final page = await _pump(tester, const _Page());
      await tester.sendKeyDownEvent(_control);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyW);
      await tester.pump();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyW);
      await tester.pump();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(_control);
      await tester.pump();
      expect(page.tabs, ['b', 'c']);
    });

    testWidgets('go to the row nearest to the focus, else the one used last', (
      tester,
    ) async {
      final said = <String>[];
      final nodes = {
        for (final name in ['x', 'y', 'apart']) name: FocusNode(),
      };
      addTearDown(() {
        for (final node in nodes.values) {
          node.dispose();
        }
      });
      Widget place(String name) => Focus(
        focusNode: nodes[name],
        child: const SizedBox.square(dimension: 9),
      );
      Widget part(String name) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RawTabStrip<int>(
            tabs: const [1, 2],
            selected: 1,
            labelOf: (tab) => '$name$tab',
            onChanged: (tab) => said.add('$name$tab'),
            tabBuilder: (context, tab, details) => Text('$name$tab'),
          ),
          place(name),
        ],
      );
      await tester.pumpWidget(
        harness(Column(children: [part('x'), part('y'), place('apart')])),
      );
      for (final name in ['x', 'y', 'apart', 'x', 'apart']) {
        nodes[name]!.requestFocus();
        await tester.pump();
        await _keys(tester, [_control, _tabKey]);
      }
      expect(said.take(2), ['x2', 'y2']);
      await tester.tap(find.text('y1'));
      said.clear();
      nodes['apart']!.requestFocus();
      await tester.pump();
      await _keys(tester, [_control, _tabKey]);
      expect(said, ['y2']);
    });

    testWidgets('do nothing under a dialog', (tester) async {
      final page = await _pump(tester, const _Page());
      final navigator = Navigator.of(tester.element(find.byType(_Page)));
      navigator.push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => const SizedBox.expand(),
        ),
      );
      await tester.pumpAndSettle();
      await _keys(tester, [_control, LogicalKeyboardKey.keyW]);
      await _keys(tester, [_control, _tabKey]);
      expect(page.said, isEmpty);
    });
  });

  group('a tab is moved', () {
    for (final direction in TextDirection.values) {
      testWidgets('with the mouse, ${direction.name}', (tester) async {
        final page = await _pump(tester, _Page(direction: direction));
        final way = direction == TextDirection.ltr ? 1.0 : -1.0;
        final from = _rect(tester, 'a');
        final mouse = await _mouse(tester, from.center);
        await mouse.down(from.center);
        await mouse.moveBy(Offset(10 * way, 0));
        await tester.pump();
        expect(find.text('a*f'), findsOneWidget);
        expect(find.textContaining('a*'), findsNWidgets(2));
        // Less than half a tab on, all stay.
        await mouse.moveBy(Offset(100 * way, 0));
        await tester.pumpAndSettle();
        expect(_rect(tester, 'b').left, 240 + (way < 0 ? 560 - 480 : 0));
        await mouse.moveBy(Offset(20 * way, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final middle = _rect(tester, 'b').left;
        await tester.pumpAndSettle();
        final end = _rect(tester, 'b').left;
        expect(end, way > 0 ? 0 : 560);
        expect((middle - end).abs(), inExclusiveRange(0, 240));
        // It goes along, and its place is where it would be put.
        expect(
          tester.getCenter(find.text('a*f')).dx -
              tester.getCenter(find.textContaining('a*').first).dx,
          isNot(0),
        );
        await mouse.up();
        await tester.pumpAndSettle();
        expect(page.said, ['0 to 1']);
        expect(page.tabs, ['b', 'a', 'c']);
        expect(find.textContaining('f'), findsNothing);
      });
    }

    testWidgets('and back with Escape, or far from the row', (tester) async {
      final page = await _pump(tester, const _Page());
      final mouse = await _mouse(tester, _rect(tester, 'a').center);
      await mouse.down(_rect(tester, 'a').center);
      await mouse.moveBy(const Offset(10, 0));
      await mouse.moveBy(const Offset(300, 20));
      await tester.pumpAndSettle();
      expect(_rect(tester, 'b').left, 0, reason: 'a little under the row');
      await mouse.moveBy(const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(_rect(tester, 'b').left, 240);
      await mouse.moveBy(const Offset(0, -60));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      expect(page.said, isEmpty);
      expect(_rect(tester, 'b').left, 240);
    });

    testWidgets('by a finger that has held it, and else it scrolls', (
      tester,
    ) async {
      final page = await _pump(
        tester,
        _Page(tabs: [for (var i = 0; i < 12; i++) '$i'], selected: '0'),
      );
      await tester.drag(_tab('3'), const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(page.said, isEmpty);
      expect(_rect(tester, '3').left, lessThan(250));
      final finger = await tester.startGesture(tester.getCenter(_tab('4')));
      await tester.pump(const Duration(milliseconds: 600));
      await finger.moveBy(const Offset(110, 0));
      await tester.pumpAndSettle();
      await finger.up();
      await tester.pumpAndSettle();
      expect(page.said, ['4 to 5']);
    });

    testWidgets('with Alt+Shift and an arrow, and keeps the focus', (
      tester,
    ) async {
      final page = await _pump(tester, const _Page());
      await _keys(tester, [_tabKey]);
      await _keys(tester, [_alt, _shift, LogicalKeyboardKey.arrowRight]);
      await _keys(tester, [_alt, _shift, LogicalKeyboardKey.arrowRight]);
      await _keys(tester, [_alt, _shift, LogicalKeyboardKey.arrowRight]);
      expect(page.tabs, ['b', 'c', 'a']);
      expect(page.said, ['0 to 1', '1 to 2']);
      await _keys(tester, [LogicalKeyboardKey.delete]);
      expect(page.tabs, ['b', 'c']);
    });

    testWidgets('and an arrow goes on from its new place at once', (
      tester,
    ) async {
      final page = await _pump(tester, const _Page());
      await _keys(tester, [_tabKey]);
      for (final key in [_alt, _shift, LogicalKeyboardKey.arrowRight]) {
        await tester.sendKeyDownEvent(key);
      }
      for (final key in [_alt, _shift, LogicalKeyboardKey.arrowRight]) {
        await tester.sendKeyUpEvent(key);
      }
      await tester.pump(const Duration(milliseconds: 16));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(page.said, ['0 to 1', 'select c']);
    });

    testWidgets('never, where it has its place for good', (tester) async {
      final page = await _pump(tester, const _Page(fixed: {'a'}));
      final mouse = await _mouse(tester, _rect(tester, 'a').center);
      await mouse.down(_rect(tester, 'a').center);
      await mouse.moveBy(const Offset(10, 0));
      await mouse.moveBy(const Offset(300, 0));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();
      await _keys(tester, [_tabKey]);
      await _keys(tester, [_alt, _shift, LogicalKeyboardKey.arrowRight]);
      await _keys(tester, [_alt, LogicalKeyboardKey.enter]);
      await _keys(tester, [LogicalKeyboardKey.arrowRight]);
      expect(page.tabs, ['a', 'b', 'c']);
      expect(find.textContaining('d'), findsNothing);
    });

    testWidgets('scrolls the row at its end', (tester) async {
      final page = await _pump(
        tester,
        _Page(
          tabs: [for (var i = 0; i < 20; i++) '$i'],
          selected: '0',
          hasButtons: false,
        ),
      );
      final mouse = await _mouse(tester, _rect(tester, '0').center);
      await mouse.down(_rect(tester, '0').center);
      await mouse.moveBy(const Offset(10, 0));
      await mouse.moveTo(const Offset(795, 16));
      for (var i = 0; i < 300; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await tester.pumpAndSettle();
      expect(page.tabs.last, '0');
    });
  });

  group('between two rows', () {
    testWidgets('one that is refused goes home', (tester) async {
      final page = await _pump(
        tester,
        const _Page(other: ['x', 'y'], refused: 'b'),
      );
      final mouse = await _mouse(tester, _rect(tester, 'b').center);
      Future<void> bring(String tab) async {
        await mouse.down(_rect(tester, tab).center);
        await mouse.moveBy(const Offset(10, 0));
        await mouse.moveTo(_rect(tester, 'y').centerLeft + const Offset(10, 0));
        await tester.pumpAndSettle();
        await mouse.up();
        await tester.pumpAndSettle();
      }

      await bring('b');
      expect(page.said, isEmpty);
      expect(page.tabs, ['a', 'b', 'c']);
      await bring('c');
      expect(page.other, ['x', 'c', 'y']);
    });

    testWidgets('a tab goes with the mouse, where room is made', (
      tester,
    ) async {
      final page = await _pump(tester, const _Page(other: ['x', 'y']));
      final mouse = await _mouse(tester, _rect(tester, 'b').center);
      await mouse.down(_rect(tester, 'b').center);
      await mouse.moveBy(const Offset(10, 0));
      await mouse.moveTo(_rect(tester, 'y').centerLeft + const Offset(10, 0));
      await tester.pumpAndSettle();
      expect(_rect(tester, 'y').left, 480);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(page.said, ['b at 1']);
      expect(page.other, ['x', 'b', 'y']);
      expect(page.tabs, ['a', 'c']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tab goes with the keys, and the focus with it', (
      tester,
    ) async {
      final page = await _pump(tester, const _Page(other: ['x', 'y']));
      await _keys(tester, [_tabKey]);
      await _keys(tester, [_alt, LogicalKeyboardKey.enter]);
      await _keys(tester, [LogicalKeyboardKey.arrowDown]);
      await _keys(tester, [LogicalKeyboardKey.enter]);
      expect(page.tabs, ['b', 'c']);
      expect(page.other, contains('a'));
      page.said.clear();
      await _keys(tester, [LogicalKeyboardKey.delete]);
      expect(page.said.single, startsWith('close a'));
    });
  });

  group('scrolling', () {
    testWidgets('shows the selected tab', (tester) async {
      final page = await _pump(
        tester,
        _Page(tabs: [for (var i = 0; i < 20; i++) '$i'], selected: '15'),
      );
      bool isSeen(String tab) {
        final rect = _rect(tester, tab);
        return rect.left >= 30 && rect.right <= 770;
      }

      expect(isSeen('15'), isTrue);
      page.change(() => page.selected = '2');
      await tester.pumpAndSettle();
      expect(isSeen('2'), isTrue);
      await _keys(tester, [_control, LogicalKeyboardKey.keyT]);
      page.change(() => page.selected = 'new1');
      await tester.pumpAndSettle();
      expect(isSeen('new1'), isTrue);
      await _keys(tester, [_tabKey]);
      await _keys(tester, [LogicalKeyboardKey.home]);
      expect(isSeen('0'), isTrue);
    });

    testWidgets('shows a little of the next tab, without buttons', (
      tester,
    ) async {
      final page = await _pump(
        tester,
        _Page(
          tabs: [for (var i = 0; i < 20; i++) '$i'],
          selected: '0',
          hasButtons: false,
        ),
      );
      expect(_rect(tester, '0').left, 0);
      page.change(() => page.selected = '12');
      await tester.pumpAndSettle();
      expect(_rect(tester, '12').right, 800 - 24);
      page.change(() => page.selected = '3');
      await tester.pumpAndSettle();
      expect(_rect(tester, '3').left, 24);
      page.change(() => page.selected = '19');
      await tester.pumpAndSettle();
      expect(_rect(tester, '19').right, 800, reason: 'there is no more');
    });

    testWidgets('by its buttons, which rest at the ends', (tester) async {
      await _pump(
        tester,
        _Page(tabs: [for (var i = 0; i < 9; i++) '$i'], selected: '0'),
      );
      final back = find.byKey(const ValueKey('back'));
      final on = find.byKey(const ValueKey('on'));
      String sign(Finder button) => tester
          .widget<Text>(
            find.descendant(of: button, matching: find.byType(Text)),
          )
          .data!;
      expect((sign(back), sign(on)), ('-', '>'));
      await tester.tap(on);
      await tester.pumpAndSettle();
      expect(_rect(tester, '0').left, 30 - 50);
      expect((sign(back), sign(on)), ('>', '>'));
      final held = await tester.startGesture(tester.getCenter(on));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await held.up();
      await tester.pumpAndSettle();
      expect(_rect(tester, '8').right, 770);
      expect((sign(back), sign(on)), ('>', '-'));
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(_rect(tester, '8').right, 820);
    });

    testWidgets('by a wheel that goes up and down', (tester) async {
      await _pump(
        tester,
        _Page(tabs: [for (var i = 0; i < 20; i++) '$i'], selected: '0'),
      );
      final wheel = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(const Offset(300, 16));
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, 120)));
      await tester.pumpAndSettle();
      expect(_rect(tester, '0').left, 30 - 120);
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, -500)));
      await tester.pumpAndSettle();
      expect(_rect(tester, '0').left, 30);
    });

    testWidgets('leaves the space round the tabs', (tester) async {
      await _pump(
        tester,
        _Page(
          tabs: [for (var i = 0; i < 20; i++) '$i'],
          selected: '19',
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
      );
      expect(_rect(tester, '19').right, 766);
    });
  });

  testWidgets('a new tab comes out of the one before', (tester) async {
    final page = await _pump(tester, const _Page());
    page.change(() => page.tabs.add('d'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_rect(tester, 'd').left, closeTo(_rect(tester, 'c').right, .01));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(_rect(tester, 'd'), const Rect.fromLTWH(600, 0, 200, 32));
  });

  testWidgets('a press on the selected tab is told too', (tester) async {
    final page = await _pump(tester, const _Page());
    await tester.tap(find.text('a*'));
    expect(page.said, ['select a']);
  });

  testWidgets('a screen reader hears tabs, and can do all with them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final page = await _pump(tester, const _Page(fixed: {'c'}));
    SemanticsNode node(String tab) =>
        find.semantics.byLabel(RegExp('^Tab $tab\n')).evaluate().single;
    expect(node('a').label, 'Tab a\nTab 1 of 3');
    expect(node('a').role, SemanticsRole.tab);
    expect(node('a').parent!.role, SemanticsRole.tabBar);
    expect(node('a').getSemanticsData().controlsNodes, {'panel a'});
    expect(
      node('a').getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
    Map<String, int> actions(String tab) => {
      for (final id in node(tab).getSemanticsData().customSemanticsActionIds!)
        CustomSemanticsAction.getAction(id)!.label!: id,
    };
    expect(actions('b').keys, containsAll(['Close', 'Pin', 'Pick up']));
    expect(actions('c').keys, isNot(contains('Close')));
    expect(actions('c').keys, isNot(contains('Pick up')));
    Future<void> act(String tab, String action) async {
      node(tab).owner!.performAction(
        node(tab).id,
        SemanticsAction.customAction,
        actions(tab)[action],
      );
      await tester.pumpAndSettle();
    }

    await act('b', 'Pin');
    await act('b', 'Close');
    expect(page.said, ['pin b', 'close b, then a']);
    semantics.dispose();
  });

  testWidgets('without callbacks it only shows', (tester) async {
    await tester.pumpWidget(
      harness(
        RawTabStrip<int>(
          tabs: const [1, 2],
          selected: 1,
          labelOf: (tab) => '$tab',
          tabBuilder: (context, tab, details) => Text(
            '$tab ${details.canClose} '
            '${details.states.contains(WidgetState.disabled)}',
          ),
        ),
      ),
    );
    expect(find.text('2 false true'), findsOneWidget);
    await tester.tap(find.text('2 false true'), warnIfMissed: false);
    await _keys(tester, [_control, _tabKey]);
    await _keys(tester, [_control, LogicalKeyboardKey.keyW]);
    await _keys(tester, [_control, LogicalKeyboardKey.keyT]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('what is after the tabs stays in sight as they scroll', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await _pump(tester, _Page(hasTrailing: true, direction: direction));
      final add = find.byKey(const ValueKey('add false'));
      double after(Finder finder) => direction == TextDirection.ltr
          ? tester.getRect(finder).left
          : 800 - tester.getRect(finder).right;
      expect(after(add), 3 * 240);

      final page = tester.state<_PageState>(find.byType(_Page));
      page.change(() => page.room = 290);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('on')), findsOne);
      expect(tester.getRect(add).width, 32);
      expect((after(add) - after(find.byKey(const ValueKey('on')))).abs(), 30);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the empty rest of the row takes a tab too', (tester) async {
    for (final direction in TextDirection.values) {
      await _pump(
        tester,
        _Page(other: const ['x'], hasTrailing: true, direction: direction),
      );
      final page = tester.state<_PageState>(find.byType(_Page));
      final drag = await tester.startGesture(
        tester.getCenter(find.text('a*')),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveBy(const Offset(0, 20));
      await tester.pump();
      final x = tester.getCenter(find.text('x'));
      await drag.moveTo(
        Offset(direction == TextDirection.ltr ? 780 : 20, x.dy),
      );
      await tester.pumpAndSettle();
      await drag.up();
      await tester.pumpAndSettle();
      expect(page.said, ['a at 1'], reason: direction.name);
      expect(page.other, ['x', 'a']);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a press on the empty rest goes to what is behind', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      harness(
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => presses++,
              ),
            ),
            RawTabStrip<String>(
              tabs: const ['a', 'b'],
              selected: 'a',
              labelOf: (tab) => tab,
              onChanged: (_) {},
              tabBuilder: (context, tab, _) =>
                  SizedBox(height: 32, child: Text(tab)),
            ),
          ],
        ),
      ),
    );
    await tester.tapAt(const Offset(600, 16));
    await tester.tapAt(const Offset(300, 16));
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('a screen reader finds only the tabs in a row that scrolls', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final page = await _pump(tester, const _Page());
    page.change(() => page.room = 250);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('on')), findsOne);
    final pressed = find.semantics
        .byAction(SemanticsAction.tap)
        .evaluate()
        .map((node) => node.label.split('\n').first);
    expect(pressed.toSet().difference({'Tab a', 'Tab b', 'Tab c'}), isEmpty);
    expect(pressed, contains('Tab a'));
    semantics.dispose();
  });
}
