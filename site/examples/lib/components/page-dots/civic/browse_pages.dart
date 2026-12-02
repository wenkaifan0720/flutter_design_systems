import 'package:civic_ui/civic_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  static const pages = ['Cover', 'Notes', 'Credits'];
  int page = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Text(pages[page], style: context.civicText.headingM),
      CivicPageDots(
        pageCount: pages.length,
        selectedIndex: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
