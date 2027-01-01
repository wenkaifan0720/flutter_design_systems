import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetTone extends StatefulWidget {
  const SetTone({super.key});

  @override
  State<SetTone> createState() => _SetToneState();
}

class _SetToneState extends State<SetTone> {
  final levels = {'Bass': 4.0, 'Middle': 0.0, 'Treble': -2.0};

  String decibels(double value) => '${value > 0 ? '+' : ''}${value.round()} dB';

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      for (final MapEntry(key: band, value: level) in levels.entries)
        SizedBox(
          width: 64,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              SizedBox(
                height: 160,
                child: GlassSlider(
                  axis: Axis.vertical,
                  value: level,
                  min: -12,
                  max: 12,
                  step: 1,
                  ticks: const [
                    GlassSliderTick(-12),
                    GlassSliderTick(0),
                    GlassSliderTick(12),
                  ],
                  neutralValue: 0,
                  semanticLabel: band,
                  semanticFormatterCallback: decibels,
                  onChanged: (next) => setState(() => levels[band] = next),
                ),
              ),
              Text(band),
              Text(decibels(level)),
            ],
          ),
        ),
    ],
  );
}
