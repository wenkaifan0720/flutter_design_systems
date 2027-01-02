// Right to left each part is the mirror of itself, also what has no words.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

import 'app.dart';

const _marked = Color(0xFFFF00FF);

final GlobalKey _picture = GlobalKey();

/// The pixels of [part], row by row.
Future<List<List<int>>> _draw(
  WidgetTester tester,
  Widget part,
  Size size,
  TextDirection direction,
) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    app(
      key: ValueKey(direction),
      Directionality(
        textDirection: direction,
        child: RepaintBoundary(
          key: _picture,
          child: SizedBox.fromSize(size: size, child: part),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final boundary =
      _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data;
  }))!;
  final width = size.width.round();
  return [
    for (var y = 0; y < size.height.round(); y++)
      [for (var x = 0; x < width; x++) bytes.getUint32(4 * (y * width + x))],
  ];
}

// Where [_marked] is, as from the start of the line: the box round it.
Rect _marks(List<List<int>> picture, TextDirection direction) => [
  for (final (y, row) in picture.indexed)
    for (final (x, color) in row.indexed)
      if (color == 0xFF00FFFF)
        Rect.fromLTWH(
          (direction == TextDirection.ltr ? x : row.length - 1 - x).toDouble(),
          y.toDouble(),
          1,
          1,
        ),
].reduce((all, pixel) => all.expandToInclude(pixel));

void main() {
  for (final (name, view) in const [
    ('a day', RawScheduleView.day()),
    ('a week', RawScheduleView.week()),
    ('a month', RawScheduleView.month()),
    ('an agenda', RawScheduleView.agenda()),
  ]) {
    testWidgets('the colours of the events in $name', (tester) async {
      final controller = RawScheduleController(date: DateTime(2027, 1, 5));
      addTearDown(controller.dispose);
      final marks = <Rect>[];
      for (final direction in TextDirection.values) {
        final picture = await _draw(
          tester,
          MacOs9Schedule<RawScheduleSlot>(
            key: ValueKey(direction),
            controller: controller,
            view: view,
            events: [
              RawScheduleSlot(
                DateTime(2027, 1, 5, 9),
                DateTime(2027, 1, 5, 11),
              ),
              RawScheduleSlot.allDay(
                DateTime(2027, 1, 5),
                DateTime(2027, 1, 7),
              ),
            ],
            slotOf: (slot) => slot,
            labelOf: (_) => 'Visit',
            eventBuilder: (context, event) =>
                MacOs9ScheduleEvent(event, color: _marked),
          ),
          const Size(800, 480),
          direction,
        );
        marks.add(_marks(picture, direction));
      }
      // A column may be a pixel wider on one side.
      expect(marks.first, rectMoreOrLessEquals(marks.last, epsilon: 1));
    }, variant: both);
  }

  testWidgets('the cross of a tag', (tester) async {
    final marks = <Rect>[];
    for (final direction in TextDirection.values) {
      final picture = await _draw(
        tester,
        MacOs9TagInput<String>(
          values: const [' '],
          onChanged: (_) {},
          tagStyle: MacOs9Style.from(foregroundColor: _marked),
        ),
        const Size(300, 60),
        direction,
      );
      marks.add(_marks(picture, direction));
    }
    expect(marks.first, marks.last);
  }, variant: both);

  for (final (name, build) in <(String, Widget Function())>[
    (
      'the boxes of a table',
      () => MacOs9Table<int>(
        rows: const [1, 2, 3],
        columns: [MacOs9TableColumn(label: '', textOf: (_) => '')],
        selected: const {},
        onSelected: null,
        isChecked: (_) => false,
        onChecked: (_, _) {},
      ),
    ),
    (
      'the lines of a data grid',
      () {
        final controller = RawDataGridController<int>(
          rows: const [1, 2, 3],
          rowKey: (row) => row,
          columns: [
            for (final id in ['a', 'b'])
              RawDataGridColumn.text(id: id, label: '', valueOf: (_) => ''),
          ],
        );
        addTearDown(controller.dispose);
        return MacOs9DataGrid(controller: controller, onRowsChanged: (_) {});
      },
    ),
  ]) {
    testWidgets(name, (tester) async {
      const size = Size(300, 200);
      final part = build();
      final ltr = await _draw(tester, part, size, TextDirection.ltr);
      await tester.pumpWidget(const SizedBox());
      final rtl = await _draw(tester, part, size, TextDirection.rtl);
      final wrong = <(int, int)>[];
      for (final (y, row) in ltr.indexed) {
        for (final (x, color) in row.indexed) {
          if (rtl[y][row.length - 1 - x] != color) wrong.add((x, y));
        }
      }
      expect(wrong, isEmpty);
    }, variant: both);
  }
}
