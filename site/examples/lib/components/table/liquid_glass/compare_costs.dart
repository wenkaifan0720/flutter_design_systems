import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 140,
          child: GlassTable(
            columns: const [
              GlassTableColumn(label: Text('Item')),
              GlassTableColumn(label: Text('Cost')),
            ],
            rows: [
              GlassTableRow(
                cells: [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              ),
              GlassTableRow(
                cells: [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () => setState(() => doubleOrder = !doubleOrder),
          child: Text(doubleOrder ? 'One order' : 'Two orders'),
        ),
      ],
    ),
  );
}
