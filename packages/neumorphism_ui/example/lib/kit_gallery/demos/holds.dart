/// Grouping rows and revealing detail.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitHoldsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Groups and records',
  sections: [
    kitSection('A divider', children: [kitSpecimenDivider()]),
    kitSection('Grouped rows', children: [kitSpecimenGroupedList()]),
    kitSection('More in place', children: [kitSpecimenDisclosure()]),
    kitSection('Records', children: [kitSpecimenTable()]),
  ],
);
Widget kitSpecimenGroupedList() => NeumorphicListSection(
  label: Text('Account'),
  footer: Text('Only you see these details.'),
  children: [
    NeumorphicListTile(
      title: Text('Profile'),
      subtitle: Text('Name and photo'),
      isFirst: true,
      onPressed: () {},
    ),
    NeumorphicListTile(
      title: Text('Notifications'),
      subtitle: Text('Choose what reaches you'),
      onPressed: () {},
    ),
  ],
);
Widget kitSpecimenDisclosure() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  children: [
    NeumorphicDisclosure(
      title: Text('What is included?'),
      initiallyExpanded: true,
      isFirst: true,
      child: Text('Every space has room for your people and projects.'),
    ),
    NeumorphicDisclosure(
      title: Text('Can I change it later?'),
      child: Text('You can update these choices at any time.'),
    ),
  ],
);
Widget kitSpecimenTable() => NeumorphicTable(
  semanticLabel: 'Purchases',
  columns: const [
    NeumorphicTableColumn(label: Text('Item'), flex: 2),
    NeumorphicTableColumn(label: Text('Quantity'), numeric: true),
    NeumorphicTableColumn(label: Text('Total'), numeric: true),
  ],
  rows: [
    NeumorphicTableRow(
      ['Table lamp', '2', '96.00'],
      selected: true,
      onPressed: () {},
    ),
    NeumorphicTableRow(['Linen shade', '1', '32.00'], onPressed: () {}),
  ],
);

Widget kitSpecimenDivider() => const NeumorphicDivider(space: 24);
