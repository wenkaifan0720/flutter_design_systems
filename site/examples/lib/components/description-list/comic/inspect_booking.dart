import 'package:comic_ui/comic_ui.dart';

class InspectBooking extends StatefulWidget {
  const InspectBooking({super.key});
  @override
  State<InspectBooking> createState() => _InspectBookingState();
}

class _InspectBookingState extends State<InspectBooking> {
  bool second = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ComicDescriptionList(
            entries: [
              ComicDescriptionItem(
                Text('Room'),
                Text(second ? 'Loft' : 'Hall'),
              ),
              ComicDescriptionItem(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
