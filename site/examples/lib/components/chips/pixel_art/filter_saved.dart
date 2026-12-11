import 'package:pixel_art_ui/pixel_art_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});

  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelChip(
        label: const Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const PixelGapY(6),
      PixelText(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
