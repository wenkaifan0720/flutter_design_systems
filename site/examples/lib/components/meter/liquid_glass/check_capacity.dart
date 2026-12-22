import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});

  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassMeter(
          value: people.toDouble(),
          max: 8,
          warningValue: 6,
          criticalValue: 8,
          label: const Text('Room capacity'),
          valueLabel: Text('$people of 8 places'),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}
