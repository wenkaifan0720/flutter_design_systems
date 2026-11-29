import 'package:flutter/widgets.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckPopover(
    semanticLabel: 'Sharing details',
    anchorBuilder: (_, anchor) => CyberdeckButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    overlayBuilder: (_, _) =>
        const Text('Only invited people can read this file.'),
  );
}
