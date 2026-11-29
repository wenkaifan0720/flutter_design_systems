import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        LacquerButton(onPressed: toggle, child: const Text('Sharing details'),),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
