// The list "On this page", as every design system has it.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart' show TermMenuRow;
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() {
  testContents(
    app: (home) => TermApp(home: home),
    contents: (page) => TermContents(child: page),
    heading: (title) => TermSectionHeader(title: Text(title)),
    pagePadding: const TermGrid().cellWidth,
    widthStep: const TermGrid().cellWidth,
  );

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('the mark is whole cells wide at $scale text', (tester) async {
      tester.view
        ..physicalSize = const Size(1600, 900)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        const TermApp(
          home: TermContents(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TermSectionHeader(title: Text('Install')),
                  SizedBox(height: 2000),
                  TermSectionHeader(title: Text('Print')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = find.byType(TermMenuRow).first;
      final cells =
          tester.getSize(row).width / tester.element(row).termGrid.cellWidth;
      expect(cells, moreOrLessEquals(cells.roundToDouble(), epsilon: .001));
    });
  }
}
