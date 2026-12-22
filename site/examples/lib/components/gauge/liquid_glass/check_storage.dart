import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100.
  double used = 72;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        GlassGauge(
          value: used,
          max: 100,
          style: GlassGaugeStyle.linearCapacity,
          label: const Text('Storage'),
          valueLabel: Text('${used.round()} GB of 100 GB'),
          minLabel: const Text('0'),
          maxLabel: const Text('100'),
        ),
        GlassButton(
          onPressed: used > 20 ? () => setState(() => used -= 20) : null,
          child: const Text('Free 20 GB'),
        ),
      ],
    ),
  );
}
