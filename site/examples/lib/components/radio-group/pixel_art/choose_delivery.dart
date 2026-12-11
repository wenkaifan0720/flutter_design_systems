import 'package:pixel_art_ui/pixel_art_ui.dart';

class ChooseDelivery extends StatefulWidget {
  const ChooseDelivery({super.key});

  @override
  State<ChooseDelivery> createState() => _ChooseDeliveryState();
}

class _ChooseDeliveryState extends State<ChooseDelivery> {
  String delivery = 'Pickup';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The field's label names the group.
        PixelField(
          labelText: 'Delivery method',
          child: PixelRadioGroup<String>(
            options: const ['Pickup', 'Courier'],
            groupValue: delivery,
            labelOf: (name) => name,
            onChanged: (value) => setState(() => delivery = value),
          ),
        ),
        const PixelGapY(6),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
