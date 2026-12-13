import 'package:hologram_ui/hologram_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: HologramScatterChart(
      semanticLabel: 'Age and weight',
      valueFormat: const HologramChartValueFormat(suffix: ' kg'),
      formatX: (years) => '${years.toStringAsFixed(1)} years',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: const [
        HologramScatterSeries('Cats', [
          (1.2, 3.6),
          (2.6, 4.4),
          (4.1, 4.9),
          (6.5, 5.2),
          (9, 4.6),
        ]),
        HologramScatterSeries('Dogs', [
          (0.8, 8.5),
          (2, 21),
          (3.5, 18.4),
          (5.2, 27.3),
          (7.8, 24.1),
          (10.5, 19.6),
        ]),
      ],
    ),
  );
}
