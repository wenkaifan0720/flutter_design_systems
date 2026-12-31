import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class HoldToZoom extends StatefulWidget {
  const HoldToZoom({super.key});

  @override
  State<HoldToZoom> createState() => _HoldToZoomState();
}

class _HoldToZoomState extends State<HoldToZoom> {
  int zoom = 100;

  void change(int by) => setState(() => zoom += by);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          GlassButton(
            repeats: true,
            onPressed: zoom > 50 ? () => change(-5) : null,
            child: const Text('Zoom out'),
          ),
          GlassButton(
            repeats: true,
            onPressed: zoom < 200 ? () => change(5) : null,
            child: const Text('Zoom in'),
          ),
        ],
      ),
      Text('Zoom: $zoom %'),
    ],
  );
}
