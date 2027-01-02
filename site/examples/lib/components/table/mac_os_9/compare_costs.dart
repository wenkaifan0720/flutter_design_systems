import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 260),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MacOs9Table<(String, int)>(
            semanticLabel: 'Costs',
            columns: [
              MacOs9TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 140,
              ),
              MacOs9TableColumn(
                label: 'Cost',
                textOf: (item) => '£${doubleOrder ? item.$2 * 2 : item.$2}',
                numeric: true,
              ),
            ],
            rows: const [('Paper', 4), ('Ink', 7)],
            selected: const {},
            // Its rows are only to read.
            onSelected: null,
          ),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
