// MinimalDraggable and MinimalDragTarget: a file put into a folder by mouse, finger,
// keys and screen reader, and what shows while it goes.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import 'support/page_host.dart';

final _look = MinimalThemeData.standard(Brightness.light);

class _Files extends StatefulWidget {
  const _Files({
    this.chosen = const {},
    this.shape,
    this.height,
    this.hasMenus = false,
  });

  final Set<String> chosen;
  final OutlinedBorder? shape;
  final double? height;
  final bool hasMenus;

  @override
  State<_Files> createState() => _FilesState();
}

class _FilesState extends State<_Files> {
  final files = ['Plan', 'Tickets', 'Invoice'];
  final put = <String, List<String>>{};
  final pressed = <String>[];
  int opened = 0;

  @override
  Widget build(BuildContext context) {
    final rows = Column(
      children: [
        for (final folder in ['Travel', 'Bills', 'Full'])
          MinimalDragTarget<String>(
            label: folder,
            shape: widget.shape,
            onWillAccept: (drag) => folder != 'Full',
            onAccept: (drag) => setState(() {
              put[folder] = drag.items;
              files.removeWhere(drag.items.contains);
            }),
            onOpen: folder == 'Bills' ? () => opened++ : null,
            child: MinimalListTile(
              title: Text(folder),
              // The folder that is open.
              selected: folder == 'Travel',
            ),
          ),
        for (final file in files)
          MinimalDraggable<String>(
            data: file,
            label: '$file.pdf',
            shape: widget.shape,
            onPressed: () => pressed.add(file),
            child: widget.hasMenus
                ? MinimalListTile(
                    title: Text(file),
                    selected: widget.chosen.contains(file),
                    trailing: const MinimalMenu.button(
                      Icon(LucideIcons.ellipsis),
                      semanticLabel: 'Move to',
                      items: [MinimalMenuItem('Travel')],
                    ),
                  )
                : MinimalListTile(title: Text(file)),
          ),
      ],
    );
    return RawDragArea(
      selected: widget.chosen,
      child: widget.height == null
          ? rows
          : SizedBox(
              height: widget.height,
              child: SingleChildScrollView(child: rows),
            ),
    );
  }
}

Future<_FilesState> _open(
  WidgetTester tester, [
  _Files page = const _Files(),
]) async {
  await tester.pumpWidget(pageApp(page));
  return tester.state(find.byType(_Files));
}

Future<TestGesture> _take(WidgetTester tester, String file) async {
  final pointer = await tester.startGesture(
    tester.getCenter(find.text(file)),
    kind: PointerDeviceKind.mouse,
  );
  await pointer.moveBy(const Offset(10, 0));
  await tester.pump();
  return pointer;
}

Future<void> _over(
  WidgetTester tester,
  TestGesture pointer,
  String folder,
) async {
  await pointer.moveTo(tester.getCenter(find.text(folder)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

// The line that is drawn over the folder or the file with [text].
BorderSide? _line(WidgetTester tester, String text) {
  final boxes = find.ancestor(
    of: find.text(text),
    matching: find.byType(DecoratedBox),
  );
  for (final box in tester.widgetList<DecoratedBox>(boxes)) {
    if (box.position != DecorationPosition.foreground) continue;
    final side = switch (box.decoration) {
      RawBoxDecoration(border: final Border border) => border.top,
      BoxDecoration(border: final Border border) => border.top,
      ShapeDecoration(shape: OutlinedBorder(:final side)) => side,
      _ => null,
    };
    if (side != null && side.style != BorderStyle.none && side.width > 0) {
      return side;
    }
  }
  return null;
}

Future<void> _keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  for (final key in keys) {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  testWidgets('a mouse puts a file into a folder, which is marked', (
    tester,
  ) async {
    final page = await _open(tester);
    final pointer = await _take(tester, 'Plan');
    expect(find.text('Plan.pdf'), findsOneWidget);
    expect(find.byType(MinimalBadge), findsNothing);
    final place = tester.getRect(find.text('Travel'));
    // It is marked though it is selected already, as the open folder is.
    await _over(tester, pointer, 'Travel');
    expect(_line(tester, 'Travel')?.color, _look.primary);
    expect(_line(tester, 'Bills'), isNull);
    expect(tester.getRect(find.text('Travel')), place);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.put, {
      'Travel': ['Plan'],
    });
    expect(_line(tester, 'Travel'), isNull);
    expect(find.text('Plan.pdf'), findsNothing);
    expect(page.pressed, isEmpty);
  });

  testWidgets('the selected files go together, with their number', (
    tester,
  ) async {
    final page = await _open(tester, const _Files(chosen: {'Plan', 'Invoice'}));
    final pointer = await _take(tester, 'Plan');
    expect(
      find.descendant(of: find.byType(MinimalBadge), matching: find.text('2')),
      findsOneWidget,
    );
    double paleness(String file) => tester
        .widget<Opacity>(
          find
              .ancestor(of: find.text(file), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    expect([for (final file in page.files) paleness(file)], [0.4, 1, 0.4]);
    await _over(tester, pointer, 'Bills');
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.put['Bills'], ['Plan', 'Invoice']);
    expect(page.files, ['Tickets']);
  });

  testWidgets('a folder that refuses is not marked, and the file goes back', (
    tester,
  ) async {
    final page = await _open(tester);
    final pointer = await _take(tester, 'Plan');
    await _over(tester, pointer, 'Full');
    expect(_line(tester, 'Full'), isNull);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(page.put, isEmpty);
    expect(page.files, hasLength(3));
  });

  testWidgets('a closed folder opens as a file rests on it', (tester) async {
    final page = await _open(tester);
    final pointer = await _take(tester, 'Plan');
    await _over(tester, pointer, 'Bills');
    expect(page.opened, 0);
    await tester.pump(const Duration(milliseconds: 500));
    expect(page.opened, 1);
    await pointer.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a finger holds a file first, else it scrolls', (tester) async {
    final page = await _open(tester, const _Files(height: 160));
    await tester.drag(find.text('Bills'), const Offset(0, -80));
    await tester.pumpAndSettle();
    final at = tester.getCenter(find.text('Plan'));
    await tester.dragFrom(at, const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.text('Plan.pdf'), findsNothing);
    expect(tester.getCenter(find.text('Plan')).dy, greaterThan(at.dy));
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Plan')),
    );
    await tester.pump(kLongPressTimeout);
    await tester.pump();
    expect(find.text('Plan.pdf'), findsOneWidget);
    // Near the top the list scrolls back under the finger first.
    await _over(tester, finger, 'Bills');
    await tester.pumpAndSettle();
    await _over(tester, finger, 'Bills');
    await finger.up();
    await tester.pumpAndSettle();
    expect(page.put['Bills'], ['Plan']);
  });

  testWidgets('with the keyboard the file has the ring, and goes', (
    tester,
  ) async {
    final page = await _open(tester);
    await _keys(tester, [LogicalKeyboardKey.tab]);
    expect(_line(tester, 'Plan')?.color, _look.ring);
    expect(_line(tester, 'Tickets'), isNull);
    await _keys(tester, [LogicalKeyboardKey.enter]);
    expect(page.pressed, ['Plan']);
    await _keys(tester, [LogicalKeyboardKey.space]);
    // Full, the nearest, refuses.
    await _keys(tester, [LogicalKeyboardKey.arrowUp]);
    expect(_line(tester, 'Bills')?.color, _look.primary);
    // One still sees where it is from.
    expect(_line(tester, 'Plan')?.color, _look.ring);
    await _keys(tester, [LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.enter]);
    await tester.pumpAndSettle();
    expect(page.put, {
      'Travel': ['Plan'],
    });
    expect(_line(tester, 'Tickets')?.color, _look.ring);
  });

  testWidgets('a click presses it and shows no ring', (tester) async {
    final page = await _open(tester);
    await tester.tap(find.text('Tickets'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(page.pressed, ['Tickets']);
    expect(_line(tester, 'Tickets'), isNull);
  });

  testWidgets('a mouse over it lights it', (tester) async {
    await _open(tester);
    final row = find
        .ancestor(
          of: find.text('Plan'),
          matching: find.byType(MinimalDraggable<String>),
        )
        .first;
    Iterable<Color?> fills() => tester
        .widgetList<DecoratedBox>(
          find.descendant(of: row, matching: find.byType(DecoratedBox)),
        )
        .where((box) => box.position == DecorationPosition.foreground)
        .map(
          (box) => switch (box.decoration) {
            RawBoxDecoration(:final color) => color,
            ShapeDecoration(:final color) => color,
            _ => null,
          },
        );
    expect(fills().where((color) => (color?.a ?? 0) > 0), isEmpty);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Plan')));
    await tester.pumpAndSettle();
    expect(fills().where((color) => (color?.a ?? 0) > 0), isNotEmpty);
  });

  testWidgets('a screen reader hears one button, and can pick it up', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final page = await _open(tester);
    final node = tester.getSemantics(find.text('Plan'));
    expect(
      node,
      matchesSemantics(
        label: 'Plan',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
        hint: 'Space picks it up, the arrow keys move it',
        customActions: const [CustomSemanticsAction(label: 'Pick up')],
      ),
    );
    tester.semantics.performAction(
      find.semantics.byLabel('Plan'),
      SemanticsAction.tap,
    );
    expect(page.pressed, ['Plan']);
    semantics.dispose();
  });

  testWidgets('a screen reader reaches the menu in a selected row as well', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, const _Files(chosen: {'Plan'}, hasMenus: true));
    await tester.pump();
    final row = find.semantics.byLabel(RegExp('Plan'));
    expect(row, findsOne);
    expect(
      row.evaluate().single,
      isSemantics(
        label: 'Plan',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
        customActions: const [CustomSemanticsAction(label: 'Pick up')],
      ),
    );
    tester.semantics.tap(find.semantics.byLabel('Move to').first);
    await tester.pumpAndSettle();
    // The menu is open, over the page.
    expect(find.semantics.byLabel('Travel'), findsOne);
    expect(row, findsNothing);
    semantics.dispose();
  });

  testWidgets('the ring and the mark take the shape of a card', (tester) async {
    final shape = _look.shapes.medium;
    await _open(tester, _Files(shape: shape));
    await _keys(tester, [LogicalKeyboardKey.tab]);
    final decorations = tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.text('Plan'),
            matching: find.byType(DecoratedBox),
          ),
        )
        .where((box) => box.position == DecorationPosition.foreground);
    expect(decorations, isNotEmpty);
    // A ring round a rounded shape stands outside it, with a gap.
    expect(_line(tester, 'Plan'), isNull);
    await _keys(tester, [LogicalKeyboardKey.space, LogicalKeyboardKey.arrowUp]);
    expect(_line(tester, 'Bills')?.color, _look.primary);
  });
}
