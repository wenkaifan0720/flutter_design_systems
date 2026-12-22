import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});

  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];

  void move(int from, int to) =>
      setState(() => stops.insert(to, stops.removeAt(from)));

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 240,
      child: GlassList(
        children: [
          GlassReorderableSection<String>(
            items: stops,
            labelOf: (stop) => stop,
            onReorder: move,
            itemBuilder: (context, stop, grabber) => GlassListRow(
              title: Text(stop),
              subtitle: const Text('Make first'),
              trailing: grabber,
              onTap: () => move(stops.indexOf(stop), 0),
            ),
          ),
        ],
      ),
    ),
  );
}
