import 'package:material_ui/material_ui.dart' show Icons;
import 'package:appliance_ui/appliance_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ApplianceDestination(icon: Icon(Icons.home_outlined), label: Text('Home')),
    ApplianceDestination(icon: Icon(Icons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ApplianceNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
