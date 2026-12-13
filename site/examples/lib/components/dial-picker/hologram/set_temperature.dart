import 'package:hologram_ui/hologram_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      HologramDialPicker(
        value: _degrees,
        min: 10,
        max: 30,
        step: 0.5,
        semanticLabel: 'Living room',
        format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
        onChanged: (degrees) => setState(() => _degrees = degrees),
      ),
      const Text('Living room'),
    ],
  );
}
