import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => AuroraDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatFigure(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}
