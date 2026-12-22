import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  GlassChartSeries(
    label: 'Cats',
    x: [1, 2, 4, 6, 9, 12],
    values: [3.2, 4.1, 4.6, 5.0, 4.4, 3.9],
  ),
  GlassChartSeries(
    label: 'Dogs',
    x: [1, 3, 5, 7, 10, 13],
    values: [9, 22, 28, 25, 30, 18],
  ),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480, maxHeight: 240),
    child: GlassScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
