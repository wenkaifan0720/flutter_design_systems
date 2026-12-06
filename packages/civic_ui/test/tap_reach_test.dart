// The page dots, a table's sortable names and the file upload take a tap
// wherever a screen reader outlines them, and over the floor.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/guidelines.dart';

class _Parts extends StatelessWidget {
  const _Parts({required this.permits, required this.onChoose});

  final RawDataTableController<(String, int)> permits;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) => CivicScaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(CivicSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CivicSpacing.s24,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CivicPageDots(
              pageCount: 5,
              selectedIndex: 1,
              onPageChanged: (_) {},
            ),
          ),
          CivicTable<(String, int)>(
            caption: const Text('Your permits'),
            controller: permits,
            cellBuilder: (context, row, column) =>
                Text(column.id == 'car' ? row.$1 : '${row.$2}'),
          ),
          CivicFileUpload(
            labelText: 'Upload proof of your address',
            chooseLabel: 'Choose file',
            emptyLabel: 'No file chosen',
            onChoose: onChoose,
          ),
          CivicFileUpload(
            labelText: 'Upload proof of address',
            chooseLabel: 'Choose file',
            emptyLabel: 'No file chosen',
            errorText: 'Select a file',
            onChoose: onChoose,
          ),
        ],
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  double width, {
  TextDirection direction = TextDirection.ltr,
  VoidCallback? onChoose,
}) async {
  tester.view
    ..physicalSize = Size(width, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final permits = RawDataTableController<(String, int)>(
    rows: const [('CU57 ABC', 12), ('LB19 XYZ', 40)],
    columns: [
      RawDataColumn(id: 'car', label: 'Vehicle', sortKey: (row) => row.$1),
      RawDataColumn(
        id: 'days',
        label: 'Zone',
        numeric: true,
        sortKey: (row) => row.$2,
      ),
    ],
  );
  addTearDown(permits.dispose);
  await tester.pumpWidget(
    CivicApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: _Parts(permits: permits, onChoose: onChoose ?? () {}),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(civicLoadFonts);

  for (final (width, direction) in [
    (390.0, TextDirection.ltr),
    (390.0, TextDirection.rtl),
    (1440.0, TextDirection.ltr),
  ]) {
    testWidgets('at $width, ${direction.name}, a tap reaches what a screen '
        'reader outlines', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, width, direction: direction);
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(cursorGuideline));
      semantics.dispose();
    });
  }

  testWidgets('a press on "No file chosen" chooses a file', (tester) async {
    var chosen = 0;
    await _pump(tester, 390, onChoose: () => chosen++);
    await tester.tap(find.text('No file chosen').first);
    await tester.pump();
    expect(chosen, 1);
    await tester.tap(find.text('Choose file').first);
    await tester.pump();
    expect(chosen, 2);
  });

  testWidgets("a page mark is a finger's 40 wide on a phone", (tester) async {
    await _pump(tester, 390);
    final marks = find.descendant(
      of: find.byType(CivicPageDots),
      matching: find.byType(RawTapTargetPadding),
    );
    expect(marks, findsNWidgets(5));
    for (final mark in marks.evaluate()) {
      expect(
        tester.getSize(find.byWidget(mark.widget)).width,
        greaterThanOrEqualTo(40),
      );
    }
  });

  for (final direction in TextDirection.values) {
    testWidgets('on a 320 phone at text ×2, ${direction.name}, 5 or 12 page '
        'marks fit: the words go below them, the marks take more lines', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final count in [5, 12]) {
        await tester.pumpWidget(
          CivicApp(
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: 2,
              maxScaleFactor: 2,
              child: Directionality(textDirection: direction, child: child!),
            ),
            home: CivicScaffold(
              body: Padding(
                padding: const EdgeInsets.all(CivicSpacing.s20),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: CivicPageDots(
                    key: ValueKey(count),
                    pageCount: count,
                    selectedIndex: 1,
                    onPageChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$count pages');
        final dots = tester.getRect(find.byType(CivicPageDots));
        expect(dots.right, lessThanOrEqualTo(300), reason: '$count pages');
        expect(dots.left, greaterThanOrEqualTo(20), reason: '$count pages');
        final words = tester.getRect(find.text('2 of $count'));
        final marks = tester.getRect(find.byType(RawTapTargetPadding).last);
        expect(words.top, greaterThanOrEqualTo(marks.bottom - 0.5));
      }
    });
  }
}
