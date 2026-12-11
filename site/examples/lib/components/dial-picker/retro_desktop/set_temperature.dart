import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopDialPicker(
      value: celsius,
      min: 10,
      max: 30,
      step: .5,
      label: 'Thermostat',
      valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
      onChanged: (next) => setState(() => celsius = next),
    ),
  );
}
