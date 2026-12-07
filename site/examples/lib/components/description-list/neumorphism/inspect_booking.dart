import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicDescriptionList([
            NeumorphicDescription(
              term: Text('Room'),
              details: Text(second ? 'Loft' : 'Hall'),
            ),
            NeumorphicDescription(
              term: Text('Day'),
              details: Text(second ? 'Friday' : 'Monday'),
            ),
          ]),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
