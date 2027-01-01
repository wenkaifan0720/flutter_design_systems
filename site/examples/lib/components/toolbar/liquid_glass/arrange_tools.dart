import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ArrangeTools extends StatefulWidget {
  const ArrangeTools({super.key});

  @override
  State<ArrangeTools> createState() => _ArrangeToolsState();
}

class _ArrangeToolsState extends State<ArrangeTools> {
  static const tools = {
    'Bold': CupertinoIcons.bold,
    'Italic': CupertinoIcons.italic,
    'List': CupertinoIcons.list_bullet,
    'Link': CupertinoIcons.link,
    'Photo': CupertinoIcons.photo,
    'Table': CupertinoIcons.table,
  };
  // Your app saves this list and starts with it the next time.
  List<String>? order;
  String used = 'none';

  // A phone's toolbar can't be arranged, as on an iPhone.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.desktop,
    child: SizedBox(
      height: 380,
      child: Column(
        children: [
          GlassToolbar(
            semanticLabel: 'Note tools',
            children: [
              GlassCustomizableGroup(
                order: order,
                onOrderChanged: (ids) => setState(() => order = ids),
                items: [
                  for (final MapEntry(key: name, value: icon) in tools.entries)
                    GlassCustomizableItem(
                      id: name,
                      removable: name != 'Bold',
                      shownAtFirst: name != 'Photo' && name != 'Table',
                      item: GlassBarItem(
                        icon: Icon(icon),
                        semanticLabel: name,
                        onPressed: () => setState(() => used = name),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text('Last used: $used'),
          const SizedBox(height: 16),
          Builder(
            builder: (context) => GlassButton(
              onPressed: () => GlassCustomizableGroup.customize(context),
              child: const Text('Customize toolbar'),
            ),
          ),
          const Spacer(),
        ],
      ),
    ),
  );
}
