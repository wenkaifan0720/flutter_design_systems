// An area and a bar chart take a style, as a line chart does.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  const style = ComicStyle(
    backgroundColor: WidgetStatePropertyAll(Color(0xFF2C5C8C)),
  );
  const series = [
    ComicChartSeries('Copies', [4, 7, 5]),
  ];
  const labels = ['May', 'June', 'July'];
  for (final chart in const [
    ComicLineChart(
      semanticLabel: 'Copies sold',
      series: series,
      labels: labels,
      style: style,
    ),
    ComicAreaChart(
      semanticLabel: 'Copies sold',
      series: series,
      labels: labels,
      style: style,
    ),
    ComicBarChart(
      semanticLabel: 'Copies sold',
      series: series,
      labels: labels,
      style: style,
    ),
  ]) {
    testWidgets('${chart.runtimeType} has its style', (tester) async {
      await tester.pumpWidget(
        ComicApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 360, child: chart),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<ComicChart>(find.byType(ComicChart)).style, style);
    });
  }
}
