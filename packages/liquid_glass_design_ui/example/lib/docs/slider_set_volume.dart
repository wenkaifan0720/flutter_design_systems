import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});

  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 40;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSlider(
          value: volume,
          max: 100,
          step: 5,
          ticks: const [
            GlassSliderTick(0),
            GlassSliderTick(25),
            GlassSliderTick(50),
            GlassSliderTick(75),
            GlassSliderTick(100),
          ],
          semanticLabel: 'Volume',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
