import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopWindow(
      title: const Text('Sound'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSlider(
            value: volume,
            max: 100,
            divisions: 20,
            label: Text('Volume'),
            onChanged: (next) => setState(() => volume = next),
          ),
          const SizedBox(height: 12),
          Text('Volume ${volume.round()}%'),
        ],
      ),
    ),
  );
}
