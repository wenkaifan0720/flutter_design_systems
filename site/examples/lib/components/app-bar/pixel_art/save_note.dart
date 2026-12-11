import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelAppBar(
        title: const Text('Notes'),
        actions: [
          PixelButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      const PixelGapY(6),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
