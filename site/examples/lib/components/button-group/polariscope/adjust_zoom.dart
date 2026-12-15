import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          PolariscopeButtonGroupItem(
            icon: const PolariscopeIcon(PolariscopeIcons.minus),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          PolariscopeButtonGroupItem(
            icon: const PolariscopeIcon(PolariscopeIcons.plus),
            label: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
