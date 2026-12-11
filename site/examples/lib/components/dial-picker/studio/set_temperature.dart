import 'package:studio_ui/studio_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      StudioKnob(
        // The knob turns through 0 to 1: 10 to 30 °C in half degrees.
        value: (celsius - 10) / 20,
        divisions: 40,
        semanticLabel: 'Thermostat',
        semanticFormatter: (turn) =>
            '${(10 + turn * 20).toStringAsFixed(1)} °C',
        onChanged: (turn) => setState(() => celsius = 10 + turn * 20),
      ),
      Text('Thermostat ${celsius.toStringAsFixed(1)} °C'),
    ],
  );
}
