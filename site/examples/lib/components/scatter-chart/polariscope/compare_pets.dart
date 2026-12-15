import 'package:polariscope_ui/polariscope_ui.dart';

// Age in years against weight in kilograms.
const _pets = {
  'Cats': [(1, 3.2), (2, 4.1), (4, 4.6), (6, 5.0), (9, 4.4), (12, 3.9)],
  'Dogs': [(1, 9.0), (3, 22.0), (5, 28.0), (7, 25.0), (10, 30.0), (13, 18.0)],
};

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: PolariscopeScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          PolariscopeChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                PolariscopeChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      formatY: (kg) => '${kg.toStringAsFixed(1)} kg',
    ),
  );
}
