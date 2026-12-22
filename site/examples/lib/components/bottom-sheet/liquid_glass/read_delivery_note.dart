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
    content: (context) => const Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            'Delivery note',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Text('Leave the parcel at the side door.'),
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
