import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FoldSection extends StatefulWidget {
  const FoldSection({super.key});

  @override
  State<FoldSection> createState() => _FoldSectionState();
}

class _FoldSectionState extends State<FoldSection> {
  static const albums = {
    'Trips': ['Lisbon', 'Alps'],
    'Family': ['Birthdays', 'Garden'],
  };
  final shut = {'Family'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 330,
      child: GlassList(
        children: [
          for (final MapEntry(key: group, value: names) in albums.entries)
            GlassListSection(
              header: Text(group),
              expanded: !shut.contains(group),
              onExpansionChanged: (open) =>
                  setState(() => open ? shut.remove(group) : shut.add(group)),
              children: [
                for (final name in names) GlassListRow(title: Text(name)),
              ],
            ),
        ],
      ),
    ),
  );
}
