import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

class BrowseRooms extends StatefulWidget {
  const BrowseRooms({super.key});
  @override
  State<BrowseRooms> createState() => _BrowseRoomsState();
}

class _BrowseRoomsState extends State<BrowseRooms> {
  static const rooms = ['Hall', 'Studio', 'Loft'];
  // The app's own pager: it turns the carousel, and its page follows a swipe.
  final pages = RawCarouselController();

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CivicCarousel(
          controller: pages,
          semanticLabel: 'Rooms',
          height: 140,
          itemCount: rooms.length,
          itemBuilder: (context, index) => ColoredBox(
            color: context.civicTheme.surface,
            child: Center(
              child: Text(rooms[index], style: context.civicText.headingM),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: pages,
          builder: (context, _) => Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Text(
                'Room ${pages.page + 1} of ${rooms.length}: ${rooms[pages.page]}',
              ),
              CivicButton.secondary(
                expand: false,
                onPressed: pages.page == 0
                    ? null
                    : () => pages.animateToPage(0),
                child: Text('Back to the ${rooms.first}'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
