import 'package:hologram_ui/hologram_ui.dart';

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
        // The group already says its name.
        ExcludeSemantics(
          child: Text(
            'Delivery method',
            style: HologramTheme.of(context).textTheme.label,
          ),
        ),
        const SizedBox(height: 8),
        HologramRadioGroup<String>(
          semanticLabel: 'Delivery method',
          options: const [
            HologramRadioOption(value: 'Pickup', label: 'Pickup'),
            HologramRadioOption(value: 'Courier', label: 'Courier'),
          ],
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
