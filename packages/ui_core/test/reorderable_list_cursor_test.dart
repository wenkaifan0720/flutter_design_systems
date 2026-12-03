// A reorderable list's handles and lifted item, under a mouse: a grab cursor
// over a handle, grabbing over the lifted item for the whole drag (read at
// every move and every frame), whatever cursors the item's own parts set, as
// a range slider's thumbs; a given cursor resolves WidgetState.dragged over
// the lifted item; and a drag throws nothing.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

typedef _Handle = Widget Function(RawReorderItemDetails reorder, String item);

class _Host extends StatefulWidget {
  const _Host({required this.handle, this.cursor});

  final _Handle handle;
  final MouseCursor? cursor;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final items = ['one', 'two', 'three'];

  @override
  Widget build(BuildContext context) => RawReorderableList<String>(
    items: items,
    labelOf: (item) => item,
    mouseCursor: widget.cursor,
    onReorder: (from, to) => setState(() {
      final item = items.removeAt(from);
      items.insert(to, item);
    }),
    itemBuilder: (context, item, reorder) => SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(child: Text(item)),
          widget.handle(reorder, item),
        ],
      ),
    ),
  );
}

Widget _grip(String item) =>
    SizedBox(width: 40, height: 40, child: Text('drag $item'));

// The three ways a look places a handle: its own face, its own face with a
// cursor of its own, and a face built from the handle's states.
final _handles = <String, _Handle>{
  'reorder.handle': (reorder, item) => reorder.handle(_grip(item)),
  'reorder.handle with its own cursor': (reorder, item) => reorder.handle(
    MouseRegion(cursor: SystemMouseCursors.grab, child: _grip(item)),
  ),
  'reorder.buildHandle': (reorder, item) =>
      reorder.buildHandle((context, states, _) => _grip(item)),
};

Future<TestGesture> _show(
  WidgetTester tester,
  _Handle handle, {
  MouseCursor? cursor,
}) async {
  await tester.pumpWidget(harness(_Host(handle: handle, cursor: cursor)));
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

MouseCursor? _cursor() =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

// The cursors read while the handle of 'one' is dragged down past 'two':
// after each move and after each frame, from the frame that lifts the item.
Future<List<MouseCursor?>> _drag(WidgetTester tester, TestGesture mouse) async {
  final at = tester.getCenter(find.text('drag one'));
  await mouse.moveTo(at);
  await tester.pump();
  await mouse.down(at);
  await tester.pump();
  await mouse.moveBy(const Offset(0, 8));
  await tester.pump();
  final read = <MouseCursor?>[];
  for (var i = 0; i < 10; i++) {
    await mouse.moveBy(const Offset(0, 6));
    read.add(_cursor());
    await tester.pump(const Duration(milliseconds: 16));
    read.add(_cursor());
  }
  await mouse.up();
  await tester.pumpAndSettle();
  return read;
}

void main() {
  for (final MapEntry(key: name, value: handle) in _handles.entries) {
    testWidgets('$name: a grab cursor over the handle, none beside it', (
      tester,
    ) async {
      final mouse = await _show(tester, handle);
      await mouse.moveTo(tester.getCenter(find.text('drag two')));
      await tester.pump();
      expect(_cursor(), SystemMouseCursors.grab);
      await mouse.moveTo(tester.getCenter(find.text('two')));
      await tester.pump();
      expect(_cursor(), SystemMouseCursors.basic);
    });

    testWidgets('$name: grabbing over the lifted item for the whole drag', (
      tester,
    ) async {
      final mouse = await _show(tester, handle);
      final read = await _drag(tester, mouse);
      expect(read, everyElement(SystemMouseCursors.grabbing));
      // The item moved: the drag was real.
      expect(
        tester.getTopLeft(find.text('one')).dy,
        greaterThan(tester.getTopLeft(find.text('two')).dy),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a quick drag holds grabbing over the rows the pointer crosses '
      'before the lifted item follows it', (tester) async {
    final mouse = await _show(tester, _handles['reorder.handle']!);
    final handle = tester.getCenter(find.text('drag one'));
    final words = tester.getCenter(find.text('one'));
    await mouse.moveTo(handle);
    await tester.pump();
    await mouse.down(handle);
    await tester.pump();
    await mouse.moveBy(const Offset(0, 8));
    await tester.pump();
    // Off the lifted handle, over the first row's words, then down the list
    // a row and a half a move (a quick hand: the pointer is past the lifted
    // item until the frame brings it), a read before each frame and after.
    final row = tester.getCenter(find.text('two')).dy - words.dy;
    await mouse.moveTo(Offset(words.dx, words.dy + 4));
    final read = <MouseCursor?>[_cursor()];
    for (var i = 0; i < 2; i++) {
      await mouse.moveBy(Offset(0, row * 1.5));
      read.add(_cursor());
      await tester.pump(const Duration(milliseconds: 16));
      read.add(_cursor());
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(read, everyElement(SystemMouseCursors.grabbing));
    await mouse.moveTo(tester.getCenter(find.text('two')));
    await tester.pump();
    expect(_cursor(), SystemMouseCursors.basic, reason: 'the rows, at rest');
  });

  testWidgets(
    'a given cursor resolves the dragged state over the lifted item',
    (tester) async {
      final byState = WidgetStateMouseCursor.resolveWith(
        (states) => states.contains(WidgetState.dragged)
            ? SystemMouseCursors.move
            : SystemMouseCursors.help,
      );
      final mouse = await _show(
        tester,
        _handles['reorder.handle']!,
        cursor: byState,
      );
      await mouse.moveTo(tester.getCenter(find.text('drag two')));
      await tester.pump();
      expect(_cursor(), SystemMouseCursors.help);
      expect(await _drag(tester, mouse), everyElement(SystemMouseCursors.move));
    },
  );

  testWidgets('a mouse drag on a handle leaves no recognizer undisposed', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(_Host(handle: _handles['reorder.handle']!)),
    );
    final at = tester.getCenter(find.text('drag one'));
    // Sent as a platform sends them: no test helper makes what they start.
    const kind = PointerDeviceKind.mouse;
    await tester.sendEventToBinding(
      PointerAddedEvent(kind: kind, position: at),
    );
    await tester.sendEventToBinding(
      PointerDownEvent(pointer: 7, kind: kind, position: at),
    );
    await tester.pump();
    var to = at;
    for (var i = 0; i < 6; i++) {
      to += const Offset(0, 10);
      await tester.sendEventToBinding(
        PointerMoveEvent(
          pointer: 7,
          kind: kind,
          position: to,
          delta: const Offset(0, 10),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.sendEventToBinding(
      PointerUpEvent(pointer: 7, kind: kind, position: to),
    );
    await tester.pumpAndSettle();
    await tester.sendEventToBinding(
      PointerRemovedEvent(kind: kind, position: to),
    );
    expect(
      tester.getTopLeft(find.text('one')).dy,
      greaterThan(tester.getTopLeft(find.text('two')).dy),
    );
  });

  testWidgets('a built handle throws nothing through a drag and a drop', (
    tester,
  ) async {
    final mouse = await _show(tester, _handles['reorder.buildHandle']!);
    await _drag(tester, mouse);
    expect(tester.takeException(), isNull);
    expect(find.text('one'), findsOneWidget);
  });
}
