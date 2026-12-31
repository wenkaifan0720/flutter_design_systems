import 'package:terminal_ui/terminal_ui.dart';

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
        RadioGroup<String>(
          groupValue: delivery,
          onChanged: (value) => setState(() => delivery = value!),
          child: RawRadioGroupTraversal<String>(
            child: TermFieldset(
              labelText: 'Delivery method',
              children: [
                for (final name in const ['Pickup', 'Courier'])
                  TermRadio<String>(value: name, label: Text(name)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Delivery: $delivery'),
      ],
    ),
  );
}
