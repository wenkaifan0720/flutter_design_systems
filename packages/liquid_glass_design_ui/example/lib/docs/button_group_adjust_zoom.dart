import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Zoom',
        child: GlassButtonGroup(
          items: [
            GlassBarItem(
              label: const Text('Out'),
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            GlassBarItem(
              label: const Text('In'),
              onPressed: () => setState(() => zoom += 10),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
