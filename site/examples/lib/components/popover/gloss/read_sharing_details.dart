import 'package:gloss_ui/gloss_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => GlossPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        GlossButton(onPressed: toggle, child: Text('Sharing details')),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
