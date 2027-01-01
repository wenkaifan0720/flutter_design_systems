import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class PrintPhotos extends StatefulWidget {
  const PrintPhotos({super.key});

  @override
  State<PrintPhotos> createState() => _PrintPhotosState();
}

class _PrintPhotosState extends State<PrintPhotos> {
  static const photos = ['Lake', 'Moor', 'Peak'];
  final printed = {'Lake'};

  void toggle(Iterable<String> which, {required bool on}) => setState(
    () => on ? printed.addAll(which) : printed.removeAll(which.toList()),
  );

  @override
  Widget build(BuildContext context) {
    final all = printed.length == photos.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassMenu(
          semanticLabel: 'Photos to print',
          items: [
            GlassMenuItem(
              label: 'All Photos',
              checked: all,
              mixed: printed.isNotEmpty && !all,
              closeOnActivate: false,
              onPressed: () => toggle(photos, on: !all),
            ),
            const GlassMenuItem.divider(),
            for (final photo in photos)
              GlassMenuItem(
                label: photo,
                checked: printed.contains(photo),
                closeOnActivate: false,
                onPressed: () => toggle([photo], on: !printed.contains(photo)),
              ),
          ],
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text('Photos to print'),
          ),
        ),
        const SizedBox(height: 12),
        Text('${printed.length} of ${photos.length} photos'),
      ],
    );
  }
}
