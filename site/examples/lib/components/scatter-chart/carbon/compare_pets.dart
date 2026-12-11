import 'package:carbon_ui/carbon_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const CarbonScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        CarbonChartSeries(
          label: 'Cats',
          points: [
            CarbonChartPoint(1.2, 3.6),
            CarbonChartPoint(2.6, 4.4),
            CarbonChartPoint(4.1, 4.9),
            CarbonChartPoint(6.5, 5.2),
            CarbonChartPoint(9, 4.6),
          ],
        ),
        CarbonChartSeries(
          label: 'Dogs',
          points: [
            CarbonChartPoint(0.8, 8.5),
            CarbonChartPoint(2, 21),
            CarbonChartPoint(3.5, 18.4),
            CarbonChartPoint(5.2, 27.3),
            CarbonChartPoint(7.8, 24.1),
            CarbonChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
