import 'package:pixel_art_ui/pixel_art_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelHoverCard(
        card: (_) => const PixelText('Design lead in Toronto.'),
        child: PixelLink(
          const Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const PixelGapY(6),
      if (showProfile) const PixelText('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
