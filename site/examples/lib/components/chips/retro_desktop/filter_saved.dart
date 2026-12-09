import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopChip(
          Text('Saved'),
          selected: savedOnly,
          onPressed: () => setState(() => savedOnly = !savedOnly),
        ),
        const SizedBox(height: 12),
        Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
      ],
    ),
  );
}
