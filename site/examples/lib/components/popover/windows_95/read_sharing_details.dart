import 'package:windows_95_ui/windows_95_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => Win95Popover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => Win95Button(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
