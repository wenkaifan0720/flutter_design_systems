// Dragging from one place of a page to another: a card from a list into a folder
// of a tree, with a mouse, a finger, the keyboard and a screen reader.
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A folder of the tree.
class _Folder {
  _Folder(this.name, {this.isLocked = false, this.folders = const []});

  final String name;
  final bool isLocked;
  final List<_Folder> folders;
  final List<String> tasks = [];
}

// A text with a state of its own.
class _Counted extends StatefulWidget {
  const _Counted(this.text);

  final String text;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  Widget build(BuildContext context) => Text(widget.text);
}

// The page of an app: folders at the left, tasks at the right.
class _Page extends StatefulWidget {
  const _Page({
    this.tasks = 8,
    this.chosen = const {},
    this.direction = TextDirection.ltr,
    this.textScale = 1,
    this.isReduced = false,
  });

  final int tasks;
  final Set<String> chosen;
  final TextDirection direction;
  final double textScale;
  final bool isReduced;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  late final tasks = [for (var i = 0; i < widget.tasks; i++) 'Task $i'];
  final paper = _Folder('Paper');
  late final office = _Folder('Office', folders: [paper]);
  late final invoices = _Folder('Invoices');
  late final locked = _Folder('Locked', isLocked: true);
  late final folders = RawTreeController<_Folder>(
    roots: [office, invoices, locked],
    childrenOf: (folder) => folder.folders,
  );
  final list = ScrollController();
  final pressed = <String>[];
  int drops = 0, builds = 0;

  void drop(String task) => setState(() => tasks.remove(task));

  @override
  void dispose() {
    folders.dispose();
    list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    builds++;
    return Directionality(
      textDirection: widget.direction,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          textScaler: TextScaler.linear(widget.textScale),
          disableAnimations: widget.isReduced,
        ),
        child: RawDragArea(
          selected: widget.chosen,
          child: Row(
            children: [
              SizedBox(
                width: 260,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: RawTree<_Folder>(
                    controller: folders,
                    labelOf: (folder) => folder.name,
                    rowBuilder: (context, item) => RawDragTarget<String>(
                      label: item.row.node.name,
                      onWillAccept: (drag) => !item.row.node.isLocked,
                      onAccept: (drag) => setState(() {
                        drops++;
                        item.row.node.tasks.addAll(drag.items);
                        tasks.removeWhere(drag.items.contains);
                      }),
                      onOpen: item.hasChildren && !item.expanded
                          ? item.toggle
                          : null,
                      builder: (context, drag) => SizedBox(
                        height: 40 * widget.textScale,
                        child: Text(
                          drag == null
                              ? item.row.node.name
                              : '${item.row.node.name} <${drag.items.length}',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: list,
                  children: [
                    for (final task in tasks)
                      RawDraggable<String>(
                        key: ValueKey(task),
                        data: task,
                        label: task,
                        onPressed: () => pressed.add(task),
                        builder: (context, states) => SizedBox(
                          height: 60 * widget.textScale,
                          child: Text(
                            states.contains(WidgetState.dragged)
                                ? '$task away'
                                : task,
                          ),
                        ),
                        feedbackBuilder: (context, drag) => SizedBox(
                          width: 120,
                          height: 30,
                          child: Text('carries ${drag.items.length}'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<_PageState> _open(WidgetTester tester, _Page page) async {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(harness(page));
  return tester.state<_PageState>(find.byType(_Page));
}

// Takes [task] with a pointer.
Future<TestGesture> _take(
  WidgetTester tester,
  String task, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
}) async {
  final pointer = await tester.startGesture(
    tester.getCenter(find.text(task)),
    kind: kind,
  );
  if (kind == PointerDeviceKind.touch) {
    await tester.pump(const Duration(milliseconds: 600));
  }
  await pointer.moveBy(const Offset(-20, 0));
  await tester.pump();
  return pointer;
}

Future<void> _moveTo(
  WidgetTester tester,
  TestGesture pointer,
  Offset at,
) async {
  await pointer.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 16));
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

// The focus to [task] with Tab, as somebody at a keyboard.
Future<void> _focus(WidgetTester tester, String task) async {
  Focus.of(tester.element(find.text(task))).requestFocus();
  await tester.pump();
}

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a task goes into a folder (${kind.name})', (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, 'Task 1', kind: kind);
      expect(find.text('carries 1'), findsOneWidget);
      expect(find.text('Task 1 away'), findsOneWidget);
      await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
      expect(find.text('Invoices <1'), findsOneWidget);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(page.invoices.tasks, ['Task 1']);
      expect(page.tasks, isNot(contains('Task 1')));
      expect(page.drops, 1);
      expect(page.pressed, isEmpty);
      expect(find.text('Invoices'), findsOneWidget);
      expect(find.text('carries 1'), findsNothing);
    });
  }

  testWidgets('a task flicked in one move and let go of before a frame', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await tester.startGesture(
      tester.getCenter(find.text('Task 1')),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveTo(tester.getCenter(find.text('Invoices')));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.invoices.tasks, ['Task 1']);
  });

  testWidgets('a finger that moves at once scrolls the list', (tester) async {
    final page = await _open(tester, const _Page(tasks: 30));
    final pointer = await tester.startGesture(
      tester.getCenter(find.text('Task 5')),
    );
    await pointer.moveBy(const Offset(0, -40));
    await pointer.moveBy(const Offset(0, -60));
    await tester.pump();
    expect(page.list.offset, greaterThan(40));
    expect(find.text('carries 1'), findsNothing);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the keys go to the folder that is level with the task', (
    tester,
  ) async {
    final page = await _open(tester, const _Page(tasks: 30));
    // Paper is built last, between the others.
    page.folders.expand(page.office);
    page.list.jumpTo(20);
    await tester.pump();
    await _focus(tester, 'Task 1');
    await _key(tester, LogicalKeyboardKey.space);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(find.text('Paper <1'), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(page.paper.tasks, ['Task 1']);
  });

  group('what goes along', () {
    Rect card(WidgetTester tester) => tester.getRect(find.text('carries 1'));

    Future<void> to(WidgetTester tester, TestGesture pointer, Offset at) async {
      await _moveTo(tester, pointer, at);
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets('stands beside a mouse, and is back in the hand over its '
        'place', (tester) async {
      await _open(tester, const _Page());
      final pointer = await _take(tester, 'Task 1');
      final place = tester.getRect(find.byKey(const ValueKey('Task 1')));
      await to(tester, pointer, const Offset(100, 60));
      expect(card(tester), const Rect.fromLTWH(112, 70, 120, 30));
      await to(tester, pointer, place.center);
      expect(card(tester).inflate(1).contains(place.center), isTrue);
      await pointer.up();
      await tester.pumpAndSettle();
    });

    testWidgets('stands at the other side in Arabic', (tester) async {
      await _open(tester, const _Page(direction: TextDirection.rtl));
      final pointer = await _take(tester, 'Task 1');
      await to(tester, pointer, const Offset(700, 60));
      expect(card(tester), const Rect.fromLTWH(568, 70, 120, 30));
      await to(tester, pointer, const Offset(100, 300));
      expect(card(tester), const Rect.fromLTWH(112, 310, 120, 30));
      await pointer.up();
      await tester.pumpAndSettle();
    });

    testWidgets('turns to the other side at the edge of the window', (
      tester,
    ) async {
      await _open(tester, const _Page());
      final pointer = await _take(tester, 'Task 1');
      await to(tester, pointer, const Offset(760, 590));
      expect(card(tester), const Rect.fromLTWH(628, 550, 120, 30));
      await pointer.up();
      await tester.pumpAndSettle();
    });

    testWidgets('stands above a finger, and below it at the top', (
      tester,
    ) async {
      await _open(tester, const _Page());
      final pointer = await _take(
        tester,
        'Task 1',
        kind: PointerDeviceKind.touch,
      );
      await to(tester, pointer, const Offset(100, 200));
      expect(card(tester).bottom, 164);
      expect(card(tester).left, lessThan(100));
      expect(card(tester).right, greaterThan(100));
      await to(tester, pointer, const Offset(100, 20));
      expect(card(tester).top, 56);
      await pointer.up();
      await tester.pumpAndSettle();
    });

    for (final isReduced in [false, true]) {
      testWidgets('glides there, with Reduce Motion: $isReduced', (
        tester,
      ) async {
        await _open(tester, _Page(isReduced: isReduced));
        final pointer = await _take(tester, 'Task 1');
        await _moveTo(tester, pointer, const Offset(100, 60));
        await tester.pump(const Duration(milliseconds: 16));
        expect(card(tester).left, isReduced ? 112 : lessThan(112));
        await pointer.up();
        await tester.pumpAndSettle();
      });
    }
  });

  testWidgets('a smaller card stays under the pointer', (tester) async {
    await _open(tester, const _Page());
    final from = tester.getRect(find.byKey(const ValueKey('Task 1')));
    final pointer = await tester.startGesture(
      from.bottomRight - const Offset(4, 4),
      kind: PointerDeviceKind.mouse,
    );
    await pointer.moveBy(const Offset(-30, 0));
    await tester.pump();
    final copy = tester.getRect(find.text('carries 1'));
    final at = from.bottomRight - const Offset(34, 4);
    expect(copy.inflate(1).contains(at), isTrue, reason: '$copy has not $at');
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a locked folder refuses it and it goes home', (tester) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Locked')));
    expect(find.text('Locked <1'), findsNothing);
    await pointer.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // On its way.
    expect(find.text('carries 1'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('carries 1'), findsNothing);
    expect(find.text('Task 1'), findsOneWidget);
    expect(page.drops, 0);
  });

  testWidgets('Escape puts it back, wherever the focus is', (tester) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Invoices'), findsOneWidget);
    await tester.pumpAndSettle();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.drops, 0);
    expect(find.text('Task 1'), findsOneWidget);
  });

  testWidgets(
    'a closed folder opens under it, and closes again when it goes on',
    (tester) async {
      final page = await _open(tester, const _Page());
      final pointer = await _take(tester, 'Task 1');
      await _moveTo(tester, pointer, tester.getCenter(find.text('Office')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Paper'), findsNothing);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.text('Paper'), findsOneWidget);
      // Over what is in it the folder stays open.
      await _moveTo(tester, pointer, tester.getCenter(find.text('Paper')));
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Paper <1'), findsOneWidget);
      await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.text('Paper'), findsNothing);
      await pointer.cancel();
      await tester.pumpAndSettle();
      expect(page.drops, 0);
    },
  );

  testWidgets('a folder that opened stays open once it is put there', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Office')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await _moveTo(tester, pointer, tester.getCenter(find.text('Paper')));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.paper.tasks, ['Task 1']);
    expect(find.text('Paper'), findsOneWidget);
  });

  testWidgets('a folder that opened closes when it is put back', (
    tester,
  ) async {
    await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Office')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Paper'), findsOneWidget);
    await _key(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Paper'), findsNothing);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the selected ones go along, and a target hears of them once', (
    tester,
  ) async {
    const chosen = {'Task 1', 'Task 3', 'Task 4'};
    final page = await _open(tester, const _Page(chosen: chosen));
    final pointer = await _take(tester, 'Task 3');
    expect(find.text('carries 3'), findsOneWidget);
    expect(find.textContaining('away'), findsNWidgets(3));
    await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
    expect(find.text('Invoices <3'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.drops, 1);
    expect(page.invoices.tasks, ['Task 1', 'Task 3', 'Task 4']);
  });

  testWidgets('one that is not selected goes alone', (tester) async {
    const chosen = {'Task 1', 'Task 3'};
    final page = await _open(tester, const _Page(chosen: chosen));
    final pointer = await _take(tester, 'Task 2');
    expect(find.text('carries 1'), findsOneWidget);
    await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.invoices.tasks, ['Task 2']);
  });

  testWidgets('the list scrolls while it is held near the end', (tester) async {
    final page = await _open(tester, const _Page(tasks: 40));
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, const Offset(500, 590));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(page.list.offset, greaterThan(100));
    // Past the end of the window too.
    final before = page.list.offset;
    await _moveTo(tester, pointer, const Offset(500, 640));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(page.list.offset, greaterThan(before + 50));
    await _moveTo(tester, pointer, const Offset(500, 300));
    await tester.pump(const Duration(milliseconds: 32));
    final rests = page.list.offset;
    await tester.pump(const Duration(milliseconds: 200));
    expect(page.list.offset, rests);
    // The card is far up by now, and is still there to go back to.
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.drops, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the page is not built again while something moves', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    final before = page.builds;
    for (final name in ['Office', 'Invoices', 'Locked']) {
      await _moveTo(tester, pointer, tester.getCenter(find.text(name)));
    }
    expect(page.builds, before);
    await pointer.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('a target that goes away ends nothing and throws nothing', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
    page.folders.roots = [page.office, page.locked];
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(find.text('Invoices'), findsNothing);
    await _moveTo(tester, pointer, tester.getCenter(find.text('Office')));
    expect(find.text('Office <1'), findsOneWidget);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.office.tasks, ['Task 1']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a task that the app takes away while it is held', (
    tester,
  ) async {
    final page = await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    page.drop('Task 1');
    await tester.pump();
    await pointer.moveBy(const Offset(0, 40));
    await tester.pump();
    await pointer.up();
    await tester.pumpAndSettle();
    expect(find.textContaining('carries'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the area goes away with something held', (tester) async {
    await _open(tester, const _Page());
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Office')));
    await tester.pumpWidget(const SizedBox());
    await pointer.moveBy(const Offset(0, 40));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await pointer.up();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  group('the keyboard', () {
    testWidgets('takes it, goes to a folder and puts it there', (tester) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Task 1');
      await _key(tester, LogicalKeyboardKey.space);
      expect(find.text('Task 1 away'), findsOneWidget);
      // No copy of it: it stays where it is.
      expect(find.text('carries 1'), findsNothing);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      // Task 1 is beside Invoices.
      expect(find.text('Invoices <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(find.text('Office <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('Invoices <1'), findsOneWidget);
      // Locked refuses it: there is no other one below.
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('Invoices <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(page.invoices.tasks, ['Task 1']);
      expect(page.pressed, isEmpty);
      // The focus is on the one that stands there now.
      expect(
        Focus.of(tester.element(find.text('Task 2'))).hasPrimaryFocus,
        isTrue,
      );
    });

    testWidgets('opens a closed folder with the arrow into it', (tester) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Task 0');
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Office <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Paper'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('Paper <1'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.paper.tasks, ['Task 0']);
      expect(page.pressed, isEmpty);
    });

    testWidgets('Escape puts it back and the focus stays', (tester) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Task 1');
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(page.drops, 0);
      expect(find.text('Invoices'), findsOneWidget);
      expect(
        Focus.of(tester.element(find.text('Task 1'))).hasPrimaryFocus,
        isTrue,
      );
    });

    testWidgets('Enter presses it while it is not held', (tester) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Task 1');
      await _key(tester, LogicalKeyboardKey.enter);
      expect(page.pressed, ['Task 1']);
    });

    testWidgets('puts it down when the focus leaves', (tester) async {
      final page = await _open(tester, const _Page());
      await _focus(tester, 'Task 1');
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _focus(tester, 'Task 4');
      await tester.pumpAndSettle();
      expect(page.invoices.tasks, ['Task 1']);
    });

    testWidgets('right to left the folders are on the other side', (
      tester,
    ) async {
      final page = await _open(
        tester,
        const _Page(direction: TextDirection.rtl),
      );
      await _focus(tester, 'Task 0');
      await _key(tester, LogicalKeyboardKey.space);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Office <1'), findsNothing);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(find.text('Office <1'), findsOneWidget);
      // Into the folder is to the left there.
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Paper'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(page.office.tasks, ['Task 0']);
    });
  });

  testWidgets('a screen reader takes it, goes on and puts it', (tester) async {
    final handle = tester.ensureSemantics();
    final page = await _open(tester, const _Page());
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        if (message case {
          'type': 'announce',
          'data': {'message': final String text},
        }) {
          said.add(text);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    SemanticsNode node() => tester.getSemantics(find.textContaining('Task 1'));
    final data = node().getSemanticsData();
    expect(data.hint, contains('Space picks it up'));
    final action = data.customSemanticsActionIds!
        .map(CustomSemanticsAction.getAction)
        .firstWhere((action) => action!.label == 'Pick up')!;
    void perform(SemanticsAction what, [Object? arguments]) =>
        semanticsOwner().performAction(node().id, what, arguments);
    perform(
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(action),
    );
    await tester.pump();
    await tester.pump();
    perform(SemanticsAction.increase);
    await tester.pump();
    await tester.pump();
    expect(node().getSemanticsData().value, 'Office');
    expect(node().getSemanticsData().increasedValue, 'Invoices');
    // There is none before it.
    expect(node().getSemanticsData().decreasedValue, 'Office');
    perform(SemanticsAction.increase);
    await tester.pump();
    await tester.pump();
    expect(node().getSemanticsData().value, 'Invoices');
    perform(SemanticsAction.decrease);
    await tester.pump();
    await tester.pump();
    expect(node().getSemanticsData().value, 'Office');
    perform(SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(page.office.tasks, ['Task 1']);
    expect(page.pressed, isEmpty);
    handle.dispose();
  });

  testWidgets('a button under what is carried does not light up', (
    tester,
  ) async {
    Widget button(String label) => RawButton(
      onPressed: () {},
      builder: (context, states, _) => SizedBox(
        height: 50,
        child: Text(
          '$label${states.contains(WidgetState.hovered) ? ' lit' : ''}',
        ),
      ),
    );
    Widget page({required bool isThere}) => Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: Overlay.wrap(
          child: Column(
            children: [
              button('Save'),
              if (isThere)
                RawDragArea(
                  child: RawDraggable<String>(
                    data: 'Plan',
                    label: 'Plan',
                    builder: (context, states) => SizedBox(
                      height: 50,
                      child: Text(
                        'Plan${states.contains(WidgetState.hovered) ? ' lit' : ''}',
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(page(isThere: true));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(400, 75));
    await tester.pump();
    expect(find.text('Plan lit'), findsOne);

    await mouse.down(const Offset(400, 75));
    await mouse.moveTo(const Offset(400, 60));
    await tester.pump();
    await tester.pump();
    expect(find.text('Plan lit'), findsNothing);
    await mouse.moveTo(const Offset(400, 25));
    await tester.pump();
    expect(find.text('Save lit'), findsNothing);

    // It is let go of there: now the button under the mouse answers.
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('Save lit'), findsOne);

    // What is dragged goes away with its page.
    await mouse.moveTo(const Offset(400, 75));
    await mouse.down(const Offset(400, 75));
    await mouse.moveTo(const Offset(400, 60));
    await tester.pump();
    await mouse.moveTo(const Offset(400, 25));
    await tester.pump();
    expect(find.text('Save lit'), findsNothing);
    await tester.pumpWidget(page(isThere: false));
    await tester.pump();
    expect(find.text('Save lit'), findsOne);
    await mouse.up();
  });

  testWidgets('a wheel and a trackpad scroll the page under what is carried', (
    tester,
  ) async {
    var heard = 0;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: Listener(
            onPointerSignal: (_) => heard++,
            child: Overlay.wrap(
              child: RawDragArea(
                child: SingleChildScrollView(
                  controller: scroll,
                  child: Column(
                    children: [
                      RawDraggable<String>(
                        data: 'Plan',
                        label: 'Plan',
                        builder: (context, states) =>
                            const SizedBox(height: 50, child: Text('Plan')),
                      ),
                      const SizedBox(height: 3000),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.down(const Offset(400, 25)));
    await tester.sendEventToBinding(mouse.move(const Offset(400, 60)));
    await tester.sendEventToBinding(mouse.move(const Offset(400, 300)));
    await tester.pump();
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(400, 300),
        scrollDelta: Offset(0, 120),
      ),
    );
    await tester.pump();
    expect(scroll.offset, 120);
    expect(heard, 1);

    final trackpad = await tester.createGesture(
      pointer: 2,
      kind: PointerDeviceKind.trackpad,
    );
    await trackpad.panZoomStart(const Offset(400, 300));
    await trackpad.panZoomUpdate(
      const Offset(400, 300),
      pan: const Offset(0, -40),
    );
    await trackpad.panZoomUpdate(
      const Offset(400, 300),
      pan: const Offset(0, -100),
    );
    await tester.pump();
    expect(scroll.offset, greaterThan(180));
    await trackpad.panZoomEnd();
    await tester.sendEventToBinding(mouse.up());
    await tester.pumpAndSettle();
  });

  testWidgets('a screen reader reaches a button in a thing as well', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var opened = 0;
    Widget page({required bool hasButton}) => Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: RawDragArea(
          child: RawDraggable<String>(
            data: 'Plan',
            label: 'Plan',
            onPressed: () {},
            builder: (context, states) => Row(
              children: [
                const Expanded(child: _Counted('Plan')),
                if (hasButton)
                  RawButton(
                    onPressed: () => opened++,
                    semanticLabel: 'Move to',
                    builder: (context, states, _) =>
                        const SizedBox.square(dimension: 48),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(page(hasButton: false));
    await tester.pump();
    final state = tester.state(find.byType(_Counted));
    expect(
      tester.getSemantics(find.text('Plan')),
      isSemantics(label: 'Plan', isButton: true),
    );

    await tester.pumpWidget(page(hasButton: true));
    await tester.pump();
    final plan = find.semantics.byLabel('Plan');
    expect(plan, findsOne);
    expect(
      plan.evaluate().single,
      isSemantics(
        label: 'Plan',
        isButton: true,
        hasTapAction: true,
        customActions: const [CustomSemanticsAction(label: 'Pick up')],
      ),
    );
    final button = find.semantics.byLabel('Move to');
    expect(
      button.evaluate().single,
      isSemantics(label: 'Move to', isButton: true, hasTapAction: true),
    );
    tester.semantics.tap(button);
    expect(opened, 1);
    // What it looks like is the same as before.
    expect(tester.state(find.byType(_Counted)), same(state));
    semantics.dispose();
  });

  testWidgets('a screen reader comes from the last place of a list to what is '
      'beside it, and back', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        RawDragArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 200,
                child: RawDragPlaces<String, int>(
                  label: 'Steps',
                  placeAt: (drag, at) => (at.dy ~/ 100).clamp(0, 3),
                  nextPlace: (drag, from, way) {
                    final to = switch (way) {
                      AxisDirection.up => (from ?? 4) - 1,
                      AxisDirection.down => (from ?? -1) + 1,
                      _ => -1,
                    };
                    return to < 0 || to > 3 ? null : to;
                  },
                  rectOf: (place) => Rect.fromLTWH(0, place * 100, 200, 100),
                  placeLabel: (place) => 'Step $place',
                  onAccept: (drag, place) {},
                  builder: (context, drag, place) => SizedBox(
                    height: 400,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: RawDraggable<String>(
                        data: 'a',
                        label: 'a',
                        builder: (context, states) => const SizedBox(
                          width: 200,
                          height: 100,
                          child: Text('a'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              for (final name in ['Bin', 'Shelf'])
                RawDragTarget<String>(
                  label: name,
                  onAccept: (drag) {},
                  builder: (context, drag) =>
                      const SizedBox(width: 200, height: 400),
                ),
            ],
          ),
        ),
      ),
    );
    SemanticsNode node() => tester.getSemantics(find.bySemanticsLabel('a'));
    String value() => node().getSemanticsData().value;
    Future<void> act(SemanticsAction action, [Object? args]) async {
      node().owner!.performAction(node().id, action, args);
      await tester.pump();
      await tester.pump();
    }

    await act(
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Pick up'),
      ),
    );
    final heard = [value()];
    for (var i = 0; i < 7; i++) {
      await act(SemanticsAction.increase);
      heard.add(value());
    }
    expect(heard, containsAllInOrder(['Step 3', 'Bin', 'Shelf', 'Shelf']));
    for (var i = 0; i < 6; i++) {
      await act(SemanticsAction.decrease);
      heard.add(value());
    }
    expect(
      heard,
      containsAllInOrder(['Shelf', 'Bin', 'Steps, Step 3', 'Step 0']),
    );
    semantics.dispose();
  });

  testWidgets('in large text everything still works', (tester) async {
    final page = await _open(tester, const _Page(textScale: 2));
    final pointer = await _take(tester, 'Task 1');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Invoices')));
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.invoices.tasks, ['Task 1']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an app starts a drag of its own', (tester) async {
    final page = await _open(tester, const _Page());
    final area = RawDragArea.of(tester.element(find.text('Office')));
    final drag = area.startDrag(['A file'], const Offset(500, 500));
    await tester.pump();
    drag.update(
      DragUpdateDetails(
        globalPosition: tester.getCenter(find.text('Invoices')),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text('Invoices <1'), findsOneWidget);
    drag.end(DragEndDetails());
    await tester.pumpAndSettle();
    expect(page.invoices.tasks, ['A file']);
  });

  testWidgets(
    'the card itself goes along, and its place shows that it is away',
    (tester) async {
      await tester.pumpWidget(
        harness(
          RawDragArea(
            child: RawDraggable<String>(
              data: 'a',
              label: 'A',
              builder: (context, states) => SizedBox(
                height: 100,
                child: Text(
                  states.contains(WidgetState.dragged) ? 'Away' : 'A',
                ),
              ),
            ),
          ),
        ),
      );
      final pointer = await _take(tester, 'A');
      expect(find.text('Away'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      await pointer.up();
      await tester.pumpAndSettle();
      expect(find.text('Away'), findsNothing);
    },
  );

  testWidgets('a target of another type does not hear of it', (tester) async {
    var numbers = 0;
    final page = Builder(
      builder: (context) => RawDragArea(
        child: Column(
          children: [
            RawDragTarget<int>(
              label: 'Numbers',
              onAccept: (drag) => numbers++,
              builder: (context, drag) => SizedBox(
                height: 100,
                child: Text(drag == null ? 'Numbers' : 'Here'),
              ),
            ),
            RawDraggable<String>(
              data: 'a',
              label: 'A',
              builder: (context, states) =>
                  const SizedBox(height: 100, child: Text('A')),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(harness(page));
    final pointer = await _take(tester, 'A');
    await _moveTo(tester, pointer, tester.getCenter(find.text('Numbers')));
    expect(find.text('Here'), findsNothing);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(numbers, 0);
  });

  testWidgets(
    'in a list whose rows Space selects, Alt+Enter takes it',
    (tester) async {
      final handle = tester.ensureSemantics();
      final selected = ValueNotifier(<String>{'Oslo'});
      addTearDown(selected.dispose);
      final put = <String>[];
      final page = Builder(
        builder: (context) => ValueListenableBuilder(
          valueListenable: selected,
          builder: (context, now, _) => RawDragArea(
            selected: now,
            child: Row(
              children: [
                RawDragTarget<String>(
                  label: 'Trips',
                  onAccept: (drag) => put.addAll(drag.items),
                  builder: (context, drag) => SizedBox(
                    width: 200,
                    child: Text(drag == null ? 'Trips' : 'Here'),
                  ),
                ),
                Expanded(
                  child: RawListSelection<String>(
                    values: const ['Lima', 'Oslo'],
                    selected: now,
                    multiple: true,
                    arrowsSelect: false,
                    onChanged: (next) => selected.value = next,
                    labelOf: (city) => city,
                    child: Column(
                      children: [
                        for (final city in const ['Lima', 'Oslo'])
                          RawListSelectionItem<String>(
                            value: city,
                            builder: (context, row) => RawDraggable<String>(
                              data: city,
                              label: city,
                              focusNode: row.focusNode,
                              onPressed: row.press,
                              builder: (context, states) => SizedBox(
                                height: 60,
                                width: 300,
                                child: Text(city),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(harness(page));
      await _focus(tester, 'Lima');
      await _key(tester, LogicalKeyboardKey.space);
      expect(selected.value, {'Oslo', 'Lima'});
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(find.text('Here'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(put, ['Oslo', 'Lima']);
      expect(
        tester.getSemantics(find.text('Lima')).getSemanticsData().hint,
        contains(
          defaultTargetPlatform == TargetPlatform.macOS
              ? 'Option+Enter picks it up'
              : 'Alt+Enter picks it up',
        ),
      );
      handle.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  group('photographs that are chosen and go into an album', () {
    late List<int> photos, put;
    late Set<int> chosen;
    late bool editing;
    late ScrollController scroll;

    setUp(() {
      photos = List.generate(40, (i) => i);
      put = [];
      chosen = {};
      editing = false;
      scroll = ScrollController();
    });
    tearDown(() => scroll.dispose());

    // Four cards of 130 in a row, 20 apart, and the album at the right.
    Future<void> open(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(800, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        harness(
          StatefulBuilder(
            builder: (context, set) => RawDragArea(
              selected: chosen,
              child: Row(
                children: [
                  SizedBox(
                    width: 620,
                    child: RawListSelection<int>(
                      values: photos,
                      selected: chosen,
                      multiple: true,
                      editing: editing,
                      grid: true,
                      frameBuilder: (context) => const ColoredBox(
                        key: ValueKey('frame'),
                        color: Color(0x1A000000),
                      ),
                      onChanged: (now) => set(() => chosen = now),
                      child: GridView.count(
                        controller: scroll,
                        crossAxisCount: 4,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        padding: const EdgeInsets.all(20),
                        children: [
                          for (final photo in photos)
                            RawListSelectionItem<int>(
                              key: ValueKey(photo),
                              value: photo,
                              builder: (context, card) => RawDraggable<int>(
                                data: photo,
                                label: 'Photo $photo',
                                focusNode: card.focusNode,
                                onPressed: card.press,
                                builder: (context, states) => ColoredBox(
                                  color: const Color(0xFF808080),
                                  child: SizedBox.expand(child: Text('$photo')),
                                ),
                                feedbackBuilder: (context, drag) =>
                                    Text('carries ${drag.items.length}'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: RawDragTarget<int>(
                      label: 'Album',
                      onAccept: (drag) => put.addAll(drag.items),
                      builder: (context, drag) => SizedBox.expand(
                        child: Text(drag == null ? 'Album' : 'Album here'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Offset middle(WidgetTester tester, int photo) =>
        tester.getCenter(find.byKey(ValueKey(photo)));

    testWidgets('a mouse draws a frame from the ground and takes a card', (
      tester,
    ) async {
      await open(tester);
      // From the gap at the left, over the first two cards.
      final frame = await tester.startGesture(
        const Offset(10, 60),
        kind: PointerDeviceKind.mouse,
      );
      await _moveTo(tester, frame, const Offset(100, 100));
      await _moveTo(tester, frame, middle(tester, 1));
      expect(find.byKey(const ValueKey('frame')), findsOneWidget);
      expect(find.textContaining('carries'), findsNothing);
      await frame.up();
      await tester.pumpAndSettle();
      expect(chosen, {0, 1});
      // From a card, it goes, and the other chosen one with it.
      final card = await tester.startGesture(
        middle(tester, 1),
        kind: PointerDeviceKind.mouse,
      );
      await _moveTo(tester, card, middle(tester, 2));
      expect(find.byKey(const ValueKey('frame')), findsNothing);
      expect(find.text('carries 2'), findsOneWidget);
      await _moveTo(tester, card, const Offset(700, 300));
      expect(find.text('Album here'), findsOneWidget);
      await card.up();
      await tester.pumpAndSettle();
      expect(put, [0, 1]);
      expect(chosen, {0, 1});
    });

    testWidgets(
      'one that is not chosen goes alone and the others stay chosen',
      (tester) async {
        chosen = {0, 1};
        await open(tester);
        final card = await tester.startGesture(
          middle(tester, 5),
          kind: PointerDeviceKind.mouse,
        );
        await _moveTo(tester, card, middle(tester, 6));
        expect(find.text('carries 1'), findsOneWidget);
        await _moveTo(tester, card, const Offset(700, 300));
        await card.up();
        await tester.pumpAndSettle();
        expect(put, [5]);
        expect(chosen, {0, 1});
      },
    );

    testWidgets('while they are edited a finger chooses sideways, and one that '
        'holds takes them', (tester) async {
      editing = true;
      await open(tester);
      final finger = await tester.startGesture(middle(tester, 0));
      await _moveTo(tester, finger, middle(tester, 0) + const Offset(40, 0));
      await _moveTo(tester, finger, middle(tester, 2));
      expect(chosen, {0, 1, 2});
      expect(find.textContaining('carries'), findsNothing);
      await finger.up();
      await tester.pumpAndSettle();
      expect(chosen, {0, 1, 2});
      final holds = await tester.startGesture(middle(tester, 1));
      await tester.pump(const Duration(milliseconds: 600));
      await _moveTo(tester, holds, middle(tester, 3));
      expect(find.text('carries 3'), findsOneWidget);
      // Nothing is chosen on the way.
      expect(chosen, {0, 1, 2});
      await _moveTo(tester, holds, const Offset(700, 300));
      await holds.up();
      await tester.pumpAndSettle();
      expect(put, [0, 1, 2]);
      expect(chosen, {0, 1, 2});
    });

    testWidgets('and up and down it scrolls', (tester) async {
      editing = true;
      await open(tester);
      final finger = await tester.startGesture(middle(tester, 5));
      await finger.moveBy(const Offset(0, -40));
      await finger.moveBy(const Offset(0, -60));
      await tester.pump();
      expect(scroll.offset, greaterThan(40));
      await finger.up();
      await tester.pumpAndSettle();
      expect(chosen, isEmpty);
      expect(put, isEmpty);
    });

    testWidgets('a tap still chooses one', (tester) async {
      editing = true;
      await open(tester);
      await tester.tapAt(middle(tester, 3));
      await tester.pumpAndSettle();
      expect(chosen, {3});
    });
  });
}
