// A tree whose nodes are selected with what is under them, whose children are
// loaded as they are needed, and whose rows do something of their own on a press.
import 'dart:async';
import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

final _files = <String, List<String>>{};

RawTreeController<String> _checks({
  Set<String> selected = const {},
  Set<String> expanded = const {},
}) {
  final c = RawTreeController<String>(
    roots: const ['src', 'test', 'README.md'],
    childrenOf: (node) => _files[node] ?? const [],
    multiSelectionEnabled: true,
    selectsDescendants: true,
    selected: selected,
    expanded: expanded,
  );
  addTearDown(c.dispose);
  return c;
}

// Folders whose files come when [_answer] is called.
final _asked = <String>[];
final _answers = <String, Completer<List<String>>>{};

RawTreeController<String> _loads({
  List<String> roots = const ['Photos', 'Music'],
  Set<String> expanded = const {},
}) => RawTreeController<String>(
  roots: roots,
  childrenOf: (node) => _files[node] ?? const [],
  hasChildrenToLoad: (node) => !node.contains('.') && !_files.containsKey(node),
  loadChildren: (node) async {
    _asked.add(node);
    _files[node] = await (_answers[node] = Completer()).future;
  },
  expanded: expanded,
);

late RawTreeItem<String> Function(String node) _item;

Widget _tree(
  RawTreeController<String> c, {
  ValueChanged<RawTreeItem<String>>? onPressed,
  ValueChanged<String>? onActivate,
  ValueChanged<RawTreeMove<String>>? onMove,
}) {
  final items = <String, RawTreeItem<String>>{};
  _item = (node) => items[node]!;
  return harness(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 300,
        child: RawTree<String>(
          controller: c,
          labelOf: (node) => node,
          onPressed: onPressed,
          onActivate: onActivate,
          onMove: onMove,
          lineBuilder: (context, depth) => const SizedBox(height: 2),
          rowBuilder: (context, item) {
            items[item.row.node] = item;
            return SizedBox(
              height: 40,
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: item.select,
                    child: SizedBox(
                      key: ValueKey('box ${item.row.node}'),
                      width: 40,
                      height: 40,
                    ),
                  ),
                  Text(item.row.node),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

Finder _box(String node) => find.byKey(ValueKey('box $node'));

void main() {
  setUp(() {
    _asked.clear();
    _answers.clear();
    _files
      ..clear()
      ..addAll({
        'src': ['lib', 'main.dart'],
        'lib': ['a.dart', 'b.dart'],
        'test': ['a_test.dart'],
      });
  });

  group('selected with what is under it', () {
    test('a folder selects all in it, also what is closed', () {
      final c = _checks()..select('src');
      expect(c.selected, {'src', 'lib', 'a.dart', 'b.dart', 'main.dart'});
      expect(c.isPartlySelected('src'), isFalse);
      c.select('src');
      expect(c.selected, isEmpty);
    });

    test('a folder is partly selected while some in it is', () {
      final c = _checks()..select('a.dart');
      expect(c.selected, {'a.dart'});
      for (final folder in ['lib', 'src']) {
        expect(c.isPartlySelected(folder), isTrue, reason: folder);
        expect(c.isSelected(folder), isFalse, reason: folder);
      }
      expect(c.isPartlySelected('test'), isFalse);
      c.select('b.dart');
      expect(c.selected, {'a.dart', 'b.dart', 'lib'});
      expect(c.isPartlySelected('lib'), isFalse);
      expect(c.isPartlySelected('src'), isTrue);
      c.select('main.dart');
      expect(c.isSelected('src'), isTrue);
      expect(c.isPartlySelected('src'), isFalse);
      c.select('a.dart');
      expect(c.selected, {'b.dart', 'main.dart'});
      expect(c.isPartlySelected('lib'), isTrue);
    });

    test('a press on one that is partly selected selects the rest', () {
      final c = _checks()
        ..select('a.dart')
        ..select('src');
      expect(c.selected, {'src', 'lib', 'a.dart', 'b.dart', 'main.dart'});
    });

    test('what comes into a selected folder is selected', () {
      final c = _checks()..select('lib');
      _files['lib'] = ['a.dart', 'b.dart', 'new'];
      _files['new'] = ['c.dart'];
      c.refresh();
      expect(c.isSelected('new'), isTrue);
      expect(c.isSelected('c.dart'), isTrue);
      expect(c.isSelected('lib'), isTrue);

      c.select('c.dart');
      expect(c.isPartlySelected('lib'), isTrue);
      _files['lib'] = ['a.dart', 'b.dart'];
      c.refresh();
      expect(c.isSelected('lib'), isTrue, reason: 'the rest is selected');
    });

    test('from code', () {
      final c = _checks(selected: {'lib'});
      expect(c.selected, {'lib', 'a.dart', 'b.dart'});
      expect(c.isPartlySelected('src'), isTrue);
      var told = 0;
      c.addListener(() => told++);
      c.selected = {'a_test.dart', 'README.md'};
      expect(c.selected, {'a_test.dart', 'test', 'README.md'});
      expect(c.isPartlySelected('src'), isFalse);
      expect(told, 1);
      c.selected = {'a.dart'};
      expect(c.isPartlySelected('src'), isTrue);
      c.selected = {};
      expect(c.selected, isEmpty);
      expect(c.isPartlySelected('src'), isFalse);
    });

    test('without it a folder is selected alone', () {
      final c = RawTreeController<String>(
        roots: const ['src'],
        childrenOf: (node) => _files[node] ?? const [],
        multiSelectionEnabled: true,
      )..select('src');
      addTearDown(c.dispose);
      expect(c.selected, {'src'});
      c.select('a.dart');
      expect(c.selected, {'src', 'a.dart'});
      expect(c.isPartlySelected('lib'), isFalse);
    });

    test('one at a time where several are not allowed', () {
      RawTreeController<String> one({Set<String> selected = const {}}) =>
          RawTreeController<String>(
            roots: const ['src'],
            childrenOf: (node) => const [],
            selected: selected,
          );
      final c = one(selected: {'src'});
      addTearDown(c.dispose);
      expect(c.isSelected('src'), isTrue);
      expect(() => c.selected = {'a', 'b'}, throwsAssertionError);
      expect(() => one(selected: {'a', 'b'}), throwsAssertionError);
      expect(
        () => RawTreeController<String>(
          roots: const [],
          childrenOf: (node) => const [],
          selectsDescendants: true,
        ),
        throwsAssertionError,
      );
    });
  });

  test('what is open can be read and set', () {
    final c = _checks(expanded: {'src'});
    expect(c.expanded, {'src'});
    var told = 0;
    c.addListener(() => told++);
    c.expanded = {'test', 'lib'};
    expect(c.expanded, {'test', 'lib'});
    expect(told, 1);
    expect(c.rows.map((row) => row.node), [
      'src',
      'test',
      'a_test.dart',
      'README.md',
    ]);
  });

  group('children that are loaded', () {
    testWidgets('a folder gets them as it opens, once', (tester) async {
      final c = _loads();
      addTearDown(c.dispose);
      await tester.pumpWidget(_tree(c));
      expect(_item('Photos').hasChildren, isTrue);
      await tester.tap(find.text('Photos'));
      await tester.pump();
      expect(_asked, ['Photos']);
      expect(c.isLoading('Photos'), isTrue);
      expect(_item('Photos').loading, isTrue);
      expect(_item('Photos').expanded, isTrue);
      expect(_item('Music').loading, isFalse);

      _answers['Photos']!.complete(['a.jpg', 'Sea']);
      await tester.pumpAndSettle();
      expect(_item('Photos').loading, isFalse);
      expect(find.text('a.jpg'), findsOne);
      expect(_item('Sea').hasChildren, isTrue);

      await tester.tap(find.text('Photos'));
      await tester.pump();
      expect(find.text('a.jpg'), findsNothing);
      await tester.tap(find.text('Photos'));
      await tester.pump();
      expect(find.text('a.jpg'), findsOne);
      expect(_asked, ['Photos']);
    });

    testWidgets('one that is closed meanwhile stays closed', (tester) async {
      final c = _loads();
      addTearDown(c.dispose);
      await tester.pumpWidget(_tree(c));
      c.toggle('Photos');
      await tester.pump();
      c.toggle('Photos');
      await tester.pump();
      expect(_item('Photos').expanded, isFalse);
      expect(_item('Photos').loading, isTrue);
      c
        ..toggle('Photos')
        ..toggle('Photos');
      expect(_asked, ['Photos'], reason: 'they are on their way already');
      _answers['Photos']!.complete(['a.jpg']);
      await tester.pumpAndSettle();
      expect(find.text('a.jpg'), findsNothing);
      c.expand('Photos');
      await tester.pump();
      expect(find.text('a.jpg'), findsOne);
      expect(_asked, ['Photos']);
    });

    testWidgets('an empty one closes and has no arrow', (tester) async {
      final c = _loads();
      addTearDown(c.dispose);
      await tester.pumpWidget(_tree(c));
      c.expand('Photos');
      _answers['Photos']!.complete([]);
      await tester.pumpAndSettle();
      expect(_item('Photos').expanded, isFalse);
      expect(_item('Photos').hasChildren, isFalse);
    });

    test('after an error it is closed, and can be opened again', () async {
      final errors = <Object>[];
      late RawTreeController<String> c;
      await runZonedGuarded(() async {
        c = _loads()..expand('Photos');
        _answers['Photos']!.completeError('offline');
        await pumpEventQueue();
      }, (error, _) => errors.add(error));
      addTearDown(c.dispose);
      expect(errors, ['offline']);
      expect(c.isLoading('Photos'), isFalse);
      expect(c.isExpanded('Photos'), isFalse);
      expect(c.hasChildren('Photos'), isTrue);
      c.expand('Photos');
      expect(_asked, ['Photos', 'Photos']);
      _answers['Photos']!.complete(['a.jpg']);
      await pumpEventQueue();
      expect(c.isExpanded('Photos'), isTrue);
    });

    test('opened from code', () async {
      final c = _loads(expanded: {'Photos'});
      addTearDown(c.dispose);
      expect(_asked, ['Photos']);
      c.expandAll();
      expect(_asked, ['Photos'], reason: 'all of them would be too much');
      c.expandAll(under: 'Music');
      expect(_asked, ['Photos', 'Music']);
      _answers['Photos']!.complete(['Sea']);
      await pumpEventQueue();
      c.expanded = {'Photos', 'Sea'};
      expect(_asked, ['Photos', 'Music', 'Sea']);
    });

    test('a tree that is gone when they come', () async {
      final c = _loads()..expand('Photos');
      c.dispose();
      _answers['Photos']!.complete(['a.jpg']);
      await pumpEventQueue();
    });

    test('they are selected as their folder is', () async {
      final c = RawTreeController<String>(
        roots: const ['Photos'],
        childrenOf: (node) => _files[node] ?? const [],
        hasChildrenToLoad: (node) => node == 'Photos' && _files[node] == null,
        loadChildren: (node) async => _files[node] = ['a.jpg'],
        multiSelectionEnabled: true,
        selectsDescendants: true,
      )..select('Photos');
      addTearDown(c.dispose);
      expect(c.selected, {'Photos'});
      c.expand('Photos');
      await pumpEventQueue();
      expect(c.selected, {'Photos', 'a.jpg'});
    });

    testWidgets('keys and a screen reader meanwhile', (tester) async {
      final semantics = tester.ensureSemantics();
      final c = _loads(roots: const ['Photos']);
      addTearDown(c.dispose);
      await tester.pumpWidget(_tree(c));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(
        tester.getSemantics(find.text('Photos')),
        isSemantics(label: 'Photos', value: 'Loading', isExpanded: true),
      );
      // Nothing to go to yet.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      _answers['Photos']!.complete(['a.jpg']);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Photos')),
        isSemantics(label: 'Photos', value: '', isFocused: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('a.jpg')),
        isSemantics(label: 'a.jpg', isFocused: true),
      );
      semantics.dispose();
    });

    testWidgets('something that is dragged opens one and goes into it', (
      tester,
    ) async {
      final moves = <RawTreeMove<String>>[];
      final c = _loads(roots: const ['Photos', 'a.jpg', 'b.jpg']);
      addTearDown(c.dispose);
      await tester.pumpWidget(_tree(c, onMove: moves.add));
      Future<TestGesture> drag(Offset to) async {
        final mouse = await tester.startGesture(
          tester.getCenter(find.text('b.jpg')),
          kind: PointerDeviceKind.mouse,
        );
        for (final at in [const Offset(0, -10), const Offset(0, -20)]) {
          await mouse.moveBy(at);
          await tester.pump();
        }
        await mouse.moveTo(tester.getCenter(find.text('Photos')) + to);
        await tester.pump();
        return mouse;
      }

      RawTreeMove<String> move(String? parent, int index) => RawTreeMove(
        node: 'b.jpg',
        fromParent: null,
        fromIndex: 2,
        parent: parent,
        index: index,
      );

      var mouse = await drag(Offset.zero);
      expect(_item('Photos').isTarget, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(_asked, ['Photos']);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(moves, [move('Photos', 0)]);

      // Nothing is in it yet, so its lower edge is the place behind it.
      moves.clear();
      c.expand('Photos');
      await tester.pump();
      mouse = await drag(const Offset(0, 15));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(moves, [move(null, 1)]);
      _answers['Photos']!.complete([]);
      await tester.pumpAndSettle();
    });
  });

  group('a press of its own', () {
    testWidgets('a press and Enter do it, and nothing else', (tester) async {
      final pressed = <String>[], activated = <String>[];
      final c = _checks();
      await tester.pumpWidget(
        _tree(
          c,
          onPressed: (item) => pressed.add(item.row.node),
          onActivate: activated.add,
        ),
      );
      await tester.tap(find.text('src'));
      await tester.tap(find.text('README.md'));
      await tester.pump();
      expect(pressed, ['src', 'README.md']);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, ['src', 'README.md', 'README.md']);
      expect(activated, isEmpty);
      expect(c.expanded, isEmpty);
      expect(c.selected, isEmpty);
    });

    testWidgets('Space selects where several can be, and a box does', (
      tester,
    ) async {
      final pressed = <String>[];
      final c = _checks();
      await tester.pumpWidget(
        _tree(c, onPressed: (item) => pressed.add(item.row.node)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(c.isSelected('src'), isTrue);
      await tester.tapAt(tester.getCenter(_box('test')));
      await tester.pump();
      expect(c.isSelected('a_test.dart'), isTrue);
      expect(_item('test').selected, isTrue);
      expect(pressed, isEmpty);
    });

    testWidgets('Space does the same as a press where one can be', (
      tester,
    ) async {
      final pressed = <String>[];
      final c = _loads();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _tree(c, onPressed: (item) => pressed.add(item.row.node)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(pressed, ['Photos']);
      expect(c.selected, isEmpty);
    });

    testWidgets('a screen reader hears a check box and can do all', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final pressed = <String>[];
      final c = _checks(selected: {'a.dart'});
      await tester.pumpWidget(
        _tree(c, onPressed: (item) => pressed.add(item.row.node)),
      );
      SemanticsNode node() => tester.getSemantics(find.text('src'));
      SemanticsData data() => node().getSemanticsData();
      void act(SemanticsAction action, [Object? args]) =>
          node().owner!.performAction(node().id, action, args);
      expect(_item('src').partlySelected, isTrue);
      expect(data().flagsCollection.isChecked, CheckedState.mixed);
      expect(data().flagsCollection.isExpanded, Tristate.isFalse);
      expect(data().flagsCollection.isSelected, Tristate.none);
      expect(data().label, 'src');
      expect(data().hint, 'level 1, 1 of 3');

      act(SemanticsAction.expand);
      await tester.pump();
      expect(c.isExpanded('src'), isTrue);
      expect(pressed, isEmpty, reason: 'to open it is no press');
      expect(data().flagsCollection.isExpanded, Tristate.isTrue);
      act(SemanticsAction.collapse);
      await tester.pump();
      expect(c.isExpanded('src'), isFalse);

      act(
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Select src'),
        ),
      );
      await tester.pump();
      expect(c.isSelected('src'), isTrue);
      expect(data().flagsCollection.isChecked, CheckedState.isTrue);
      act(SemanticsAction.tap);
      await tester.pump();
      expect(pressed, ['src']);
      semantics.dispose();
    });
  });
}
