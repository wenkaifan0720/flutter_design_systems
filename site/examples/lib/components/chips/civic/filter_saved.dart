import 'package:civic_ui/civic_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicChip(
        label: Text('Saved'),
        selected: saved,
        onSelected: (on) => setState(() => saved = on),
      ),
      Text(saved ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
