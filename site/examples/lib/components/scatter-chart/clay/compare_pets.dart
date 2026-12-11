import 'package:clay_ui/clay_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const ClayScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        ClayChartSeries(
          label: 'Cats',
          points: [
            ClayChartPoint(1.2, 3.6),
            ClayChartPoint(2.6, 4.4),
            ClayChartPoint(4.1, 4.9),
            ClayChartPoint(6.5, 5.2),
            ClayChartPoint(9, 4.6),
          ],
        ),
        ClayChartSeries(
          label: 'Dogs',
          points: [
            ClayChartPoint(0.8, 8.5),
            ClayChartPoint(2, 21),
            ClayChartPoint(3.5, 18.4),
            ClayChartPoint(5.2, 27.3),
            ClayChartPoint(7.8, 24.1),
            ClayChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
