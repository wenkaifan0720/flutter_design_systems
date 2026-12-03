// The docs site's reorderable list example for Neumorphism (docs/reorderable-list/neumorphism/), as it is shown there.
import 'package:neumorphism_ui/neumorphism_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];
  void move(int from, int to) {
    setState(() {
      final stop = stops.removeAt(from);
      stops.insert(to, stop);
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 200,
      child: NeumorphicReorderableListView<String>(
        items: stops,
        labelOf: (stop) => stop,
        onReorder: move,
        itemBuilder: (context, stop) => NeumorphicListTile(
          title: Text('$stop, make first'),
          onPressed: () => move(stops.indexOf(stop), 0),
        ),
      ),
    ),
  );
}
