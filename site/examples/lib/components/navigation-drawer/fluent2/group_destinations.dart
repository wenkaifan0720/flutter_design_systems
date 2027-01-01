import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class GroupDestinations extends StatefulWidget {
  const GroupDestinations({super.key});
  @override
  State<GroupDestinations> createState() => _GroupDestinationsState();
}

class _GroupDestinationsState extends State<GroupDestinations> {
  int selected = 1;
  bool collapsed = false;
  static const names = ['Home', 'Inbox', 'Sent', 'Reports', 'Settings'];

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Fluent2NavigationDrawer(
        collapsed: collapsed,
        onToggle: () => setState(() => collapsed = !collapsed),
        search: Fluent2SearchBox(onChanged: (_) {}),
        items: const [
          Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
          Fluent2NavDestination(
            icon: Icon(Fluent2Icons.mail),
            label: 'Mail',
            children: [
              Fluent2NavDestination(
                icon: Icon(Fluent2Icons.archive),
                label: 'Inbox',
                badge: Fluent2Badge(3, size: Fluent2BadgeSize.small),
              ),
              Fluent2NavItem(Icon(Fluent2Icons.send), 'Sent'),
            ],
          ),
          Fluent2NavDestination(
            icon: Icon(Fluent2Icons.document),
            label: 'Reports',
            heading: 'Work',
          ),
        ],
        footer: const [Fluent2NavItem(Icon(Fluent2Icons.settings), 'Settings')],
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
      Expanded(child: Center(child: Text('${names[selected]} page'))),
    ],
  );
}
