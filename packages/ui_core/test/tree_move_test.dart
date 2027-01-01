// Putting the nodes of a tree in another place: with a mouse, a finger, the
// keyboard and a screen reader.
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// An app with files in folders: the names of folders end in a slash.
class _Files extends StatefulWidget {
  const _Files({
    this.multiple = false,
    this.canMove,
    this.trash = false,
    this.card = false,
  });

  final bool multiple;
  final bool Function(RawTreeMove<String> move)? canMove;
  // A bin beside the tree, in the same area.
  final bool trash;
  // A small card goes along, and not the row.
  final bool card;

  @override
  State<_Files> createState() => _FilesState();
}

class _FilesState extends State<_Files> {
  final top = ['lib/', 'test/', 'README', 'docs/'];
  final under = <String, List<String>>{
    'lib/': ['a', 'src/', 'b'],
    'src/': ['x', 'y'],
    'test/': ['t'],
    'docs/': ['d'],
  };
  late final tree = RawTreeController<String>(
    roots: top,
    childrenOf: (node) => under[node] ?? const [],
    multiSelectionEnabled: widget.multiple,
  );
  final moves = <RawTreeMove<String>>[];
  final binned = <String>[];
  final shown = <String, RawTreeItem<String>>{};
  RawTreeItem<String>? copied;

  List<String> listOf(String? parent) => parent == null ? top : under[parent]!;

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  bool _canMove(RawTreeMove<String> move) {
    final parent = move.parent;
    if (parent != null && !parent.endsWith('/')) return false;
    return widget.canMove?.call(move) ?? true;
  }

  @override
  Widget build(BuildContext context) {
    final files = SingleChildScrollView(
      child: RawTree<String>(
        controller: tree,
        labelOf: (node) => node,
        semanticLabel: 'Files',
        canMove: _canMove,
        onMove: (move) {
          moves.add(move);
          listOf(move.fromParent).removeAt(move.fromIndex);
          listOf(move.parent).insert(move.index, move.node);
          tree.roots = top;
        },
        lineBuilder: (context, depth) =>
            SizedBox(key: ValueKey('line $depth'), height: 2),
        feedbackBuilder: !widget.card
            ? null
            : (context, drag) => SizedBox(
                width: 80,
                height: 20,
                child: Text('card ${drag.taken} ${drag.items.length}'),
              ),
        rowBuilder: (context, item) {
          final isCopy =
              context.widget is! RawButton &&
              context.findAncestorWidgetOfExactType<RawButton>() == null;
          final node = item.row.node;
          isCopy ? copied = item : shown[node] = item;
          return Padding(
            padding: EdgeInsetsDirectional.only(start: 16.0 * item.row.depth),
            child: SizedBox(
              height: 40,
              child: Text(
                isCopy
                    ? 'copy of $node'
                    : item.isTarget
                    ? '$node here'
                    : node,
              ),
            ),
          );
        },
      ),
    );
    if (!widget.trash) return SizedBox.expand(child: files);
    return RawDragArea(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 400, child: files),
          RawDragTarget<String>(
            label: 'Bin',
            onAccept: (drag) => setState(() {
              binned.addAll(drag.items);
              top.removeWhere(drag.items.contains);
              for (final list in under.values) {
                list.removeWhere(drag.items.contains);
              }
              tree.roots = top;
            }),
            builder: (context, drag) => SizedBox(
              width: 200,
              height: 40,
              child: Text(drag == null ? 'Bin' : 'Bin here'),
            ),
          ),
        ],
      ),
    );
  }
}

Future<_FilesState> _open(
  WidgetTester tester,
  _Files files, {
  TextDirection direction = TextDirection.ltr,
  List<String> open = const [],
}) async {
  await tester.pumpWidget(harness(files, textDirection: direction));
  final state = tester.state<_FilesState>(find.byType(_Files));
  open.forEach(state.tree.expand);
  await tester.pump();
  return state;
}

// A point in the row of [node], [down] of its height from the top.
Offset _in(WidgetTester tester, String node, [double down = .5]) {
  final row = tester.getRect(
    find.ancestor(
      of: find.textContaining(RegExp('^$node( here)?\$')),
      matching: find.byType(RawButton),
    ),
  );
  return Offset(row.left + 100, row.top + row.height * down);
}

Future<TestGesture> _take(
  WidgetTester tester,
  String node, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
}) async {
  final pointer = await tester.startGesture(_in(tester, node), kind: kind);
  if (kind == PointerDeviceKind.touch) {
    await tester.pump(const Duration(milliseconds: 600));
  }
  await pointer.moveBy(const Offset(20, 0));
  await tester.pump();
  return pointer;
}

Future<void> _to(WidgetTester tester, TestGesture pointer, Offset at) async {
  await pointer.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
}

Future<void> _drop(WidgetTester tester, TestGesture pointer) async {
  await pointer.up();
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

Future<void> _pickUp(WidgetTester tester, String node) async {
  Focus.of(tester.element(find.text(node))).requestFocus();
  await tester.pump();
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await _key(tester, LogicalKeyboardKey.enter);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.pump();
}

Matcher _move(String node, (String?, int) from, (String?, int) to) =>
    isA<RawTreeMove<String>>()
        .having((move) => move.node, 'node', node)
        .having((move) => (move.fromParent, move.fromIndex), 'from', from)
        .having((move) => (move.parent, move.index), 'to', to);

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a node goes between two others (${kind.name})', (
      tester,
    ) async {
      final files = await _open(tester, const _Files());
      final pointer = await _take(tester, 'README', kind: kind);
      expect(find.text('copy of README'), findsOneWidget);
      expect(files.shown['README']!.states, contains(WidgetState.dragged));
      expect(files.copied!.states, isEmpty);
      await _to(tester, pointer, _in(tester, 'test/', .1));
      final line = tester.getRect(find.byKey(const ValueKey('line 0')));
      // Half on each row.
      expect(line.center.dy, closeTo(_in(tester, 'test/', 0).dy, .01));
      await _drop(tester, pointer);
      expect(files.moves, [_move('README', (null, 2), (null, 1))]);
      expect(files.top, ['lib/', 'README', 'test/', 'docs/']);
      expect(find.byKey(const ValueKey('line 0')), findsNothing);
      expect(
        files.shown['README']!.states,
        isNot(contains(WidgetState.dragged)),
      );
      // It was pressed, but not as a click.
      expect(files.tree.selected, isEmpty);
    });
  }

  testWidgets('a card of its own goes along, under the pointer', (
    tester,
  ) async {
    final files = await _open(tester, const _Files(card: true));
    final pointer = await _take(tester, 'README');
    final at = tester.getRect(find.text('README')).bottomRight;
    await _to(tester, pointer, at);
    expect(find.text('copy of README'), findsNothing);
    expect(
      tester.getRect(find.text('card README 1')).inflate(1).contains(at),
      isTrue,
    );
    await _drop(tester, pointer);
    expect(files.moves, isEmpty);
    expect(find.text('card README 1'), findsNothing);
  });

  testWidgets('away from its row it is narrower, and beside the pointer', (
    tester,
  ) async {
    await _open(tester, const _Files(trash: true));
    final pointer = await _take(tester, 'README');
    Rect held() => tester.getRect(find.text('copy of README'));
    expect(held().width, 400);
    final bin = tester.getCenter(find.text('Bin'));
    await _to(tester, pointer, bin);
    await tester.pump(const Duration(milliseconds: 200));
    expect(held().width, 240);
    expect(held().topLeft, bin + const Offset(12, 10));
    final docs = _in(tester, 'docs/');
    await _to(tester, pointer, docs);
    await tester.pump(const Duration(milliseconds: 200));
    expect(held().topLeft, docs + const Offset(12, 10));
    final row = tester.getCenter(find.text('README'));
    await _to(tester, pointer, row);
    await tester.pump(const Duration(milliseconds: 200));
    expect(held().width, 400);
    expect(held().contains(row), isTrue);
    await _drop(tester, pointer);
  });

  testWidgets('a node goes into a folder', (tester) async {
    final files = await _open(tester, const _Files());
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'docs/'));
    expect(files.shown['docs/']!.isTarget, isTrue);
    expect(find.byKey(const ValueKey('line 0')), findsNothing);
    await _drop(tester, pointer);
    expect(files.moves, [_move('README', (null, 2), ('docs/', 1))]);
    expect(files.shown['docs/']!.isTarget, isFalse);
  });

  testWidgets('a file takes nothing into it: it goes beside it', (
    tester,
  ) async {
    final files = await _open(tester, const _Files(), open: ['lib/']);
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'a', .6));
    expect(files.shown['a']!.isTarget, isFalse);
    expect(find.byKey(const ValueKey('line 1')), findsOneWidget);
    await _drop(tester, pointer);
    expect(files.moves, [_move('README', (null, 2), ('lib/', 1))]);
  });

  testWidgets('behind the last node in an open folder, and behind the folder', (
    tester,
  ) async {
    final files = await _open(tester, const _Files(), open: ['lib/']);
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'b', .9));
    expect(find.byKey(const ValueKey('line 1')), findsOneWidget);
    await _to(tester, pointer, _in(tester, 'test/', .1));
    expect(find.byKey(const ValueKey('line 0')), findsOneWidget);
    await _to(tester, pointer, _in(tester, 'b', .9));
    await _drop(tester, pointer);
    expect(files.moves, [_move('README', (null, 2), ('lib/', 3))]);
  });

  testWidgets('the lower end of an open folder is before what is in it', (
    tester,
  ) async {
    final files = await _open(tester, const _Files(), open: ['lib/']);
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'lib/', .9));
    await _drop(tester, pointer);
    expect(files.moves, [_move('README', (null, 2), ('lib/', 0))]);
  });

  testWidgets('below the last row it goes to the end of the top', (
    tester,
  ) async {
    final files = await _open(tester, const _Files(), open: ['docs/']);
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'd', 1) + const Offset(0, 90));
    expect(find.byKey(const ValueKey('line 0')), findsOneWidget);
    await _drop(tester, pointer);
    expect(files.moves, [_move('README', (null, 2), (null, 3))]);
  });

  testWidgets('a folder does not go into itself', (tester) async {
    final files = await _open(tester, const _Files(), open: ['lib/', 'src/']);
    final pointer = await _take(tester, 'lib/');
    for (final node in ['a', 'src/', 'y', 'b']) {
      await _to(tester, pointer, _in(tester, node));
      expect(files.shown.values.where((item) => item.isTarget), isEmpty);
      expect(find.byKey(const ValueKey('line 1')), findsNothing);
      expect(find.byKey(const ValueKey('line 2')), findsNothing);
    }
    await _drop(tester, pointer);
    expect(files.moves, isEmpty);
  });

  testWidgets('a place that is refused shows nothing and takes nothing', (
    tester,
  ) async {
    final files = await _open(
      tester,
      _Files(canMove: (move) => move.parent == 'docs/'),
    );
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'test/'));
    expect(files.shown['test/']!.isTarget, isFalse);
    await _drop(tester, pointer);
    expect(files.moves, isEmpty);
    expect(find.text('copy of README'), findsNothing);
  });

  testWidgets('where a folder sorts its files, a file in it stands for it', (
    tester,
  ) async {
    final files = await _open(
      tester,
      // Only to the end of a folder: the app sorts.
      _Files(canMove: (move) => move.parent == 'lib/' && move.index == 3),
      open: ['lib/'],
    );
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'a', .1));
    expect(files.shown['lib/']!.isTarget, isTrue);
    await _drop(tester, pointer);
    expect(files.moves, [_move('README', (null, 2), ('lib/', 3))]);
  });

  testWidgets('a closed folder opens under it and closes when it goes on', (
    tester,
  ) async {
    final files = await _open(tester, const _Files());
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'lib/'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(files.tree.isExpanded('lib/'), isTrue);
    await _to(tester, pointer, _in(tester, 'src/'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(files.tree.isExpanded('src/'), isTrue);
    // Over another file of lib/: src/ closes and lib/ stays.
    await _to(tester, pointer, _in(tester, 'a'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(files.tree.isExpanded('src/'), isFalse);
    expect(files.tree.isExpanded('lib/'), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(files.tree.isExpanded('lib/'), isFalse);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(files.moves, isEmpty);
  });

  testWidgets('the selected ones go together, once each and in order', (
    tester,
  ) async {
    final files = await _open(
      tester,
      const _Files(multiple: true),
      open: ['lib/'],
    );
    // b before a, and src/ with what is in it.
    for (final node in ['b', 'README', 'a']) {
      files.tree.select(node);
    }
    await tester.pump();
    final pointer = await _take(tester, 'a');
    expect(files.shown['b']!.states, contains(WidgetState.dragged));
    await _to(tester, pointer, _in(tester, 'docs/'));
    await _drop(tester, pointer);
    expect(files.moves, [
      _move('a', ('lib/', 0), ('docs/', 1)),
      _move('b', ('lib/', 1), ('docs/', 2)),
      _move('README', (null, 2), ('docs/', 3)),
    ]);
    expect(files.under['docs/'], ['d', 'a', 'b', 'README']);
    expect(files.tree.selected, {'a', 'b', 'README'});
  });

  testWidgets('one in a folder that is selected too goes with it', (
    tester,
  ) async {
    final files = await _open(
      tester,
      const _Files(multiple: true),
      open: ['lib/'],
    );
    for (final node in ['lib/', 'a']) {
      files.tree.select(node);
    }
    await tester.pump();
    final pointer = await _take(tester, 'lib/');
    await _to(tester, pointer, _in(tester, 'docs/'));
    await _drop(tester, pointer);
    expect(files.moves, [_move('lib/', (null, 0), ('docs/', 1))]);
  });

  testWidgets('a node that the app takes away while it is held', (
    tester,
  ) async {
    final files = await _open(tester, const _Files());
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'docs/'));
    files.top.remove('README');
    files.tree.roots = files.top;
    await tester.pump();
    await tester.pump();
    expect(find.text('copy of README'), findsNothing);
    expect(files.shown['docs/']!.isTarget, isFalse);
    await _drop(tester, pointer);
    expect(files.moves, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the number of nodes changes while one is held', (tester) async {
    final files = await _open(tester, const _Files());
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'docs/', .1));
    files.top
      ..remove('docs/')
      ..insert(0, 'new');
    files.tree.roots = files.top;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await _to(tester, pointer, _in(tester, 'new', .1));
    await _drop(tester, pointer);
    expect(files.top, ['README', 'new', 'lib/', 'test/']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('below the tree is its last place, and beside that none', (
    tester,
  ) async {
    final tree = RawTreeController<String>(
      roots: const ['a', 'b', 'c'],
      childrenOf: (node) => const [],
    );
    addTearDown(tree.dispose);
    final moves = <RawTreeMove<String>>[];
    await tester.pumpWidget(
      harness(
        RawDragArea(
          child: SingleChildScrollView(
            child: SizedBox(
              height: 2000,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 300,
                    child: RawTree<String>(
                      controller: tree,
                      labelOf: (node) => node,
                      onMove: moves.add,
                      lineBuilder: (context, depth) =>
                          const SizedBox(height: 2),
                      rowBuilder: (context, item) =>
                          SizedBox(height: 40, child: Text(item.row.node)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    for (final (x, count) in [(500.0, 0), (100.0, 1)]) {
      final pointer = await _take(tester, 'a');
      await _to(tester, pointer, Offset(x, 400));
      await _drop(tester, pointer);
      expect(moves, hasLength(count));
    }
    expect(moves.single.index, 2);
  });

  testWidgets('a node goes to a target beside the tree', (tester) async {
    final files = await _open(tester, const _Files(trash: true));
    final pointer = await _take(tester, 'README');
    await _to(tester, pointer, _in(tester, 'docs/'));
    expect(files.shown['docs/']!.isTarget, isTrue);
    await _to(tester, pointer, tester.getCenter(find.text('Bin')));
    expect(files.shown['docs/']!.isTarget, isFalse);
    expect(find.text('Bin here'), findsOneWidget);
    await _drop(tester, pointer);
    expect(files.binned, ['README']);
    expect(files.moves, isEmpty);
  });

  testWidgets('its folders are moved and take tasks from a list', (
    tester,
  ) async {
    final tree = RawTreeController<String>(
      roots: const ['Home', 'Work', 'Garden'],
      childrenOf: (node) => const [],
    );
    addTearDown(tree.dispose);
    final moves = <RawTreeMove<String>>[], filed = <(List<int>, String)>[];
    await tester.pumpWidget(
      harness(
        RawDragArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 300,
                child: RawTree<String>(
                  controller: tree,
                  labelOf: (node) => node,
                  onMove: moves.add,
                  lineBuilder: (context, depth) =>
                      const SizedBox(key: ValueKey('line'), height: 2),
                  rowBuilder: (context, item) => RawDragTarget<int>(
                    label: item.row.node,
                    onAccept: (drag) => filed.add((drag.items, item.row.node)),
                    builder: (context, drag) => SizedBox(
                      height: 40,
                      child: Text(
                        drag == null ? item.row.node : '${item.row.node} here',
                      ),
                    ),
                  ),
                ),
              ),
              RawDraggable<int>(
                data: 7,
                label: 'Task',
                builder: (context, states) =>
                    const SizedBox(width: 100, height: 40, child: Text('Task')),
              ),
            ],
          ),
        ),
      ),
    );
    // A task goes into the folder wherever it is over its row.
    final task = await tester.startGesture(
      tester.getCenter(find.text('Task')),
      kind: PointerDeviceKind.mouse,
    );
    await _to(tester, task, _in(tester, 'Work', .1));
    expect(find.text('Work here'), findsOneWidget);
    expect(find.byKey(const ValueKey('line')), findsNothing);
    await _drop(tester, task);
    expect(filed, hasLength(1));
    expect(filed.single.$1, [7]);
    expect(filed.single.$2, 'Work');
    expect(moves, isEmpty);
    // A folder goes between two others.
    final folder = await _take(tester, 'Garden');
    await _to(tester, folder, _in(tester, 'Work', .1));
    expect(find.text('Work here'), findsNothing);
    expect(find.byKey(const ValueKey('line')), findsOneWidget);
    await _drop(tester, folder);
    expect(moves, [_move('Garden', (null, 2), (null, 1))]);
    expect(filed, hasLength(1));
  });

  group('the keyboard', () {
    testWidgets('moves a node up and down, into a folder and out', (
      tester,
    ) async {
      final files = await _open(tester, const _Files());
      await _pickUp(tester, 'README');
      expect(files.shown['README']!.states, contains(WidgetState.dragged));
      expect(find.text('copy of README'), findsNothing);
      // Where it is.
      expect(find.byKey(const ValueKey('line 0')), findsOneWidget);
      // In test/, which is closed.
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(files.shown['test/']!.isTarget, isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(files.tree.isExpanded('test/'), isTrue);
      expect(find.byKey(const ValueKey('line 1')), findsOneWidget);
      // Behind t.
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(files.moves, [_move('README', (null, 2), ('test/', 1))]);
      expect(
        Focus.of(tester.element(find.text('README'))).hasPrimaryFocus,
        isTrue,
      );
      // And out of it again, behind it.
      await _pickUp(tester, 'README');
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(files.moves.last, _move('README', ('test/', 1), (null, 2)));
      expect(files.tree.selected, isEmpty);
    });

    testWidgets('puts a node into a closed folder, and the focus stays there', (
      tester,
    ) async {
      final files = await _open(tester, const _Files());
      await _pickUp(tester, 'README');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(files.moves, [_move('README', (null, 2), ('test/', 1))]);
      expect(find.text('README'), findsNothing);
      expect(
        Focus.of(tester.element(find.text('test/'))).hasPrimaryFocus,
        isTrue,
      );
    });

    testWidgets('Escape puts it back', (tester) async {
      final files = await _open(tester, const _Files());
      await _pickUp(tester, 'README');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(files.moves, isEmpty);
      expect(files.shown['test/']!.isTarget, isFalse);
      // The arrows go from row to row again.
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(files.shown['test/']!.states, contains(WidgetState.focused));
    });

    testWidgets('goes on to a target beside the tree', (tester) async {
      final files = await _open(tester, const _Files(trash: true));
      await _pickUp(tester, 'README');
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Bin here'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Bin'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(files.binned, ['README']);
    });

    testWidgets('right to left, into a folder is to the left', (tester) async {
      final files = await _open(
        tester,
        const _Files(),
        direction: TextDirection.rtl,
      );
      await _pickUp(tester, 'README');
      await _key(tester, LogicalKeyboardKey.arrowUp);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(files.tree.isExpanded('test/'), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(files.top, ['lib/', 'test/', 'README', 'docs/']);
    });
  });

  testWidgets(
    'a screen reader moves a node',
    (tester) async {
      final handle = tester.ensureSemantics();
      final files = await _open(tester, const _Files());
      SemanticsNode node() => tester.getSemantics(find.text('README'));
      final data = node().getSemanticsData();
      expect(data.label, 'README');
      expect(
        data.hint,
        'level 1, 3 of 4, '
        '${defaultTargetPlatform == TargetPlatform.macOS ? 'Option' : 'Alt'}'
        '+Enter picks it up, the arrow keys move it',
      );
      final action = data.customSemanticsActionIds!
          .map(CustomSemanticsAction.getAction)
          .singleWhere((action) => action!.label == 'Pick up')!;
      Future<void> perform(SemanticsAction what, [Object? arguments]) async {
        semanticsOwner().performAction(node().id, what, arguments);
        await tester.pump();
        await tester.pump();
      }

      await perform(
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(action),
      );
      expect(node().getSemanticsData().value, 'Files, 3 of 4');
      expect(node().getSemanticsData().increasedValue, 'docs/');
      await perform(SemanticsAction.increase);
      expect(node().getSemanticsData().value, 'docs/');
      await perform(SemanticsAction.decrease);
      await perform(SemanticsAction.decrease);
      expect(node().getSemanticsData().value, 'test/');
      await perform(SemanticsAction.dismiss);
      await tester.pumpAndSettle();
      expect(files.moves, isEmpty);
      await perform(
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(action),
      );
      await perform(SemanticsAction.increase);
      await perform(SemanticsAction.tap);
      await tester.pumpAndSettle();
      expect(files.moves, [_move('README', (null, 2), ('docs/', 1))]);
      handle.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('without onMove nothing is taken', (tester) async {
    final tree = RawTreeController<String>(
      roots: const ['a', 'b'],
      childrenOf: (node) => const [],
    );
    addTearDown(tree.dispose);
    await tester.pumpWidget(
      harness(
        RawTree<String>(
          controller: tree,
          labelOf: (node) => node,
          rowBuilder: (context, item) =>
              SizedBox(height: 40, child: Text(item.row.node)),
        ),
      ),
    );
    final pointer = await tester.startGesture(
      tester.getCenter(find.text('a')),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(0, 50));
    await tester.pump();
    expect(find.text('a'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
  });
}
