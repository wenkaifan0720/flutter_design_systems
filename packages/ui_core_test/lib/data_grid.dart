/// Tests for a design system's data grid over ui_core's `RawDataGrid` ([testDataGrid]): what it shows while rows load
/// and when that fails, how people change cells, select rows and choose columns, and that it holds in large text, from
/// right to left and under a finger.
///
/// ```dart
/// testDataGrid(
///   app: (home) => PlannerApp(home: home),
///   grid: (controller, layout, onLayoutChanged, onRowsChanged) => PlannerDataGrid(
///     controller: controller,
///     semanticLabel: 'Work',
///     layout: layout,
///     onLayoutChanged: onLayoutChanged,
///     onRowsChanged: onRowsChanged,
///   ),
///   waiting: find.byType(PlannerSkeleton),
/// );
/// ```
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show CheckedState;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// A row of the grid that [testDataGrid] tests.
@immutable
class DataGridTestRow {
  /// A row with [name] that took [hours].
  const DataGridTestRow(
    this.name,
    this.hours, {
    this.client = '',
    this.isBilled = false,
    this.parts = const [],
  });

  /// What it is called.
  final String name;

  /// How long it took.
  final double hours;

  /// Whom it was for.
  final String client;

  /// Whether it has been billed.
  final bool isBilled;

  /// The rows in it.
  final List<DataGridTestRow> parts;

  DataGridTestRow _with({double? hours, bool? isBilled}) => DataGridTestRow(
    name,
    hours ?? this.hours,
    client: client,
    isBilled: isBilled ?? this.isBilled,
    parts: parts,
  );
}

/// Builds the design system's data grid over the controller, with the layout, what it calls when people change that, and
/// what it calls with the rows they changed. Pass each on as it is; the last is null for a grid that is only to read.
typedef DataGridTestBuilder = Widget Function(
  RawDataGridController<DataGridTestRow> controller,
  RawTableLayout layout,
  ValueChanged<RawTableLayout> onLayoutChanged,
  ValueChanged<List<RawDataGridChange<DataGridTestRow>>>? onRowsChanged,
);

/// Tests the data grid of a design system: what it builds round `RawDataGrid`, whose own behaviour ui_core tests.
///
/// [app] puts a home page in the design system's app, which also has to show its toasts. [grid] builds the grid.
/// [waiting] finds what stands in the place of a cell whose row is loading. [totalsRule] is the width of the line above
/// the totals, for a design system in which it is heavier than the one between two rows. [rowsAreLines] is for a design
/// system on a grid of letters, where a row is a line of text with nothing round it.
void testDataGrid({
  required Widget Function(Widget home) app,
  required DataGridTestBuilder grid,
  required Finder waiting,
  int totalsRule = 1,
  bool rowsAreLines = false,
}) {
  final test = _Grid(app, grid);
  final onMac = TargetPlatformVariant.only(TargetPlatform.macOS),
      onPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

  group('the data grid', () {
    testWidgets(
      'has something in the place of rows on their way, and a way to try again what failed',
      (tester) async {
        var fails = false;
        final controller = _lazy(5000, fails: () => fails);
        await test.show(tester, controller);
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          waiting,
          findsNothing,
          reason: 'Rows that come at once need none of it.',
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(waiting, findsAtLeast(10));
        await tester.pump(const Duration(milliseconds: 300));
        expect(waiting, findsNothing);
        expect(find.text('Row 3'), findsOneWidget);
        fails = true;
        controller.query = 'x';
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(waiting, findsNothing);
        expect(_said("Couldn't load results"), findsOneWidget);
        expect(
          find.textContaining('502'),
          findsNothing,
          reason: 'An error is for the app and not for people.',
        );
        fails = false;
        await tester.tap(_said('Try again'));
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pump();
        expect(_said('Try again'), findsNothing);
        expect(find.text('Row 3'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
      },
      variant: onMac,
    );

    testWidgets(
      'says how many rows a group of a server has before they are loaded',
      (tester) async {
        await test.show(
          tester,
          RawDataGridController.lazy(
            rowKey: (row) => row.name,
            groupBy: const ['billed'],
            load: (request) async {
              await Future<void>.delayed(const Duration(milliseconds: 400));
              return request.groupColumn == null
                  ? const RawDataGridResponse(
                      rows: [DataGridTestRow('Sign', 2.5)],
                      rowCount: 1,
                    )
                  : const RawDataGridResponse.groups([
                      RawDataGridGroup(
                        true,
                        label: 'Billed in May',
                        rowCount: 1250,
                      ),
                      RawDataGridGroup(false, label: 'Open', rowCount: 1),
                    ]);
            },
            columns: _columns(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pump();
        expect(
          find.textContaining('1,250', findRichText: true),
          findsOneWidget,
        );
        await tester.tap(
          find.textContaining('Open', findRichText: true),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(const Duration(milliseconds: 150));
        expect(waiting, findsAtLeast(3));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(find.text('Sign'), findsOneWidget);
        expect(waiting, findsNothing);
        await tester.pump(const Duration(seconds: 1));
      },
      variant: onMac,
    );

    testWidgets('says how it goes when people copy rows that are not loaded', (
      tester,
    ) async {
      final copied = <String>[];
      var isLate = false, fails = false;
      _clipboard(
        tester,
        write: (text) {
          // As a browser does when too much time has gone since the key press.
          if (isLate) throw PlatformException(code: 'copy_fail');
          copied.add(text);
        },
      );
      final controller = _lazy(50000, fails: () => fails);
      await test.show(tester, controller);
      await tester.pump(const Duration(milliseconds: 500));
      Future<void> copy(int last) async {
        controller
          ..selectCell(0, 'name')
          ..selectCell(last, 'name', extend: true);
        unawaited(controller.copy());
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 250));
      }

      await copy(2499);
      expect(_said('Loading: 2,500 rows'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(copied.single.split('\n'), hasLength(2500));
      expect(_said('Copied'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      fails = true;
      await copy(2999);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(_said("Couldn't load results"), findsOneWidget);
      fails = false;
      isLate = true;
      await tester.tap(_said('Try again'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(_said('3,000 rows'), findsOneWidget);
      expect(copied, hasLength(1));
      isLate = false;
      await tester.tap(_said('Copy'));
      await tester.pump(const Duration(seconds: 1));
      expect(copied.last.split('\n'), hasLength(3000));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      await copy(40000);
      expect(_said('At most 10,000 rows at once'), findsOneWidget);
      expect(copied, hasLength(2));
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }, variant: onMac);

    testWidgets('marks a change that was refused, with a way to mend it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final saves = <Completer<RawDataGridSaved<DataGridTestRow>>>[];
      final rows = _rows(40);
      final controller = RawDataGridController<DataGridTestRow>.lazy(
        rowKey: (row) => row.name,
        load: (request) => RawDataGridResponse(
          rows: rows.skip(request.first).take(request.count).toList(),
          rowCount: rows.length,
        ),
        save: (changes) {
          saves.add(Completer());
          return saves.last.future;
        },
        columns: _columns(canChange: true),
      );
      await test.show(tester, controller);
      await tester.pump();
      controller
        ..selectCell(1, 'hours')
        ..edit();
      await tester.pump();
      await tester.pump();
      tester.testTextInput.enterText('30');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('30'), findsOneWidget);
      saves[0].complete(
        const RawDataGridSaved(refused: {'Row 1': 'At most 24'}),
      );
      await tester.pumpAndSettle();
      expect(find.text('30'), findsNothing);
      expect(_said('Not saved: At most 24'), findsOneWidget);
      expect(
        _saidOn(tester),
        contains(allOf(contains('1.5'), contains('At most 24'))),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('1.5')));
      await tester.pump();
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(
        find.text('At most 24'),
        findsOneWidget,
        reason: 'A pointer on the cell doesn\'t show why.',
      );
      await mouse.removePointer();
      await tester.pumpAndSettle();
      await tester.tap(_said('Edit'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '30',
      );
      expect(find.text('At most 24'), findsOneWidget);
      tester.testTextInput.enterText('3');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(
        _said('Not saved: At most 24'),
        findsNothing,
        reason: 'The message stays though it is mended.',
      );
      saves[1].completeError(Exception('offline'));
      await tester.pumpAndSettle();
      expect(_said('Not saved'), findsOneWidget);
      await tester.tap(_said('Try again'));
      await tester.pump();
      expect(controller.rowAt(1)!.hours, 3);
      saves[2].complete(const RawDataGridSaved());
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(_saidOn(tester), isNot(contains(contains('At most 24'))));
      expect(controller.rowAt(1)!.hours, 3);
      semantics.dispose();
    }, variant: onMac);

    testWidgets('has a yes and a no that a screen reader reads', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await test.show(tester, _grid(20));
      await tester.pumpAndSettle();
      expect(_saidOn(tester), containsAll([contains('Yes'), contains('No')]));
      semantics.dispose();
    }, variant: onMac);

    for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets(
        'has check boxes that select rows, and one in the heading for all',
        (tester) async {
          final semantics = tester.ensureSemantics();
          final controller = RawDataGridController(
            rows: _rows(20),
            columns: [
              const RawDataGridColumn<DataGridTestRow>.selection(),
              ..._columns(),
            ],
          );
          await test.show(tester, controller);
          await tester.pumpAndSettle();
          final heading = find.bySemanticsLabel(RegExp('^Select [aA]ll')),
              first = find.bySemanticsLabel(RegExp('Row 0'));
          final kind = platform == TargetPlatform.iOS
              ? PointerDeviceKind.touch
              : PointerDeviceKind.mouse;
          CheckedState isChecked() => tester
              .getSemantics(heading)
              .getSemanticsData()
              .flagsCollection
              .isChecked;
          Future<void> press(Offset at) async {
            await tester.tapAt(at, kind: kind);
            await tester.pumpAndSettle();
          }

          final box = Offset(
            tester.getCenter(heading).dx,
            tester.getCenter(first.first).dy,
          );
          expect(isChecked(), CheckedState.isFalse);
          await press(box);
          expect(controller.selectedRows.single.name, 'Row 0');
          expect(isChecked(), CheckedState.mixed);
          // Beside the box it is the same.
          await press(box + const Offset(13, 0));
          expect(controller.selectedCount, 0);
          await press(tester.getCenter(heading));
          expect(controller.selectedCount, 20);
          expect(isChecked(), CheckedState.isTrue);
          semantics.dispose();
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }

    for (final platform in const [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets(
        'names all that a screen reader can press, on ${platform.name}',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await test.show(tester, _grid(20));
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          semantics.dispose();
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }

    testWidgets('copies with a right click on a cell', (tester) async {
      final copied = <String>[];
      _clipboard(tester, write: copied.add);
      await test.show(tester, _grid(1000));
      await _choose(tester, 'Row 2', 'Copy');
      expect(copied, ['Row 2']);
    }, variant: onMac);

    testWidgets(
      'hides a column with a right click on its heading, and shows it again',
      (tester) async {
        await test.show(tester, _grid(1000));
        Future<void> open(String heading) async {
          await tester.tapAt(
            tester.getCenter(_heading(heading)),
            buttons: kSecondaryButton,
            kind: PointerDeviceKind.mouse,
          );
          await tester.pumpAndSettle();
        }

        await open('Hours');
        expect(
          _said('Copy'),
          findsNothing,
          reason: 'The menu of the cells opens on a heading.',
        );
        await tester.tap(_said('Hide', isWhole: false));
        await tester.pumpAndSettle();
        expect(_heading('Hours'), findsNothing);
        await open('Billed');
        await tester.tap(_said('Show', isWhole: false));
        await tester.pumpAndSettle();
        expect(_heading('Hours'), findsOneWidget);
      },
      variant: onMac,
    );

    testWidgets('hides a column after a long press on its heading', (
      tester,
    ) async {
      await test.show(tester, _grid(1000));
      await tester.longPress(_heading('Hours'));
      await tester.pumpAndSettle();
      // On a phone a system may have a switch for each in place of a menu.
      final hide = _said('Hide', isWhole: false);
      await tester.tap(hide.evaluate().isEmpty ? _heading('Hours').last : hide);
      await tester.pumpAndSettle();
      expect(test.layout.shown, {'hours': false});
      await tester.pumpWidget(const SizedBox());
    }, variant: onPhone);

    testWidgets('is one stop for Tab, and says so when it has no rows', (
      tester,
    ) async {
      final controller = _grid(1000);
      await test.show(tester, controller);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(controller.range.value?.column, 'name');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(controller.range.value?.column, 'hours');
      controller.query = 'nowhere';
      await tester.pumpAndSettle();
      expect(find.text('Row 0'), findsNothing);
      expect(_said('No results'), findsOneWidget);
      controller
        ..query = ''
        ..rows = const [];
      await tester.pumpAndSettle();
      expect(_said('No rows'), findsOneWidget);
    }, variant: onMac);

    for (final direction in TextDirection.values) {
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        testWidgets('cuts no words at double text size, ${direction.name}', (
          tester,
        ) async {
          final controller = _grid(1000);
          double row() =>
              tester.getTopLeft(find.text('Row 2')).dy -
              tester.getTopLeft(find.text('Row 1')).dy;
          await test.show(tester, controller);
          final before = row();
          await test.show(tester, controller, scale: 2, direction: direction);
          final after = row();
          // Two lines on a phone have room for one that is twice as high.
          final grows = !rowsAreLines || platform != TargetPlatform.iOS;
          expect(
            after,
            grows ? greaterThan(before * 1.25) : greaterThanOrEqualTo(before),
          );
          for (final text in ['Row 2', '2.5']) {
            final words = tester.renderObject<RenderParagraph>(find.text(text));
            expect(words.didExceedMaxLines, isFalse, reason: text);
            expect(
              words.size.height,
              rowsAreLines ? lessThanOrEqualTo(after) : lessThan(after),
              reason: text,
            );
          }
          expect(tester.takeException(), isNull);
        }, variant: TargetPlatformVariant.only(platform));
      }

      testWidgets(
        'keeps a sum whole in its column at double text size, ${direction.name}',
        (tester) async {
          final controller = RawDataGridController(
            rows: const [
              DataGridTestRow('Map', 1234000000, client: 'Museum'),
              DataGridTestRow('Signs', 567890.5, client: 'Museum'),
              DataGridTestRow('Menu', 3, client: 'Nord'),
            ],
            groupBy: const ['client'],
            columns: _columns(client: true, hasTotal: true),
          );
          await test.show(tester, controller, scale: 2, direction: direction);
          for (final sum in ['1,234,567,890.5', '1,234,567,893.5']) {
            final text = find.text(sum);
            expect(text, findsOneWidget);
            expect(
              tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
              isFalse,
            );
            final at = tester.getRect(text);
            expect(at.width, lessThanOrEqualTo(200));
            expect(at.left, greaterThanOrEqualTo(0));
            expect(at.right, lessThanOrEqualTo(600));
          }
          final total = tester.getRect(find.text('Total'));
          expect(
            direction == TextDirection.ltr ? total.left : 600 - total.right,
            lessThan(40),
          );
          expect(
            tester
                .renderObject<RenderParagraph>(find.text('Nord').first)
                .didExceedMaxLines,
            isFalse,
          );
          expect(tester.takeException(), isNull);
        },
        variant: onMac,
      );
    }

    testWidgets('has rows as high as a finger needs, and grips to pull', (
      tester,
    ) async {
      await test.show(tester, _grid(1000));
      final row =
          tester.getTopLeft(find.text('Row 2')).dy -
          tester.getTopLeft(find.text('Row 1')).dy;
      expect(row, greaterThanOrEqualTo(40));
      await tester.dragFrom(
        Offset(140 + 100 - 8, tester.getCenter(_heading('Hours')).dy),
        const Offset(40, 0),
      );
      await tester.pumpAndSettle();
      expect(test.layout.widths['hours'], closeTo(140, 2));
    }, variant: onPhone);

    testWidgets('keeps the words where they are as a cell is opened', (
      tester,
    ) async {
      await test.show(tester, _grid(1000, canChange: true), canChange: true);
      for (final text in ['Row 2', '2.5']) {
        await _press(tester, text);
        final words = tester.renderObject<RenderParagraph>(find.text(text)),
            all = TextSelection(baseOffset: 0, extentOffset: text.length);
        final before = words.localToGlobal(
          words.getBoxesForSelection(all).first.toRect().topLeft,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.f2);
        await tester.pump();
        final field = tester.renderObject<RenderEditable>(
          find.byElementPredicate(
            (element) => element.renderObject is RenderEditable,
          ),
        );
        final at = field.localToGlobal(
          field.getBoxesForSelection(all).first.toRect().topLeft,
        );
        // The lines of a field are rounded differently from those of a text.
        expect(at.dx, closeTo(before.dx, .2), reason: text);
        expect(at.dy, closeTo(before.dy, .2), reason: text);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
      }
    }, variant: onMac);

    testWidgets(
      'says what is wrong with a value under it, also in the last row',
      (tester) async {
        final controller = _grid(1000, canChange: true);
        await test.show(tester, controller, canChange: true);
        final field = find.byType(EditableText),
            wrong = _said("Can't read this number");
        await _press(tester, '2.5');
        tester.testTextInput.enterText('many');
        await tester.pump();
        final height = tester.getSize(field).height;
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(
          tester.getRect(wrong).top,
          greaterThan(tester.getRect(field).top),
        );
        expect(tester.getSize(field).height, height);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        controller
          ..selectCell(999, 'hours')
          ..edit();
        await tester.pump();
        tester.testTextInput.enterText('many');
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(tester.getRect(wrong).bottom, lessThanOrEqualTo(400));
        expect(tester.takeException(), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      },
      variant: onMac,
    );

    testWidgets('turns a checkbox over, which takes no keyboard', (
      tester,
    ) async {
      final controller = _grid(1000, canChange: true);
      await test.show(tester, controller, canChange: true);
      await tester.tapAt(
        // At the start of its column, in a line with the heading.
        Offset(
          tester.getTopLeft(_heading('Billed')).dx + 8,
          tester.getCenter(find.text('Row 1')).dy,
        ),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(test.calls.single.single.after.isBilled, isTrue);
      expect(controller.range.value?.row, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(test.calls.last.single.after.isBilled, isFalse);
      await tester.pumpAndSettle();
    }, variant: onMac);

    testWidgets(
      "cuts, pastes and empties with a right click, and says what didn't fit",
      (tester) async {
        String? copied;
        _clipboard(tester, write: (text) => copied = text, read: () => copied);
        await test.show(tester, _grid(1000, canChange: true), canChange: true);
        await _choose(tester, '2.5', 'Cut');
        expect(copied, '2.5');
        expect(test.calls.single.single.after.hours, 0);
        await _choose(tester, '3.5', 'Paste');
        expect(test.calls.last.single.after.hours, 2.5);
        await _choose(tester, '4.5', 'Clear');
        expect(test.calls.last.single.after.hours, 0);
        copied = 'many';
        await _choose(tester, '5.5', 'Paste');
        expect(_said("1 value didn't fit"), findsOneWidget);
        await tester.pumpAndSettle(const Duration(seconds: 10));
      },
      variant: onMac,
    );

    testWidgets('has one line between the last row and the totals', (
      tester,
    ) async {
      await test.show(
        tester,
        RawDataGridController(
          rows: _rows(3),
          columns: _columns(hasTotal: true),
        ),
      );
      await tester.pumpAndSettle();
      // Beside the names.
      Future<int> lineOver(Finder row, Finder before) async {
        final from = tester.getCenter(before).dy, to = tester.getCenter(row).dy;
        final colors = await test.colorsDown(tester, 110, from, to);
        return colors
            .where((color) => color != colors.first && color != colors.last)
            .length;
      }

      final usual = await lineOver(find.text('Row 2'), find.text('Row 1'));
      expect(usual, rowsAreLines ? 0 : greaterThan(0));
      expect(
        await lineOver(find.text('Total'), find.text('Row 2')),
        allOf(greaterThan(0), lessThanOrEqualTo(math.max(usual, totalsRule))),
        reason: 'The one above the totals lies over that of the last row.',
      );
    }, variant: onMac);

    testWidgets('has a line over the totals where a row is cut off', (
      tester,
    ) async {
      final [name, hours, billed] = _columns(hasTotal: true, isPinned: true);
      await test.show(
        tester,
        RawDataGridController(
          rows: _rows(1000),
          // "Total" reaches across the second one, which has no sum.
          columns: [name, billed, hours],
        ),
      );
      await tester.pumpAndSettle();
      final total = tester.getCenter(find.text('Total')).dy;
      final row =
          tester.getCenter(find.text('Row 2')).dy -
          tester.getCenter(find.text('Row 1')).dy;
      // Beside the names, in the pinned column.
      final colors = await test.colorsDown(
        tester,
        110,
        total - row * .7,
        total,
      );
      expect(
        colors.where((color) => color != colors.first && color != colors.last),
        isNotEmpty,
      );
    }, variant: onMac);

    testWidgets('closes and opens a group with a press anywhere on its line', (
      tester,
    ) async {
      await test.show(
        tester,
        RawDataGridController(
          rows: const [
            DataGridTestRow('Map', 4, client: 'Museum'),
            DataGridTestRow('Menu', 3, client: 'Nord'),
          ],
          groupBy: const ['client'],
          columns: _columns(client: true),
        ),
      );
      final name = find.text('Museum').first;
      expect(find.text('Map'), findsOneWidget);
      await tester.tap(name, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Map'), findsNothing);
      expect(find.text('Menu'), findsOneWidget);
      final at = tester.getRect(name);
      await tester.tapAt(
        Offset(at.left - 14, at.center.dy),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Map'), findsOneWidget);
    }, variant: onMac);

    for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets(
        'has the rows of a tree further in, and room for a press before their names',
        (tester) async {
          await test.show(
            tester,
            RawDataGridController.tree(
              roots: const [
                DataGridTestRow(
                  'Museum',
                  9,
                  parts: [
                    DataGridTestRow(
                      'Maps',
                      9,
                      parts: [DataGridTestRow('Print', 9)],
                    ),
                  ],
                ),
                DataGridTestRow('Nord', 3),
              ],
              childrenOf: (row) => row.parts,
              columns: _columns(),
            ),
          );
          final name = tester.getRect(find.text('Museum'));
          expect(tester.getTopLeft(find.text('Nord')).dx, name.left);
          final isPhone = platform == TargetPlatform.iOS;
          if (isPhone) {
            expect(
              name.left,
              greaterThanOrEqualTo(40),
              reason: 'A finger needs 40 pixels.',
            );
          }
          for (final x
              in isPhone ? [name.left - 38, name.left - 2] : [name.left - 14]) {
            final isOpen = find.text('Maps').evaluate().isNotEmpty;
            await tester.tapAt(
              Offset(x, name.center.dy),
              kind: isPhone ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
            );
            await tester.pumpAndSettle();
            expect(
              find.text('Maps'),
              isOpen ? findsNothing : findsOneWidget,
              reason: '$x',
            );
          }
          if (!isPhone) {
            expect(
              tester.getTopLeft(find.text('Maps')).dx,
              greaterThanOrEqualTo(name.left + 8),
            );
            expect(find.text('Print'), findsNothing);
          }
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }
  });
}

class _Grid {
  _Grid(this.app, this.grid);

  final Widget Function(Widget home) app;
  final DataGridTestBuilder grid;

  /// What people have arranged and changed in the grid that is shown.
  RawTableLayout layout = const RawTableLayout();
  final calls = <List<RawDataGridChange<DataGridTestRow>>>[];

  final _controllers = <RawDataGridController<DataGridTestRow>>{};
  final _picture = GlobalKey();

  /// The colours from [top] to [bottom] at [x].
  Future<List<int>> colorsDown(
    WidgetTester tester,
    double x,
    double top,
    double bottom,
  ) async {
    final box =
        _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await box.toImage();
      final pixels = (await image.toByteData())!;
      image.dispose();
      return [
        for (var y = top.round(); y < bottom; y++)
          pixels.getUint32((y * 600 + x.round()) * 4),
      ];
    }))!;
  }

  Future<void> show(
    WidgetTester tester,
    RawDataGridController<DataGridTestRow> controller, {
    bool canChange = false,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) {
    layout = const RawTableLayout();
    calls.clear();
    tester.view
      ..physicalSize = debugDefaultTargetPlatformOverride == TargetPlatform.iOS
          ? const Size(400, 820)
          : const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (_controllers.add(controller)) {
      addTearDown(() {
        _controllers.remove(controller);
        controller.dispose();
      });
    }
    return tester.pumpWidget(
      app(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topLeft,
                child: RepaintBoundary(
                  key: _picture,
                  child: SizedBox(
                    width: 600,
                    height: 400,
                    child: StatefulBuilder(
                      builder: (context, setState) => grid(
                        controller,
                        layout,
                        (now) => setState(() => layout = now),
                        !canChange
                            ? null
                            : (changes) {
                                calls.add(changes);
                                final now = {
                                  for (final change in changes)
                                    change.before: change.after,
                                };
                                controller.rows = [
                                  for (final row in controller.rows)
                                    now[row] ?? row,
                                ];
                              },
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
}

List<DataGridTestRow> _rows(int count) => [
  for (var i = 0; i < count; i++)
    DataGridTestRow('Row $i', i + .5, isBilled: i.isEven),
];

List<RawDataGridColumn<DataGridTestRow>> _columns({
  bool canChange = false,
  bool client = false,
  bool hasTotal = false,
  bool isPinned = false,
}) => [
  RawDataGridColumn.text(
    id: 'name',
    label: 'Name',
    width: 140,
    pinned: isPinned ? RawDataGridPin.start : null,
    hideable: false,
    valueOf: (row) => row.name,
    withValue: canChange
        ? (row, name) =>
              DataGridTestRow(name, row.hours, isBilled: row.isBilled)
        : null,
  ),
  RawDataGridColumn.number(
    id: 'hours',
    label: 'Hours',
    width: 100,
    hasTotal: hasTotal,
    valueOf: (row) => row.hours,
    withValue: canChange
        ? (row, hours) => row._with(hours: (hours ?? 0).toDouble())
        : null,
  ),
  RawDataGridColumn.yesNo(
    id: 'billed',
    label: 'Billed',
    width: 100,
    valueOf: (row) => row.isBilled,
    withValue: canChange
        ? (row, isBilled) => row._with(isBilled: isBilled)
        : null,
  ),
  if (client)
    RawDataGridColumn.text(
      id: 'client',
      label: 'Client',
      width: 80,
      valueOf: (row) => row.client,
    ),
];

RawDataGridController<DataGridTestRow> _grid(
  int count, {
  bool canChange = false,
}) => RawDataGridController(
  rows: _rows(count),
  rowKey: canChange ? (row) => row.name : null,
  filter: (row, query) => row.name.contains(query),
  columns: _columns(canChange: canChange),
);

// The rows of a server that takes 400 milliseconds.
RawDataGridController<DataGridTestRow> _lazy(
  int count, {
  required ValueGetter<bool> fails,
}) => RawDataGridController.lazy(
  rowKey: (row) => row.name,
  load: (request) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (fails()) throw Exception('502');
    return RawDataGridResponse(
      rows: [
        for (var i = request.first; i < request.first + request.count; i++)
          DataGridTestRow('Row $i', i + .5, isBilled: i.isEven),
      ],
      rowCount: count,
    );
  },
  columns: _columns(),
);

// What ui_core says, which some systems write in lower case. The rows' own words they leave alone.
Finder _said(String words, {bool isWhole = true}) => find.textContaining(
  RegExp(
    isWhole ? '^${RegExp.escape(words)}\$' : RegExp.escape(words),
    caseSensitive: false,
  ),
);

// Some systems write their headings in capitals.
Finder _heading(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Text && widget.data?.toLowerCase() == label.toLowerCase(),
  description: 'the heading "$label"',
);

Future<void> _press(WidgetTester tester, String text) async {
  await tester.tapAt(
    tester.getCenter(find.text(text)),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump();
}

// Right-clicks on the cell with [text] and presses [item] in the menu.
Future<void> _choose(WidgetTester tester, String text, String item) async {
  await tester.tapAt(
    tester.getCenter(find.text(text)),
    buttons: kSecondaryButton,
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
  await tester.tap(_said(item));
  await tester.pumpAndSettle();
}

void _clipboard(
  WidgetTester tester, {
  required ValueChanged<String> write,
  ValueGetter<String?>? read,
}) {
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      write((call.arguments as Map)['text'] as String);
    }
    return call.method == 'Clipboard.getData' ? {'text': read?.call()} : null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

// All that a screen reader says on the page.
List<String> _saidOn(WidgetTester tester) {
  final said = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    said.add(
      [
        data.label,
        data.value,
        data.hint,
      ].where((words) => words.isNotEmpty).join(', '),
    );
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return said;
}
