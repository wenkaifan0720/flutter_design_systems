import 'package:minimal_ui/minimal_ui.dart';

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
      children: [
        MinimalRadioGroup<String>(
          semanticLabel: 'Delivery method',
          value: delivery,
          options: const [
            MinimalRadioOption(value: 'Pickup', label: Text('Pickup')),
            MinimalRadioOption(value: 'Courier', label: Text('Courier')),
          ],
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
