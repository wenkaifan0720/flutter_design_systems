import 'package:hologram_ui/hologram_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => HologramPopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => HologramButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, _) => const Text('Only invited people can read this file.'),
  );
}
