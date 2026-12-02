import 'package:civic_ui/civic_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'Plan A'),
              CivicSegment(value: true, label: 'Plan B'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicPieChart(
            size: 160,
            title: Text('Budget, ${alternate ? 'Plan B' : 'Plan A'}'),
            slices: [
              CivicPieSlice('Supplies', alternate ? 40 : 50),
              CivicPieSlice('Travel', alternate ? 40 : 30),
              const CivicPieSlice('Fees', 20),
            ],
          ),
        ],
      ),
    ),
  );
}
