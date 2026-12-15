import 'package:polariscope_ui/polariscope_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => PolariscopePopover(
    semanticLabel: 'Sharing details',
    builder: (_, anchor) => PolariscopeButton(
      onPressed: anchor.toggle,
      child: const Text('Sharing details'),
    ),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
