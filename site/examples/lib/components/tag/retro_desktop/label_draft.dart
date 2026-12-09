import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RetroDesktopTag(
            Text(published ? 'Published' : 'Draft'),
            icon: Icon(RetroDesktopGlyphs.tag),
          ),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(published ? 'Return to draft' : 'Publish'),
            onPressed: () => setState(() => published = !published),
          ),
        ],
      ),
    ),
  );
}
