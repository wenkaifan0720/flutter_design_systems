import 'package:pixel_art_ui/pixel_art_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          PixelButtonGroupItem(
            icon: const PixelIcon(PixelIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          PixelButtonGroupItem(
            icon: const PixelIcon(PixelIcons.add),
            label: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const PixelGapY(6),
      Text('Zoom: $zoom%'),
    ],
  );
}
