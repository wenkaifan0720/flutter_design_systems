import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FindTree extends StatefulWidget {
  const FindTree({super.key});

  @override
  State<FindTree> createState() => _FindTreeState();
}

class _FindTreeState extends State<FindTree> {
  static const trees = [
    'Alder',
    'Ash',
    'Beech',
    'Birch',
    'Cedar',
    'Elm',
    'Hazel',
    'Larch',
    'Lime',
    'Maple',
    'Oak',
    'Pine',
    'Rowan',
    'Spruce',
    'Willow',
    'Yew',
  ];
  String words = '';

  @override
  Widget build(BuildContext context) {
    final found = [
      for (final tree in trees)
        if (tree.toLowerCase().contains(words.trim().toLowerCase())) tree,
    ];
    // As on a phone. With a Mac's sizes the search stands beside the title.
    return GlassDeviceScope(
      device: GlassDevice.mobile,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SizedBox(
          height: 380,
          child: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const Text('Trees'),
              large: true,
              search: GlassToolbarSearch(
                onChanged: (next) => setState(() => words = next),
              ),
              searchStays: true,
            ),
            builder: (context, top) => GlassList(
              padding: EdgeInsets.only(top: top, bottom: 20),
              children: [
                if (found.isEmpty)
                  GlassEmptyState.search(text: words)
                else
                  GlassListSection(
                    children: [
                      for (final tree in found) GlassListRow(title: Text(tree)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
