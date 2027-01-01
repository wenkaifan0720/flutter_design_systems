import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  group('the layout', () {
    test('one that 1.6.0 of Liquid Glass saved reads as before', () {
      final saved = jsonDecode(
        '{"order":["name","size","kind"],'
        '"widths":{"name":240.0,"size":90.0,"kind":120.0},"room":450.0}',
      ) as Map<String, Object?>;
      final layout = RawTableLayout.fromJson(saved);
      expect(
        layout,
        const RawTableLayout(
          order: ['name', 'size', 'kind'],
          widths: {'name': 240, 'size': 90, 'kind': 120},
          room: 450,
        ),
      );
      expect(layout.shown, isEmpty);
      // Until somebody hides a column it is written as before, too.
      expect(jsonEncode(layout.toJson()), jsonEncode(saved));
    });

    test('hidden columns are written down, and nonsense is passed over', () {
      const layout = RawTableLayout(shown: {'size': false, 'tags': true});
      final json = jsonEncode(layout.toJson());
      expect(
        RawTableLayout.fromJson(jsonDecode(json) as Map<String, Object?>),
        layout,
      );
      expect(layout, isNot(const RawTableLayout(shown: {'size': false})));
      expect(
        RawTableLayout.fromJson(const {
          'shown': {'size': false, 'kind': 'no', 'tags': null},
        }),
        const RawTableLayout(shown: {'size': false}),
      );
      expect(
        RawTableLayout.fromJson(const {'shown': 3}),
        const RawTableLayout(),
      );
    });

    test('the others share the room of one that goes, and give it back', () {
      const filled = RawTableLayout(
        widths: {'name': 200, 'size': 100, 'kind': 150},
        room: 450,
      );
      final without = filled.withColumn('size', shown: false);
      expect(without.widths, {'name': 250, 'size': 100, 'kind': 200});
      expect(without.shown, {'size': false});
      expect(without.withColumn('size', shown: true).widths, filled.widths);
      expect(without.withColumn('size', shown: false), without);
    });

    test('columns that do not fill the table keep their widths', () {
      const loose = RawTableLayout(
        widths: {'name': 200, 'size': 100, 'kind': 100},
        room: 450,
      );
      expect(loose.withColumn('size', shown: false).widths, loose.widths);
    });

    test('a narrow one gives what it has, and the rest give more', () {
      const two = RawTableLayout(
        widths: {'name': 500, 'kind': 50, 'size': 200},
        room: 550,
        shown: {'size': false},
      );
      expect(two.withColumn('size', shown: true).widths, {
        'name': 350,
        'kind': 0,
        'size': 200,
      });
    });
  });

  const plain = [
    RawTableColumn(id: 'name', label: 'Name'),
    RawTableColumn(id: 'date', label: 'Date'),
    RawTableColumn(id: 'size', label: 'Size'),
    RawTableColumn(id: 'kind', label: 'Kind'),
  ];
  late RawTableLayout layout;
  late List<RawTableLayout> told;
  late Map<String, FocusNode> heads;
  late List<String> asked;
  late BuildContext inside;

  setUp(() {
    layout = const RawTableLayout();
    told = [];
    asked = [];
    heads = {for (final column in plain) column.id: FocusNode()};
  });
  tearDown(() {
    for (final node in heads.values) {
      node.dispose();
    }
  });

  Future<void> show(
    WidgetTester t, {
    List<RawTableColumn> columns = plain,
    TextDirection way = TextDirection.ltr,
    double width = 600,
    bool keeps = true,
  }) async {
    await t.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [DefaultWidgetsLocalizations.delegate],
        child: Directionality(
          textDirection: way,
          child: MediaQuery(
            data: const MediaQueryData(supportsAnnounce: true),
            child: Focus(
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  child: StatefulBuilder(
                    builder: (context, set) => RawTableColumns(
                      columns: columns,
                      layout: layout,
                      onLayoutChanged: (now) {
                        told.add(now);
                        if (keeps) set(() => layout = now);
                      },
                      child: Column(
                        children: [
                          RawTableLine(
                            child: RawTableHeadings(
                              onChooseColumns: (heading, id) => asked.add(id),
                              children: [
                                for (final column in columns)
                                  Focus(
                                    focusNode: heads[column.id],
                                    child: SizedBox(
                                      height: 30,
                                      child: Text('head ${column.id}'),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          for (var row = 0; row < 3; row++)
                            RawTableLine(
                              child: RawTableCells(
                                children: [
                                  for (final column in columns)
                                    Builder(
                                      builder: (context) {
                                        inside = context;
                                        return Text('${column.id} $row');
                                      },
                                    ),
                                ],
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

  Rect head(WidgetTester t, String id) => t.getRect(
    find
        .ancestor(of: find.text('head $id'), matching: find.byType(SizedBox))
        .first,
  );

  RawTableColumnChoice choice(String id) =>
      RawTableColumns.choicesOf(inside).singleWhere((c) => c.column.id == id);

  testWidgets('a column goes with its heading, and the others take its room', (
    t,
  ) async {
    await show(t);
    expect(head(t, 'size'), const Rect.fromLTWH(300, 0, 150, 30));
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(find.text('head size'), findsNothing);
    expect(find.text('size 0'), findsNothing);
    expect(head(t, 'name').width, 200);
    expect(head(t, 'kind'), const Rect.fromLTWH(400, 0, 200, 30));
    expect(t.getTopLeft(find.text('kind 2')).dx, 400);
    // Nobody changed a width, and so the columns go on sharing the room by themselves.
    expect(told, [
      const RawTableLayout(shown: {'size': false}),
    ]);
    await show(t, width: 300);
    await t.pumpAndSettle();
    expect(head(t, 'kind').width, 100);
    await show(t);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'size'), const Rect.fromLTWH(300, 0, 150, 30));
  });

  testWidgets('it comes back where it was and as wide', (t) async {
    layout = const RawTableLayout(
      order: ['kind', 'size', 'name', 'date'],
      widths: {'name': 200, 'date': 150, 'size': 100, 'kind': 150},
      room: 600,
    );
    final before = layout;
    await show(t);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    for (final (id, width) in [('name', 700 / 3), ('date', 550 / 3)]) {
      expect(layout.widths[id], closeTo(width, .01));
    }
    expect(layout.widths['size'], 100);
    expect(layout.order, before.order);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'size').left, closeTo(150, .01));
    expect(head(t, 'size').width, closeTo(100, .01));
    expect(head(t, 'name').width, closeTo(200, .01));
    expect(head(t, 'date').right, closeTo(600, .01));
  });

  testWidgets('limits hold as the others take the room', (t) async {
    layout = const RawTableLayout(
      widths: {'name': 300, 'date': 100, 'size': 100, 'kind': 100},
      room: 600,
    );
    await show(
      t,
      columns: const [
        RawTableColumn(id: 'name'),
        RawTableColumn(id: 'date', maxWidth: 110),
        RawTableColumn(id: 'size'),
        RawTableColumn(id: 'kind', width: 100, resizable: false),
      ],
    );
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'date').width, closeTo(110, .01));
    expect(head(t, 'kind').width, closeTo(100, .01));
    expect(head(t, 'name').width, closeTo(390, .01));
  });

  testWidgets('the others glide to their places', (t) async {
    await show(t);
    final from = head(t, 'kind').left;
    choice('date').onPressed!();
    await t.pump();
    expect(head(t, 'kind').left, closeTo(from, 1));
    await t.pump(const Duration(milliseconds: 50));
    expect(head(t, 'kind').left, inExclusiveRange(400, from));
    await t.pumpAndSettle();
    expect(head(t, 'kind').left, 400);
  });

  testWidgets('one that starts hidden shows when people or the app say so', (
    t,
  ) async {
    const columns = [
      RawTableColumn(id: 'name', label: 'Name'),
      RawTableColumn(id: 'kind', label: 'Kind'),
      RawTableColumn(id: 'size', width: 120, startsHidden: true),
    ];
    await show(t, columns: columns);
    expect(find.text('head size'), findsNothing);
    expect(choice('size').shown, isFalse);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'size'), const Rect.fromLTWH(480, 0, 120, 30));
    expect(layout.shown, {'size': true});
    layout = layout.withColumn('size', shown: false);
    await show(t, columns: columns);
    await t.pumpAndSettle();
    expect(find.text('head size'), findsNothing);
    expect(head(t, 'kind').right, 600);
    // Shown for the first time in a table whose widths people changed, it takes its room from the others.
    layout = const RawTableLayout(
      widths: {'name': 400, 'kind': 200},
      room: 600,
    );
    await show(t, columns: columns);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'name').width, closeTo(340, .01));
    expect(head(t, 'size').right, closeTo(600, .01));
  });

  testWidgets('the last one stays, and so does one that can not be hidden', (
    t,
  ) async {
    const columns = [
      RawTableColumn(id: 'name', hideable: false),
      RawTableColumn(id: 'size'),
    ];
    await show(t, columns: columns);
    expect(choice('name').onPressed, isNull);
    expect(RawTableColumns.showAllOf(inside), isNull);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'name').width, 600);
    expect(RawTableColumns.choicesOf(inside).map((c) => c.shown), [
      true,
      false,
    ]);
    RawTableColumns.showAllOf(inside)!();
    await t.pumpAndSettle();
    expect(head(t, 'size').width, 300);

    layout = const RawTableLayout(shown: {'name': false, 'size': false});
    await show(t);
    layout = const RawTableLayout(
      shown: {'name': false, 'date': false, 'size': false, 'kind': false},
    );
    await show(t);
    await t.pumpAndSettle();
    expect(head(t, 'name').width, 600);
    expect(choice('name').onPressed, isNull);
  });

  testWidgets('right to left the others close up to the right', (t) async {
    await show(t, way: TextDirection.rtl);
    choice('name').onPressed!();
    await t.pumpAndSettle();
    expect(head(t, 'date'), const Rect.fromLTWH(400, 0, 200, 30));
    expect(head(t, 'kind').left, 0);
  });

  testWidgets('a hidden column is no place to move past', (t) async {
    layout = const RawTableLayout(shown: {'date': false});
    await show(t);
    heads['size']!.requestFocus();
    await t.pump();
    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await t.pumpAndSettle();
    expect(head(t, 'size').left, 0);
    expect(layout.order, ['size', 'date', 'name', 'kind']);
    expect(layout.shown, {'date': false});
  });

  testWidgets('the keyboard goes to the next heading, at the end to the one '
      'before', (t) async {
    await show(t);
    heads['size']!.requestFocus();
    await t.pump();
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(heads['kind']!.hasPrimaryFocus, isTrue);
    choice('kind').onPressed!();
    await t.pumpAndSettle();
    expect(heads['date']!.hasPrimaryFocus, isTrue);
    // Another one that goes leaves it where it is, and so does one that had it before.
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    heads['name']!.requestFocus();
    await t.pump();
    choice('date').onPressed!();
    await t.pumpAndSettle();
    expect(heads['name']!.hasPrimaryFocus, isTrue);
  });

  testWidgets('Shift+F10 and the menu key ask for the menu of the columns', (
    t,
  ) async {
    await show(t);
    heads['size']!.requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    expect(asked, isEmpty);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    expect(asked, ['size', 'size']);
  });

  testWidgets('a screen reader hides a column by its heading, and hears it', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(t);
    SemanticsNode node(String id) => t.getSemantics(find.text('head $id'));
    Iterable<String?> labels(String id) => [
      for (final action
          in node(id).getSemanticsData().customSemanticsActionIds ??
              const <int>[])
        CustomSemanticsAction.getAction(action)!.label,
    ];
    Future<void> act(String id, String label) async {
      node(id).owner!.performAction(
        node(id).id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: label),
        ),
      );
      await t.pumpAndSettle();
    }

    expect(labels('size'), containsAll(['Hide column', 'Choose columns']));
    await act('size', 'Choose columns');
    expect(asked, ['size']);
    await act('size', 'Hide column');
    expect(layout.shown, {'size': false});
    expect(t.takeAnnouncements().map((a) => a.message), ['Size, hidden']);
    RawTableColumns.showAllOf(inside)!();
    await t.pumpAndSettle();
    expect(t.takeAnnouncements().map((a) => a.message), ['Size, shown']);
    await act('name', 'Hide column');
    await act('date', 'Hide column');
    await act('size', 'Hide column');
    expect(labels('kind'), isNot(contains('Hide column')));
    semantics.dispose();
  });

  testWidgets('an app that refuses gets its column back', (t) async {
    await show(t, keeps: false);
    choice('size').onPressed!();
    await t.pumpAndSettle();
    expect(told, hasLength(1));
    expect(head(t, 'size').width, 150);
  });
}
