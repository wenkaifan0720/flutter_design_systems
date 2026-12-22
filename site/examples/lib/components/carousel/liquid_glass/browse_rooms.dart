import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});

  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  static const colours = [
    Color(0xFF8E9AAF),
    Color(0xFFCBC0D3),
    Color(0xFFDEE2FF),
  ];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = RawCarouselController();

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        GlassCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          itemSize: const Size(260, 120),
          itemCount: rooms.length,
          itemBuilder: (context, i) => ColoredBox(color: colours[i]),
          titleBuilder: (context, i) => Text(rooms[i]),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => GlassButton(
            onPressed: pages.page == 0 ? null : () => pages.animateToPage(0),
            child: Text('Back to the ${rooms.first}'),
          ),
        ),
      ],
    ),
  );
}
