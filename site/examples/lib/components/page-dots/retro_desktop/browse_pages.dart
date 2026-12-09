import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titles[page]),
        const SizedBox(height: 12),
        RetroDesktopPageDots(
          count: titles.length,
          selectedIndex: page,
          semanticLabel: 'Guide pages',
          onChanged: (next) => setState(() => page = next),
        ),
      ],
    ),
  );
}
