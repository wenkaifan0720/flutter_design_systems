import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Popover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => MacOs9Button(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
