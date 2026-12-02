import 'package:minimal_ui/minimal_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalPopover(
    semanticLabel: 'Sharing details',
    anchor: (_, toggle, open) =>
        MinimalButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
