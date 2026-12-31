import 'package:ant_design_ui/ant_design_ui.dart';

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
        child: AntCompact(
          children: [
            AntButton.icon(
              icon: const AntIcon(AntIcons.zoomOutOutlined),
              semanticLabel: 'Zoom out',
              onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            ),
            AntButton.icon(
              icon: const AntIcon(AntIcons.zoomInOutlined),
              semanticLabel: 'Zoom in',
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
