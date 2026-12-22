import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  String made = 'No notes yet';

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    child: Stack(
      children: [
        Align(alignment: Alignment.topCenter, child: Text(made)),
        PositionedDirectional(
          end: 16,
          bottom: 16,
          child: GlassFab(
            icon: const Icon(CupertinoIcons.add),
            semanticLabel: 'Create',
            actions: [
              GlassFabAction(
                icon: const Icon(CupertinoIcons.doc_text),
                label: 'Note',
                onPressed: () => setState(() => made = 'Note created'),
              ),
              GlassFabAction(
                icon: const Icon(CupertinoIcons.checkmark_square),
                label: 'Checklist',
                onPressed: () => setState(() => made = 'Checklist created'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
