/// States a page can communicate.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitTellDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Status and progress',
  sections: [
    kitSection('Notices', children: [kitSpecimenNotice()]),
    kitSection('A moment', children: [kitSpecimenCircularProgressIndicator()]),
    kitSection('Progress', children: [kitSpecimenLinearProgressIndicator()]),
    kitSection('Coming into view', children: [kitSpecimenSkeleton()]),
    kitSection('Complete', children: [kitSpecimenSuccessState()]),
    kitSection('Counts', children: [kitSpecimenBadge()]),
  ],
);
Widget kitSpecimenNotice() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    NeumorphicBanner(message: Text('Your changes are private.')),
    NeumorphicBanner(
      message: Text('Your settings are saved.'),
      tone: NeumorphicTone.success,
    ),
    NeumorphicBanner(
      message: Text('Your plan renews tomorrow.'),
      tone: NeumorphicTone.warning,
    ),
    NeumorphicBanner(
      message: Text('We could not save this change.'),
      tone: NeumorphicTone.danger,
    ),
  ],
);
Widget kitSpecimenCircularProgressIndicator() => const Wrap(
  spacing: 24,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    NeumorphicCircularProgressIndicator(),
    NeumorphicCircularProgressIndicator(
      value: .6,
      size: 40,
      semanticLabel: 'Uploading',
    ),
  ],
);
Widget kitSpecimenLinearProgressIndicator() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: 18,
  children: [
    NeumorphicLinearProgressIndicator(
      value: .4,
      label: Text('Uploading'),
      note: Text('4 of 10 files'),
    ),
    NeumorphicLinearProgressIndicator(label: Text('Connecting')),
  ],
);
Widget kitSpecimenSkeleton() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  spacing: 18,
  children: [NeumorphicSkeleton.row(), NeumorphicSkeleton.lines(3)],
);
Widget kitSpecimenSuccessState() => NeumorphicSuccessState(
  title: Text('All set'),
  message: Text('Your changes are saved.'),
  action: NeumorphicButton(onPressed: () {}, child: Text('Continue')),
);
Widget kitSpecimenBadge() => const Wrap(
  spacing: 20,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    NeumorphicBadge(3),
    NeumorphicBadge(120),
    NeumorphicBadge(
      3,
      semanticLabel: '3 unread messages',
      child: Icon(NeumorphicGlyphs.bell),
    ),
  ],
);
