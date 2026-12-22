import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassDescriptionList(
                items: [
                  GlassDescription(
                    term: const Text('Room'),
                    detail: Text(second ? 'Loft' : 'Hall'),
                  ),
                  GlassDescription(
                    term: const Text('Day'),
                    detail: Text(second ? 'Friday' : 'Monday'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: GlassButton(
                  onPressed: () => setState(() => second = !second),
                  child: Text(second ? 'First booking' : 'Second booking'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
