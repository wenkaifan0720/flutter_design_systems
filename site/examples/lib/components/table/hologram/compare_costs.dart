import 'package:hologram_ui/hologram_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramTable(
            semanticLabel: 'Costs',
            columns: const [
              HologramTableColumn('Item'),
              HologramTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
