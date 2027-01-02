import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  late RawDataGridController<int> controller;
  late RawTableLayout layout;
  late List<List<RawMenuEntry>> drawn;

  setUp(() {
    layout = const RawTableLayout();
    drawn = [];
    controller = RawDataGridController(
      rows: [for (var i = 0; i < 5; i++) i],
      rowKey: (row) => row,
      filter: (row, query) => '$row' == query,
      columns: [
        RawDataGridColumn.text(
          id: 'name',
          label: 'Name',
          width: 100,
          hideable: false,
          valueOf: (row) => 'name $row',
          withValue: (row, _) => row,
        ),
        RawDataGridColumn.text(
          id: 'city',
          label: 'City',
          width: 100,
          valueOf: (row) => 'city $row',
        ),
      ],
    );
  });
  tearDown(() => controller.dispose());

  Future<void> pump(
    WidgetTester tester, {
    bool isEditable = true,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      onGenerateRoute: (settings) => PageRouteBuilder(
        pageBuilder: (context, _, _) => Directionality(
          textDirection: direction,
          child: StatefulBuilder(
            builder: (context, setState) => Center(
              child: SizedBox(
                width: 400,
                height: 300,
                child: RawDataGridMenu<int>(
                  controller: controller,
                  isEditable: isEditable,
                  semanticLabel: 'Places',
                  itemBuilder: (context, item, items, states) {
                    drawn.add(items);
                    return SizedBox(
                      height: 20,
                      child: Text('> ${item.label} ${item.shortcut ?? ''}'),
                    );
                  },
                  dividerBuilder: (context) => const Text('> line'),
                  surfaceBuilder: (context, info, items) => SizedBox(
                    key: const Key('menu'),
                    width: 150,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: items,
                    ),
                  ),
                  motion: const RawMotion.timed(
                    duration: Duration.zero,
                    curve: Curves.linear,
                  ),
                  builder: (context, chooseColumns) => RawDataGrid<int>(
                    controller: controller,
                    rowExtent: 20,
                    headingExtent: 30,
                    layout: layout,
                    onLayoutChanged: (now) => setState(() => layout = now),
                    onChooseColumns: chooseColumns,
                    onRowsChanged: isEditable ? (_) {} : null,
                    headingBuilder: (context, heading) =>
                        Text(heading.column.label),
                    cellBuilder: (context, cell) => Text(cell.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  List<String> shown() => [
    for (final text in find.textContaining('> ').evaluate())
      (text.widget as Text).data!.substring(2).trim(),
  ];

  Future<void> rightClick(WidgetTester tester, Finder at) async {
    await tester.tap(
      at,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('cuts, copies, pastes and clears over a cell', (tester) async {
    await pump(tester);
    await rightClick(tester, find.text('city 2'));
    expect(shown(), [
      'Cut ⌘ X',
      'Copy ⌘ C',
      'Paste ⌘ V',
      'line',
      startsWith('Clear'),
    ]);
    expect(
      [for (final item in drawn.last) item.data],
      [
        RawDataGridCommand.cut,
        RawDataGridCommand.copy,
        RawDataGridCommand.paste,
        null,
        RawDataGridCommand.clear,
      ],
    );
    expect(controller.range.value?.row, 2);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('only copies where people cannot change cells', (tester) async {
    await pump(tester, isEditable: false);
    await rightClick(tester, find.text('city 2'));
    expect(shown(), ['Copy Ctrl+C']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('shows no keys to a finger', (tester) async {
    await pump(tester, isEditable: false);
    await tester.longPress(find.text('city 2'));
    await tester.pumpAndSettle();
    expect(shown(), ['Copy']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('hides and shows columns under their heading', (tester) async {
    await pump(tester);
    await rightClick(tester, find.text('City'));
    expect(shown(), [
      'Hide “City”',
      'line',
      'Name',
      'City',
      'line',
      'Show all',
    ]);
    expect(
      [for (final item in drawn.last) item.checked],
      [null, null, true, true, null, null],
    );
    // It begins where the column does.
    expect(
      tester.getTopLeft(find.byKey(const Key('menu'))).dx,
      moreOrLessEquals(300, epsilon: 9),
    );
    await tester.tap(find.text('> Hide “City” '));
    await tester.pumpAndSettle();
    expect(find.text('City'), findsNothing);
    expect(shown(), isEmpty);

    await rightClick(tester, find.text('Name'));
    expect(shown(), ['Name', 'City', 'line', 'Show all']);
  });

  testWidgets('goes from a heading right to a cell', (tester) async {
    await pump(tester, isEditable: false);
    await rightClick(tester, find.text('City'));
    expect(shown(), contains('Hide “City”'));
    await rightClick(tester, find.text('name 4'));
    expect(shown(), [startsWith('Copy')]);
  });

  testWidgets('ends at its heading from right to left', (tester) async {
    await pump(tester, direction: TextDirection.rtl);
    await rightClick(tester, find.text('City'));
    expect(
      tester.getTopRight(find.byKey(const Key('menu'))).dx,
      moreOrLessEquals(500, epsilon: 9),
    );
  });

  testWidgets('has nothing to copy without rows', (tester) async {
    await pump(tester);
    controller.query = 'nowhere';
    await tester.pumpAndSettle();
    await tester.tapAt(
      const Offset(400, 350),
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(shown(), isEmpty);
    await rightClick(tester, find.text('City'));
    expect(shown(), contains('Show all'), reason: 'the columns can be chosen');
  });

  test('has the keys of the platform', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(RawDataGridCommand.copy.shortcut.meta, isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(RawDataGridCommand.copy.shortcut.control, isTrue);
    expect(
      RawDataGridCommand.clear.shortcut.trigger,
      LogicalKeyboardKey.delete,
    );
    debugDefaultTargetPlatformOverride = null;
  });
}
