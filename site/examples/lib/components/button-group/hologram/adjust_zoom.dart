import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      HologramButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          HologramButtonGroupItem(
            label: 'Zoom out',
            icon: const Icon(LucideIcons.minus),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          HologramButtonGroupItem(
            label: 'Zoom in',
            icon: const Icon(LucideIcons.plus),
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
