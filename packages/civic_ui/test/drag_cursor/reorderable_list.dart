// The docs site's reorderable list example for Civic (docs/reorderable-list/civic/), as it is shown there.
import 'package:civic_ui/civic_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});
  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Pier', 'Market', 'Park'];

  @override
  Widget build(BuildContext context) => CivicReorderableList<String>(
    items: stops,
    labelOf: (stop) => stop,
    onReorder: (from, to) =>
        setState(() => stops.insert(to, stops.removeAt(from))),
  );
}
