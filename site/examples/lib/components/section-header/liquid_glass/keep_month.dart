import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class KeepMonth extends StatelessWidget {
  const KeepMonth({super.key});

  static const birds = {
    'March': ['Blackcap', 'Chiffchaff', 'Crane', 'White stork'],
    'April': ['Cuckoo', 'House martin', 'Nightingale', 'Redstart', 'Swallow'],
    'May': ['Golden oriole', 'Honey buzzard', 'Spotted flycatcher', 'Swift'],
    'June': ['Bee-eater', 'Marsh warbler', 'Quail'],
  };

  // As on a phone. With a Mac's sizes the headers go along with their rows.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.mobile,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SizedBox(
        height: 380,
        child: GlassBarRoom(
          bar: const GlassNavigationBar(title: Text('First seen')),
          builder: (context, top) => GlassList(
            style: GlassListStyle.plain,
            padding: EdgeInsets.only(top: top, bottom: 20),
            children: [
              for (final MapEntry(key: month, value: names) in birds.entries)
                GlassListSection(
                  header: Text(month),
                  children: [
                    for (final name in names) GlassListRow(title: Text(name)),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
