import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class InspectFile extends StatefulWidget {
  const InspectFile({super.key});

  @override
  State<InspectFile> createState() => _InspectFileState();
}

class _InspectFileState extends State<InspectFile> {
  bool open = false;

  // An inspector: beside the page on a wide window, a sheet from the bottom on a narrow one.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 260,
    child: GlassInspector(
      open: open,
      onOpenChanged: (next) => setState(() => open = next),
      semanticLabel: 'File details',
      inspector: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              'File details',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            Text('Owner: Mara Chen'),
            Text('Last edited: 14 June'),
          ],
        ),
      ),
      child: Center(
        child: GlassButton(
          onPressed: () => setState(() => open = !open),
          expanded: open,
          child: Text(open ? 'Hide details' : 'File details'),
        ),
      ),
    ),
  );
}
