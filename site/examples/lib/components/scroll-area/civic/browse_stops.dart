import 'package:civic_ui/civic_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});
  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final stops = ScrollController();
  @override
  void dispose() {
    stops.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: CivicScrollArea(
      controller: stops,
      focusable: true,
      semanticLabel: 'Route stops',
      child: ListView(
        controller: stops,
        children: [
          for (var stop = 1; stop <= 12; stop++)
            CivicListRow(title: Text('Stop $stop')),
        ],
      ),
    ),
  );
}
