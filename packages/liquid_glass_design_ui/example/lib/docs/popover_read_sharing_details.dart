import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadSharingDetails extends StatefulWidget {
  const ReadSharingDetails({super.key});

  @override
  State<ReadSharingDetails> createState() => _ReadSharingDetailsState();
}

class _ReadSharingDetailsState extends State<ReadSharingDetails> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Sharing details',
    content: (_) => const Padding(
      padding: EdgeInsets.all(20),
      child: Text('Only invited people can read this file.'),
    ),
    child: GlassButton(
      onPressed: () => setState(() => open = true),
      expanded: open,
      child: const Text('Sharing details'),
    ),
  );
}
