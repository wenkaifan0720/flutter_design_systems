import 'package:pixel_art_ui/pixel_art_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  PixelScatterSeries('Cats', [
    (1, 3.2),
    (2, 4.1),
    (4, 4.6),
    (6, 5.0),
    (9, 4.4),
    (12, 3.9),
  ]),
  PixelScatterSeries('Dogs', [
    (1, 9),
    (3, 22),
    (5, 28),
    (7, 25),
    (10, 30),
    (13, 18),
  ]),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const PixelScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      valueFormat: PixelChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
