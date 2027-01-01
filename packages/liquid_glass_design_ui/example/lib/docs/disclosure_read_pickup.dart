import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          const GlassListSection(
            children: [
              GlassDisclosure(
                title: Text('Pickup instructions'),
                children: [
                  GlassListRow(
                    title: Text('Collect your parcel at the front desk.'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
