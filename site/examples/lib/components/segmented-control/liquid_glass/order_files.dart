import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OrderFiles extends StatefulWidget {
  const OrderFiles({super.key});

  @override
  State<OrderFiles> createState() => _OrderFilesState();
}

class _OrderFilesState extends State<OrderFiles> {
  String view = 'List', order = 'name';

  // Only with a Mac's sizes has a segment a menu.
  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: GlassDevice.desktop,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSegmentedControl<String>(
          semanticLabel: 'View',
          value: view,
          onChanged: (next) => setState(() => view = next),
          tooltips: const {
            'Icons': 'Show the files as icons',
            'List': 'Show the files in a list',
          },
          menus: {
            'List': [
              for (final by in ['name', 'date', 'size'])
                GlassMenuItem(
                  label: 'By $by',
                  checked: order == by,
                  onPressed: () => setState(() {
                    view = 'List';
                    order = by;
                  }),
                ),
            ],
          },
          children: const {'Icons': Text('Icons'), 'List': Text('List')},
        ),
        const SizedBox(height: 12),
        Text(view == 'List' ? 'List by $order' : 'Icons'),
      ],
    ),
  );
}
