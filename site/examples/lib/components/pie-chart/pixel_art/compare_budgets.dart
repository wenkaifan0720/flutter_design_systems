import 'package:pixel_art_ui/pixel_art_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});

  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  String get period => alternate ? 'Plan B' : 'Plan A';

  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · budget by category'),
          const PixelGapY(6),
          PixelDonutChart(
            size: 84,
            slices: [
              PixelChartSlice('Supplies', amounts[0]),
              PixelChartSlice('Travel', amounts[1]),
              PixelChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
