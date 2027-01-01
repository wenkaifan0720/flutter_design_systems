import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CopyPath extends StatefulWidget {
  const CopyPath({super.key});

  @override
  State<CopyPath> createState() => _CopyPathState();
}

class _CopyPathState extends State<CopyPath> {
  String done = 'none';

  void act(String what) => setState(() => done = what);

  // Only with a Mac's sizes does a menu follow the Option key.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.desktop,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassMenu(
          semanticLabel: 'File options',
          items: [
            GlassMenuItem(
              label: 'Open',
              onPressed: () => act('Opened'),
              alternate: GlassMenuItem(
                label: 'Open in New Window',
                onPressed: () => act('Opened in a new window'),
              ),
            ),
            GlassMenuItem(
              label: 'Copy',
              onPressed: () => act('Copied'),
              alternate: GlassMenuItem(
                label: 'Copy Path',
                onPressed: () => act('Copied the path'),
              ),
            ),
          ],
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text('File options'),
          ),
        ),
        const SizedBox(height: 12),
        Text('Last action: $done'),
      ],
    ),
  );
}
