import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NewNote extends StatefulWidget {
  const NewNote({super.key});

  @override
  State<NewNote> createState() => _NewNoteState();
}

class _NewNoteState extends State<NewNote> {
  String added = 'nothing yet';

  void add(String what) => setState(() => added = what);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassMenu(
        semanticLabel: 'New note',
        onPressed: () => add('a note'),
        items: [
          GlassMenuItem(label: 'New List', onPressed: () => add('a list')),
          GlassMenuItem(label: 'New Folder', onPressed: () => add('a folder')),
        ],
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Text('New note'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Added: $added'),
    ],
  );
}
