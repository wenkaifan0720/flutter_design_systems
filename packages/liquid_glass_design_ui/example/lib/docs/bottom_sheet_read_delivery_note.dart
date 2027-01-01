import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadDeliveryNote extends StatefulWidget {
  const ReadDeliveryNote({super.key});

  @override
  State<ReadDeliveryNote> createState() => _ReadDeliveryNoteState();
}

class _ReadDeliveryNoteState extends State<ReadDeliveryNote> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassSheet(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Delivery note',
    content: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text(
            'Delivery note',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const Text('Leave the parcel at the side door.'),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GlassButton(
              onPressed: () => setState(() => open = false),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    ),
    child: Center(
      child: GlassButton(
        onPressed: () => setState(() => open = true),
        child: const Text('Delivery note'),
      ),
    ),
  );
}
