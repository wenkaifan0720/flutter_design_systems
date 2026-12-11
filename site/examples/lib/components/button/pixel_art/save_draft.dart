import 'package:pixel_art_ui/pixel_art_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    final gap = PixelGrid.of(context).art(6);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: [
        PixelButton.primary(
          onPressed: saved ? null : () => setState(() => saved = true),
          child: Text(saved ? 'Draft saved' : 'Save draft'),
        ),
        PixelButton(
          onPressed: saved ? () => setState(() => saved = false) : null,
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
