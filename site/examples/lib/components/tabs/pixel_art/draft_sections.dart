import 'package:pixel_art_ui/pixel_art_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelTabBar(
        tabs: const [
          PixelTab(label: Text('Overview')),
          PixelTab(label: Text('Activity')),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const PixelGapY(8),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
