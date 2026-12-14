import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(notes == 1 ? '1 note' : '$notes notes'),
        ),
      ),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: HologramTooltip(
          message: 'Create a note',
          child: HologramFloatingButton(
            icon: const Icon(LucideIcons.plus),
            semanticLabel: 'Create a note',
            onPressed: () => setState(() => notes++),
          ),
        ),
      ),
    ],
  );
}
