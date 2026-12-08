import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalDescriptionList(
            properties: [
              MinimalProperty(
                icon: Icon(LucideIcons.mapPin),
                label: 'Room',
                value: second ? 'Loft' : 'Hall',
              ),
              MinimalProperty(
                icon: Icon(LucideIcons.calendar),
                label: 'Day',
                value: second ? 'Friday' : 'Monday',
              ),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
