import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const Fluent2Scatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        RawChartSeries(
          label: 'Cats',
          points: [
            RawChartPoint(1.2, 3.6),
            RawChartPoint(2.6, 4.4),
            RawChartPoint(4.1, 4.9),
            RawChartPoint(6.5, 5.2),
            RawChartPoint(9, 4.6),
          ],
        ),
        RawChartSeries(
          label: 'Dogs',
          points: [
            RawChartPoint(0.8, 8.5),
            RawChartPoint(2, 21),
            RawChartPoint(3.5, 18.4),
            RawChartPoint(5.2, 27.3),
            RawChartPoint(7.8, 24.1),
            RawChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
