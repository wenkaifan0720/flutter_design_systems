/// Fluent 2's bottom action bar: a pushed page's one act with its lesser
/// one, a summary line beside them, and the one act alone; on a phone the
/// acts stack, the one act on top.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

Widget kitActionBarDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Action bar',
  sections: [
    kitSection('With a summary', children: [kitSpecimenActionBarSummary()]),
    kitSection('Two acts', children: [kitSpecimenActionBarTwo()]),
    kitSection('The one act', children: [kitSpecimenActionBarAlone()]),
  ],
  footer: Fluent2BottomActionBar(
    primaryLabel: Text('Send invite'),
    primaryIcon: Fluent2Icon(Fluent2Icons.send),
    onPrimaryPressed: () {},
    secondaryLabel: Text('Cancel'),
    onSecondaryPressed: () {},
  ),
);

// --- Specimens --------------------------------------------------------------

Widget kitSpecimenActionBarSummary() => Fluent2BottomActionBar(
  summary: Text('3 files selected'),
  detail: Text('12.4 MB · Shared with Northwind'),
  primaryLabel: Text('Share'),
  primaryIcon: Fluent2Icon(Fluent2Icons.share),
  onPrimaryPressed: () {},
  secondaryLabel: Text('Download'),
  onSecondaryPressed: () {},
);

Widget kitSpecimenActionBarTwo() => Fluent2BottomActionBar(
  primaryLabel: Text('Schedule meeting'),
  onPrimaryPressed: () {},
  secondaryLabel: Text('Save draft'),
  onSecondaryPressed: () {},
);

Widget kitSpecimenActionBarAlone() => Fluent2BottomActionBar(
  primaryLabel: Text('Join now'),
  onPrimaryPressed: () {},
);
