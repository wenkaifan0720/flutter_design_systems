import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class RenameNote extends StatefulWidget {
  const RenameNote({super.key});

  @override
  State<RenameNote> createState() => _RenameNoteState();
}

class _RenameNoteState extends State<RenameNote> {
  String name = 'Packing list';
  int copies = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassNavigationBar(
        // Nothing scrolls under this bar.
        scrollEdge: false,
        title: Text(name),
        rename: GlassRename(
          name: name,
          onRenamed: (next) => setState(() => name = next),
        ),
        titleMenu: [
          GlassMenuItem(
            label: 'Duplicate',
            onPressed: () => setState(() => copies++),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Copies: $copies'),
    ],
  );
}
