import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelBadge(
          label: published ? 'Published' : 'Draft',
          tone: published ? PixelBadgeTone.success : PixelBadgeTone.neutral,
        ),
        const PixelGapY(6),
        PixelButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}
