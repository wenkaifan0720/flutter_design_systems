import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchDescriptionList(
            entries: [
              SketchDescription('Room', second ? 'Loft' : 'Hall'),
              SketchDescription('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          SketchButton(onPressed: () => setState(() => second = !second), child: Text(second ? 'First booking' : 'Second booking'),),
        ],
      ),
    ),
  );
}
