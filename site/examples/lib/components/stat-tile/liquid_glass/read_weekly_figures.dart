import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// Three tiles on one baseline: a row lines the figures up even where a name wraps.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 16,
      children: [
        Expanded(
          child: GlassStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: RawStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: GlassStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: RawStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: GlassStat(
            label: 'Focus time',
            value: '15h 45m',
            footnote: 'this week',
          ),
        ),
      ],
    ),
  );
}
