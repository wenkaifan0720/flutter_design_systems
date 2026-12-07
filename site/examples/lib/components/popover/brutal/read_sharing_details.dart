import 'package:brutal_ui/brutal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => BrutalPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        BrutalButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
