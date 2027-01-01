import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Counts how often what is in it is laid out.
class _Counted extends SingleChildRenderObjectWidget {
  const _Counted(this.laid, {super.child});
  final VoidCallback laid;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCounted(laid);
}

class _RenderCounted extends RenderProxyBox {
  _RenderCounted(this.laid);
  final VoidCallback laid;
  @override
  void performLayout() {
    laid();
    super.performLayout();
  }
}

void main() {
  const plain = [
    RawTableColumn(id: 'name'),
    RawTableColumn(id: 'date'),
    RawTableColumn(id: 'size'),
    RawTableColumn(id: 'kind'),
  ];
  late RawTableLayout layout;
  late List<RawTableLayout> told;
  late int builds, layouts;
  late ScrollController sideways, down;
  late List<String> pressed;
  late Map<String, FocusNode> heads;

  setUp(() {
    layout = const RawTableLayout();
    told = [];
    builds = layouts = 0;
    pressed = [];
    heads = {for (final column in plain) column.id: FocusNode()};
    sideways = ScrollController();
    down = ScrollController();
  });
  tearDown(() {
    sideways.dispose();
    down.dispose();
    for (final node in heads.values) {
      node.dispose();
    }
  });

  Future<void> show(
    WidgetTester t, {
    List<RawTableColumn> columns = plain,
    int rows = 1000,
    double width = 600,
    TextDirection way = TextDirection.ltr,
    bool takes = true,
    bool changes = true,
    bool afterHold = false,
  }) async {
    Widget cell(String word) => _Counted(
      () => layouts++,
      child: Builder(
        builder: (context) {
          builds++;
          return Text(word, softWrap: false);
        },
      ),
    );
    await t.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Directionality(
          textDirection: way,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: Align(
              alignment: Alignment.topLeft,
              child: Focus(
                autofocus: true,
                child: SizedBox(
                  width: width,
                  height: 420,
                  child: StatefulBuilder(
                    builder: (context, set) => RawTableColumns(
                      columns: columns,
                      layout: layout,
                      controller: sideways,
                      moveAfterHold: afterHold,
                      onLayoutChanged: !changes
                          ? null
                          : (now) {
                              told.add(now);
                              if (takes) set(() => layout = now);
                            },
                      child: Column(
                        children: [
                          RawTableLine(
                            child: SizedBox(
                              height: 20,
                              child: RawTableHeadings(
                                children: [
                                  for (final column in columns)
                                    Focus(
                                      focusNode: heads[column.id],
                                      child: GestureDetector(
                                        onTap: () => pressed.add(column.id),
                                        child: Text(column.id),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              controller: down,
                              itemExtent: 20,
                              itemCount: rows,
                              itemBuilder: (context, row) => RawTableLine(
                                child: RawTableCells(
                                  children: [
                                    for (final column in columns)
                                      cell('${column.id} $row'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Where the column [id] is, by its cell in the first row and by its heading, which agree.
  Rect column(WidgetTester t, String id) {
    Rect box(Finder text) => t.getRect(text);
    final cell = box(find.text('$id 0')), head = box(find.text(id));
    expect((head.left, head.width), (cell.left, cell.width));
    return cell;
  }

  Map<String, double> widths(WidgetTester t, [List<RawTableColumn>? of]) => {
    for (final c in of ?? plain) c.id: column(t, c.id).width,
  };

  Future<TestGesture> take(WidgetTester t, Offset at) =>
      t.startGesture(at, kind: PointerDeviceKind.mouse);

  testWidgets('columns share the room, and one keeps the width it is given', (
    t,
  ) async {
    await show(t);
    expect(widths(t).values, everyElement(150));
    await show(
      t,
      columns: const [
        RawTableColumn(id: 'name', minWidth: 300),
        RawTableColumn(id: 'date', width: 90),
        RawTableColumn(id: 'size', maxWidth: 60),
        RawTableColumn(id: 'kind'),
      ],
    );
    expect(widths(t).values, [300, 90, 60, 150]);
  });

  testWidgets('a drag builds no cell and lays out only what is on the screen', (
    t,
  ) async {
    await show(t);
    down.jumpTo(9000);
    await t.pump();
    final edge = t.getRect(find.text('name')).topRight + const Offset(-1, 9);
    final finger = await take(t, edge);
    builds = layouts = 0;
    for (var i = 1; i <= 60; i++) {
      await finger.moveBy(const Offset(2, 0));
      await t.pump(const Duration(microseconds: 16667));
      expect(t.getRect(find.text('name')).width, 150 + 2.0 * i);
    }
    expect(builds, 0);
    // A cell a row in the one column that changes, for the 20 rows in sight and those kept ready round them.
    expect(layouts / 60, inInclusiveRange(20, 50));
    expect(told, isEmpty);
    await finger.up();
    expect(told.single.widths, {
      'name': 270,
      'date': 150,
      'size': 150,
      'kind': 150,
    });
    await t.pump();
    expect(t.getRect(find.text('name')).width, 270);
  });

  testWidgets('sideways the headings go with the rows, and nothing is built', (
    t,
  ) async {
    layout = const RawTableLayout(
      widths: {'name': 400, 'date': 200, 'size': 200, 'kind': 200},
      room: 600,
    );
    await show(t);
    expect(sideways.position.maxScrollExtent, 400);
    builds = layouts = 0;
    sideways.jumpTo(250);
    await t.pump();
    expect(column(t, 'date').left, 150);
    expect((builds, layouts), (0, 0));
    // The rows scroll down as ever, under headings that stay.
    await t.dragFrom(const Offset(300, 200), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(down.offset, greaterThan(200));
    expect(sideways.offset, 250);
    expect(t.getRect(find.text('date')).left, 150);
    expect(t.getRect(find.text('date')).top, 3);
  });

  testWidgets('the others keep their widths and move along', (t) async {
    await show(t);
    final finger = await take(t, const Offset(301, 9));
    await finger.moveBy(const Offset(-50, 0));
    await finger.moveBy(const Offset(-20, 0));
    await finger.up();
    await t.pump();
    expect(widths(t).values, [150, 80, 150, 150]);
    expect(column(t, 'size').left, 230);
    expect(sideways.position.maxScrollExtent, 0);
  });

  testWidgets('at a limit the edge waits for the pointer', (t) async {
    const columns = [
      RawTableColumn(id: 'name', minWidth: 100, maxWidth: 180),
      RawTableColumn(id: 'date'),
    ];
    await show(t, columns: columns, width: 300);
    double name() => column(t, 'name').width;
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(149, 9));
    addTearDown(mouse.removePointer);
    await t.pump();
    expect(cursor(), SystemMouseCursors.resizeColumn);
    await mouse.down(const Offset(149, 9));
    for (final (by, width, look) in [
      (-90.0, 100.0, SystemMouseCursors.resizeRight),
      (30.0, 100.0, SystemMouseCursors.resizeRight),
      (30.0, 120.0, SystemMouseCursors.resizeColumn),
      (90.0, 180.0, SystemMouseCursors.resizeLeft),
    ]) {
      await mouse.moveBy(Offset(by, 0));
      await t.pump();
      expect(name(), width);
      expect(cursor(), look);
    }
    await mouse.up();
  });

  testWidgets('right to left the edges are at the left', (t) async {
    await show(t, way: TextDirection.rtl);
    expect(column(t, 'name'), const Rect.fromLTWH(450, 23, 150, 14));
    final finger = await take(t, const Offset(451, 9));
    await finger.moveBy(const Offset(-200, 0));
    await finger.up();
    await t.pump();
    expect(column(t, 'name'), const Rect.fromLTWH(250, 23, 350, 14));
    expect(sideways.position.maxScrollExtent, 200);
    sideways.jumpTo(200);
    await t.pump();
    expect(column(t, 'kind').left, 0);
  });

  testWidgets('a double click makes a column as wide as its widest cell', (
    t,
  ) async {
    await show(t);
    down.jumpTo(19000);
    await t.pump();
    final wide = t
        .renderObject<RenderBox>(find.text('size 960'))
        .getMaxIntrinsicWidth(double.infinity);
    final at = t.getRect(find.text('size')).topRight + const Offset(-1, 9);
    await t.tapAt(at, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 80));
    await t.tapAt(at, kind: PointerDeviceKind.mouse);
    await t.pump();
    expect(told.single.widths['size'], wide);
    expect(t.getRect(find.text('size')).width, wide);
  });

  testWidgets(
    'columns that filled the table fill a wider and a narrower one, others stay',
    (t) async {
      layout = const RawTableLayout(
        widths: {'name': 300, 'date': 100, 'size': 100, 'kind': 100},
        room: 600,
      );
      await show(t);
      expect(widths(t).values, [300, 100, 100, 100]);
      await show(t, width: 800);
      expect(widths(t).values, [350, 150, 150, 150]);
      await show(t, width: 340);
      // None gets narrower than its least width.
      expect(widths(t).values, [220, 40, 40, 40]);
      layout = const RawTableLayout(
        widths: {'name': 200, 'date': 100, 'size': 100, 'kind': 100},
        room: 600,
      );
      await show(t, width: 800);
      expect(widths(t).values, [200, 100, 100, 100]);
    },
  );

  testWidgets('Escape puts a held edge back, and the app hears nothing', (
    t,
  ) async {
    await show(t);
    final finger = await take(t, const Offset(149, 9));
    await finger.moveBy(const Offset(60, 0));
    await t.pump();
    expect(column(t, 'name').width, 210);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    expect(column(t, 'name').width, 150);
    // The pointer that held it is still down.
    await finger.moveBy(const Offset(60, 0));
    await finger.up();
    await t.pump();
    expect(column(t, 'name').width, 150);
    expect(told, isEmpty);
  });

  testWidgets('a layout the app sets waits while an edge is held', (t) async {
    await show(t);
    final finger = await take(t, const Offset(149, 9));
    await finger.moveBy(const Offset(60, 0));
    layout = const RawTableLayout(
      order: ['size', 'name'],
      widths: {'name': 90, 'date': 90, 'size': 90, 'kind': 90},
    );
    await show(t);
    expect(widths(t).values, [210, 150, 150, 150]);
    await finger.moveBy(const Offset(10, 0));
    await t.pump();
    expect(column(t, 'name'), const Rect.fromLTWH(0, 23, 220, 14));
    await finger.up();
    await t.pump();
    expect(widths(t).values, [220, 150, 150, 150]);
    expect(told.single.order, ['name', 'date', 'size', 'kind']);
    // Put back by Escape, the edge gives way to the app's.
    final other = await take(t, const Offset(219, 9));
    await other.moveBy(const Offset(60, 0));
    layout = const RawTableLayout(widths: {'name': 90, 'date': 90});
    await show(t);
    expect(column(t, 'name').width, 280);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    expect(column(t, 'name').width, 90);
    await other.up();
  });

  testWidgets('held past the side of the table an edge scrolls it along', (
    t,
  ) async {
    layout = const RawTableLayout(
      widths: {'name': 150, 'date': 150, 'size': 150, 'kind': 140},
    );
    await show(t);
    final finger = await take(t, const Offset(589, 9));
    await finger.moveTo(const Offset(610, 9));
    for (var i = 0; i < 61; i++) {
      await t.pump(const Duration(microseconds: 16667));
    }
    // The first frame begins it.
    expect(sideways.offset, moreOrLessEquals(160, epsilon: 5));
    expect(
      t.getRect(find.text('kind')).right,
      moreOrLessEquals(611, epsilon: 3),
    );
    // Back in the table it stops there.
    await finger.moveTo(const Offset(580, 9));
    await t.pump();
    final at = sideways.offset;
    await t.pump(const Duration(seconds: 1));
    expect(sideways.offset, at);
    await finger.up();
    await t.pump();
    expect(told.single.widths['kind'], moreOrLessEquals(290, epsilon: 5));
  });

  // Where the columns show, by the first row; the headings agree.
  Map<String, double> lefts(WidgetTester t) => {
    for (final c in plain)
      c.id: double.parse(column(t, c.id).left.toStringAsFixed(1)),
  };

  testWidgets(
    'a heading takes its column along, and a neighbour gives way at its half',
    (t) async {
      await show(t);
      final finger = await take(t, const Offset(75, 9));
      builds = 0;
      // It goes along from the first point on, though this is less than half over its neighbour.
      await finger.moveBy(const Offset(74, 0));
      await t.pump();
      expect(lefts(t), {'name': 74, 'date': 150, 'size': 300, 'kind': 450});
      await finger.moveBy(const Offset(2, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(lefts(t)['name'], 76);
      expect(lefts(t)['date'], inExclusiveRange(0, 75));
      await t.pump(const Duration(milliseconds: 50));
      expect(lefts(t), {'name': 76, 'date': 0, 'size': 300, 'kind': 450});
      // Two at once, and back past one of them; how far up or down doesn't matter.
      await finger.moveBy(const Offset(290, 200));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(lefts(t), {'name': 366, 'date': 0, 'size': 150, 'kind': 450});
      await finger.moveBy(const Offset(-150, 0));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(lefts(t), {'name': 216, 'date': 0, 'size': 300, 'kind': 450});
      expect(builds, 0);
      expect(told, isEmpty);
      await finger.up();
      expect(told.single.order, ['date', 'name', 'size', 'kind']);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(lefts(t)['name'], inExclusiveRange(150, 216));
      await t.pump(const Duration(milliseconds: 50));
      expect(lefts(t), {'name': 150, 'date': 0, 'size': 300, 'kind': 450});
      expect(pressed, isEmpty);
      await t.tapAt(const Offset(225, 9), kind: PointerDeviceKind.mouse);
      expect(pressed, ['name']);
      // Lifted and let go where it was, it is no change.
      final other = await take(t, const Offset(225, 9));
      await other.moveBy(const Offset(20, 0));
      await t.pump();
      await other.up();
      await t.pumpAndSettle();
      expect(told, hasLength(1));
      expect(lefts(t)['name'], 150);
    },
  );

  testWidgets('two fingers on a trackpad over an edge scroll the table', (
    t,
  ) async {
    layout = const RawTableLayout(
      widths: {'name': 300, 'date': 300, 'size': 300, 'kind': 300},
    );
    await show(t);
    final fingers = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await fingers.panZoomStart(const Offset(299, 9));
    for (var i = 1; i <= 6; i++) {
      await fingers.panZoomUpdate(
        const Offset(299, 9),
        pan: Offset(-20.0 * i, 0),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await fingers.panZoomEnd();
    await t.pumpAndSettle();
    expect(told, isEmpty);
    expect(sideways.offset, greaterThan(60));
  });

  testWidgets('a held cell is painted last, on its own ground', (t) async {
    const card = BoxDecoration(color: Color(0xFFEEEEEE)),
        chosen = BoxDecoration(color: Color(0xFF0088FF));
    await t.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RawTableColumns(
            columns: plain,
            heldDecoration: card,
            heldOpacity: 1,
            heldOffset: const Offset(0, -4),
            onLayoutChanged: (_) {},
            child: Column(
              children: [
                RawTableLine(
                  child: RawTableHeadings(
                    edgeBuilder: (_, _) => const SizedBox(
                      width: 4,
                      height: 20,
                      child: ColoredBox(color: Color(0xFF777777)),
                    ),
                    children: [
                      for (final column in plain)
                        SizedBox(height: 20, child: Text(column.id)),
                    ],
                  ),
                ),
                for (final behind in [null, chosen])
                  RawTableLine(
                    heldDecoration: behind,
                    child: SizedBox(
                      height: 30,
                      child: RawTableCells(
                        children: [for (final _ in plain) const Text('x')],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final finger = await take(t, const Offset(100, 9));
    await finger.moveBy(const Offset(30, 0));
    await t.pump();
    final cells = find.byType(RawTableCells);
    expect(
      t.renderObject(find.byType(RawTableHeadings)),
      paints
        ..rect(color: const Color(0xFF777777))
        ..rect(color: const Color(0xFF777777))
        ..rect(color: const Color(0xFF777777))
        ..rect(rect: const Rect.fromLTWH(30, 0, 200, 20), color: card.color)
        ..paragraph(),
    );
    expect(
      t.renderObject(cells.at(1)),
      paints
        ..rect(rect: const Rect.fromLTWH(30, 0, 200, 30), color: card.color),
    );
    expect(
      t.renderObject(cells.at(2)),
      paints
        ..rect(rect: const Rect.fromLTWH(30, 0, 200, 30), color: chosen.color),
    );
    await finger.up();
    await t.pumpAndSettle();
    expect(t.renderObject(cells.at(1)), isNot(paints..rect(color: card.color)));
  });

  testWidgets('Escape sends a column back, and the app hears nothing', (
    t,
  ) async {
    await show(t);
    final finger = await take(t, const Offset(75, 9));
    await finger.moveBy(const Offset(200, 0));
    await t.pumpAndSettle();
    expect(lefts(t)['date'], 0);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await finger.moveBy(const Offset(50, 0));
    await t.pumpAndSettle();
    expect(lefts(t), {'name': 0, 'date': 150, 'size': 300, 'kind': 450});
    await finger.up();
    expect(told, isEmpty);
  });

  testWidgets('one that stays can not be moved, and none goes past it', (
    t,
  ) async {
    const columns = [
      RawTableColumn(id: 'name', movable: false),
      RawTableColumn(id: 'date'),
      RawTableColumn(id: 'size'),
      RawTableColumn(id: 'kind'),
    ];
    await show(t, columns: columns);
    for (final (at, by) in [(75.0, 200.0), (225.0, -200.0)]) {
      final finger = await take(t, Offset(at, 9));
      await finger.moveBy(Offset(by, 0));
      await t.pump();
      await finger.up();
      await t.pumpAndSettle();
      expect(lefts(t), {'name': 0, 'date': 150, 'size': 300, 'kind': 450});
    }
    expect(told, isEmpty);
  });

  testWidgets(
    'a finger scrolls the table at once, and moves a column it holds',
    (t) async {
      layout = const RawTableLayout(
        widths: {'name': 300, 'date': 300, 'size': 300, 'kind': 300},
      );
      await show(t);
      await t.dragFrom(const Offset(200, 9), const Offset(-120, 0));
      await t.pumpAndSettle();
      expect(sideways.offset, greaterThan(80));
      expect(told, isEmpty);
      sideways.jumpTo(0);
      await t.pump();
      final finger = await t.startGesture(const Offset(150, 9));
      await t.pump(const Duration(milliseconds: 600));
      await finger.moveBy(const Offset(160, 0));
      await t.pumpAndSettle();
      expect(sideways.offset, 0);
      await finger.up();
      expect(told.single.order, ['date', 'name', 'size', 'kind']);
      await t.pumpAndSettle();
      expect(pressed, isEmpty);
      // Where a mouse has to hold too, it moves nothing at once.
      told.clear();
      await show(t, afterHold: true);
      final mouse = await take(t, const Offset(150, 9));
      await mouse.moveBy(const Offset(200, 0));
      await mouse.up();
      await t.pumpAndSettle();
      expect(told, isEmpty);
      final held = await take(t, const Offset(150, 9));
      await t.pump(const Duration(milliseconds: 600));
      await held.moveBy(const Offset(200, 0));
      await held.up();
      expect(told.single.order, ['name', 'date', 'size', 'kind']);
      await t.pumpAndSettle();
    },
  );

  testWidgets('keys on a heading move its column and size it', (t) async {
    for (final way in TextDirection.values) {
      final ltr = way == TextDirection.ltr,
          later = ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
          sooner = ltr
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight;
      layout = const RawTableLayout();
      told.clear();
      await show(t, way: way);
      heads['date']!.requestFocus();
      await t.pump();
      Future<void> press(
        LogicalKeyboardKey held,
        LogicalKeyboardKey key, [
        int times = 1,
      ]) async {
        await t.sendKeyDownEvent(held);
        await t.sendKeyDownEvent(key);
        for (var i = 1; i < times; i++) {
          await t.pump();
          await t.sendKeyRepeatEvent(key);
        }
        await t.sendKeyUpEvent(key);
        await t.sendKeyUpEvent(held);
        await t.pumpAndSettle();
      }

      await press(LogicalKeyboardKey.altLeft, later);
      expect(told.last.order, ['name', 'size', 'date', 'kind']);
      // Held, it goes on to the end and stays there.
      await press(LogicalKeyboardKey.altLeft, later, 4);
      expect(told.last.order, ['name', 'size', 'kind', 'date']);
      expect(told, hasLength(2));
      expect(heads['date']!.hasFocus, isTrue);
      await press(LogicalKeyboardKey.altLeft, sooner);
      expect(told.last.order, ['name', 'size', 'date', 'kind']);
      await press(LogicalKeyboardKey.shiftLeft, later, 3);
      expect(told.last.widths['date'], 180);
      await press(LogicalKeyboardKey.shiftLeft, sooner);
      expect(told.last.widths['date'], 170);
      expect(told.last, layout);
      final before = told.length;
      await t.sendKeyEvent(later);
      expect(told, hasLength(before));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('a screen reader moves and sizes a column by its heading', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    for (final way in TextDirection.values) {
      layout = const RawTableLayout();
      told.clear();
      await show(t, rows: 1, way: way);
      Set<String?> actions(String id) => {
        for (final action
            in t
                    .getSemantics(find.text(id))
                    .getSemanticsData()
                    .customSemanticsActionIds ??
                const <int>[])
          CustomSemanticsAction.getAction(action)!.label,
      };
      Future<void> act(String id, String label) async {
        t.semantics.customAction(
          find.semantics.byLabel(id),
          CustomSemanticsAction(label: label),
        );
        await t.pumpAndSettle();
      }

      const size = {'Make column wider', 'Make column narrower', 'Hide column'};
      final ltr = way == TextDirection.ltr;
      final later = ltr ? 'Move right' : 'Move left',
          sooner = ltr ? 'Move left' : 'Move right';
      expect(actions('name'), {later, ...size});
      expect(actions('date'), {later, sooner, ...size});
      expect(actions('kind'), {sooner, ...size});
      await act('name', later);
      expect(told.last.order, ['date', 'name', 'size', 'kind']);
      expect(actions('name'), {later, sooner, ...size});
      expect(actions('date'), {later, ...size});
      await act('name', 'Make column wider');
      await act('name', 'Make column wider');
      await act('name', 'Make column narrower');
      expect(told.last.widths['name'], 160);
    }
    semantics.dispose();
  });

  testWidgets('a move the app refuses goes back', (t) async {
    await show(t, takes: false);
    final finger = await take(t, const Offset(75, 9));
    await finger.moveBy(const Offset(200, 0));
    await finger.up();
    expect(told, hasLength(1));
    await t.pumpAndSettle();
    expect(lefts(t), {'name': 0, 'date': 150, 'size': 300, 'kind': 450});
  });

  testWidgets('an app that keeps nothing gets the widths it gave', (t) async {
    await show(t, takes: false);
    final finger = await take(t, const Offset(149, 9));
    await finger.moveBy(const Offset(60, 0));
    await t.pump();
    expect(column(t, 'name').width, 210);
    await finger.up();
    await t.pump();
    await t.pump();
    expect(told, hasLength(1));
    expect(column(t, 'name').width, 150);
    // Without anyone to tell, an edge can't be taken.
    await show(t, changes: false);
    final other = await take(t, const Offset(149, 9));
    await other.moveBy(const Offset(60, 0));
    await t.pump();
    expect(column(t, 'name').width, 150);
    await other.up();
  });

  testWidgets('an order shows, to a screen reader too', (t) async {
    final semantics = t.ensureSemantics();
    layout = const RawTableLayout(order: ['gone', 'kind', 'name', 'size']);
    await show(t, rows: 1);
    // One the layout doesn't know stands after the one the app gives before it.
    final shown = ['kind', 'name', 'date', 'size'];
    expect([for (final id in shown) column(t, id).left], [0, 150, 300, 450]);
    expect(
      t.getSemantics(find.text('kind 0')).label,
      [for (final id in shown) '$id 0'].join('\n'),
    );
    semantics.dispose();
  });

  test(
    'a layout is read as it was written, and what is unknown is passed over',
    () {
      const all = RawTableLayout(
        order: ['size', 'name'],
        widths: {'name': 210.5, 'size': 80},
        room: 600,
      );
      expect(RawTableLayout.fromJson(all.toJson()), all);
      expect(RawTableLayout.fromJson(const {}), const RawTableLayout());
      expect(
        RawTableLayout.fromJson(const {
          'order': ['size', 3, 'name'],
          'widths': {'name': 210.5, 'size': 80, 'date': 'wide', 'kind': -4},
          'room': 600,
          'hidden': ['date'],
        }),
        all,
      );
    },
  );
}
