import 'package:streamline_ui/streamline_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => StreamlinePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => StreamlineButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
