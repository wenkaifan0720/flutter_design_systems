// A month that a date field opens has its whole edge, also where the theme's
// cards are held by their corners alone.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const edge = Color(0xFF00FF7F);
  final theme = CyberdeckThemeData.dark();
  for (final width in [320.0, 220.0]) {
    testWidgets('under a field $width wide', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CyberdeckApp(
          theme: theme.copyWith(
            cardStyle: CyberdeckStyle(
              side: const WidgetStatePropertyAll(BorderSide(color: edge)),
              shape: WidgetStatePropertyAll(
                CyberdeckCutBorder.from(
                  theme.shapeScheme.corners.border(RawCorner.large),
                  line: CyberdeckLineStyle.brackets,
                ),
              ),
            ),
          ),
          home: Align(
            alignment: const Alignment(-0.8, -0.8),
            child: SizedBox(
              width: width,
              child: CyberdeckDatePicker(
                labelText: 'Due date',
                value: DateTime(2026, 11, 20),
                firstDate: DateTime(2026),
                lastDate: DateTime(2027),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.textContaining('2026').first);
      await tester.pumpAndSettle();
      final month = find.byType(CyberdeckCalendar);
      expect(tester.getSize(month).width, width > 312 ? width : 312);
      expect(
        tester.widget<CyberdeckCalendar>(month).style?.shape?.resolve({}),
        isA<CyberdeckCutBorder>().having(
          (border) => border.line,
          'line',
          theme.lineStyle,
        ),
      );
    });
  }

  for (final theme in [CyberdeckThemeData.light(), CyberdeckThemeData.dark()]) {
    testWidgets(
      'it is raised as a menu is, in ${theme.colors.brightness.name}',
      (tester) async {
        tester.view
          ..physicalSize = const Size(402, 874)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        ShapeDecoration panelOf(Finder month) =>
            tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: month,
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as ShapeDecoration;
        BorderSide sideOf(ShapeDecoration panel) =>
            (panel.shape as OutlinedBorder).side;
        await tester.pumpWidget(
          CyberdeckApp(
            theme: theme,
            home: Column(
              children: [
                CyberdeckDatePicker(
                  value: DateTime(2026, 11, 20),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                  onChanged: (_) {},
                ),
                CyberdeckCalendar(
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        );
        final colors = theme.colors;
        final onPage = panelOf(find.byType(CyberdeckCalendar));
        expect(onPage.color, colors.surface);
        expect(sideOf(onPage).color, colors.edge);
        await tester.tap(find.byType(CyberdeckDatePicker));
        await tester.pumpAndSettle();
        expect(find.byType(CyberdeckCalendar), findsNWidgets(2));
        final opened = panelOf(
          find.descendant(
            of: find.byType(CyberdeckDatePicker),
            matching: find.byType(CyberdeckCalendar),
          ),
        );
        expect(opened.color, colors.raised);
        expect(sideOf(opened).color, colors.fillEdge);
        expect(sideOf(opened).width, theme.stroke * 1.5);
      },
    );
  }
}
