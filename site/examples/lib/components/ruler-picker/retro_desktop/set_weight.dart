import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kilograms = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: RetroDesktopSurface(
      child: RetroDesktopRulerPicker(
        value: kilograms,
        min: 30,
        max: 150,
        label: 'Weight',
        valueFormat: const RawChartValueFormat(suffix: ' kg'),
        onChanged: (next) => setState(() => kilograms = next),
      ),
    ),
  );
}
