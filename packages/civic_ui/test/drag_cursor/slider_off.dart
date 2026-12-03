// The docs site's slider example for Civic, turned off (no onChanged).
// ignore_for_file: unused_element, unused_field, prefer_final_fields
import 'package:civic_ui/civic_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});
  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 50;

  @override
  Widget build(BuildContext context) => CivicSlider(
    labelText: 'Volume',
    value: volume,
    max: 100,
    divisions: 20,
    valueLabel: (v) => 'Volume ${v.round()}%',
    onChanged: null,
  );
}
