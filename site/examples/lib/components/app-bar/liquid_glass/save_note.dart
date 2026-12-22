import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});

  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassNavigationBar(
        // Nothing scrolls under this bar.
        scrollEdge: false,
        title: const Text('Notes'),
        trailing: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Save'),
                onPressed: () => setState(() => saved = true),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
