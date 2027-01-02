import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9ScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          MacOs9ChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                MacOs9ChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const MacOs9ChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}
