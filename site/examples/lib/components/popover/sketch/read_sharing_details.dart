import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

class ReadSharingDetails extends StatelessWidget {
  const ReadSharingDetails({super.key});

  @override
  Widget build(BuildContext context) => SketchPopover(
    semanticLabel: 'Sharing details',
    builder: (_, toggle, open) =>
        SketchButton(onPressed: toggle, child: const Text('Sharing details'),),
    content: (_, close) =>
        const Text('Only invited people can read this file.'),
  );
}
