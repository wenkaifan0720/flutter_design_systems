import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  // On a phone the table shows its first column alone: the cost stands under
  // the name there.
  GlassTableRow row(String item, String cost, {required bool phone}) =>
      GlassTableRow(
        cells: [
          phone
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item),
                    Opacity(
                      opacity: .6,
                      child: Text(cost, style: const TextStyle(fontSize: 15)),
                    ),
                  ],
                )
              : Text(item),
          Text(cost),
        ],
      );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: LayoutBuilder(
      builder: (context, box) {
        final phone =
            box.maxWidth < 600 &&
            GlassDevice.of(context) != GlassDevice.desktop;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassTable(
              columns: const [
                GlassTableColumn(label: Text('Item')),
                GlassTableColumn(label: Text('Cost')),
              ],
              rows: [
                row('Paper', doubleOrder ? '£8' : '£4', phone: phone),
                row('Ink', doubleOrder ? '£14' : '£7', phone: phone),
              ],
            ),
            const SizedBox(height: 12),
            GlassButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ],
        );
      },
    ),
  );
}
