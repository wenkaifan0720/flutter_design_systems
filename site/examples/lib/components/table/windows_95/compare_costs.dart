import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95Table<(String, int)>(
            semanticLabel: 'Costs',
            columns: [
              Win95TableColumn(
                label: 'Item',
                textOf: (item) => item.$1,
                width: 140,
              ),
              Win95TableColumn(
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
          Win95Button(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
