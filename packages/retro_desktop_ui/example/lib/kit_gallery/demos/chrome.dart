/// The screen and its bars, the picture and the states a page can be in.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../demo_art.dart';

Widget kitChromeDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Screen, bars and pictures',
  sections: [
    kitSection('The top bar', children: [kitSpecimenTopBar()]),
    kitSection('The strip of places', children: [kitSpecimenTabBar()]),
    kitSection('A strip on the desk', children: [kitSpecimenDeskStrip()]),
    kitSection('Marks on the desk', children: [kitSpecimenDeskMarks()]),
    kitSection('The mark', children: [kitSpecimenMark()]),
    kitSection('A picture, in its fallback', children: [kitSpecimenPhoto()]),
    kitSection('A picture card', children: [kitSpecimenPictureCard()]),
    kitSection('Loading', children: [kitSpecimenLoadingState()]),
    kitSection('An error', children: [kitSpecimenErrorState()]),
    kitSection('The plain button', children: [kitSpecimenButton()]),
  ],
);

Widget kitSpecimenTopBar() => const RetroDesktopAppBar(
  title: Text('A page'),
  subtitle: Text('A line under the title'),
);

Widget kitSpecimenTabBar() => kitValue(
  0,
  (value, change) => RetroDesktopNavigationBar(
    items: kitTabs,
    selectedIndex: value,
    onDestinationSelected: change,
  ),
);

Widget kitSpecimenDeskStrip() => const RetroDesktopDeskStrip(
  items: [
    RetroDesktopStripItem(
      'Saved 08:18',
      icon: Icon(LucideIcons.cloudCheck),
      highlighted: true,
    ),
    RetroDesktopStripItem('Laptop', icon: Icon(LucideIcons.laptop)),
    RetroDesktopStripItem('Phone', icon: Icon(LucideIcons.smartphone)),
  ],
);

Widget kitSpecimenDeskMarks() => const KitDesk(
  child: RetroDesktopDeskMarks(
    marks: [
      (RetroDesktopDeskMark.disk, 'Your files'),
      (RetroDesktopDeskMark.floppy, 'Backups'),
      (RetroDesktopDeskMark.bin, 'Bin'),
    ],
  ),
);

Widget kitSpecimenMark() => const RetroDesktopSystemMark();

Widget kitSpecimenPhoto() => const RetroDesktopMedia(
  slotId: 'kit-picture',
  aspect: 16 / 9,
  semanticLabel: 'A picture',
);

Widget kitSpecimenPictureCard() => const KitGrid(
  columns: 2,
  gap: 12,
  runGap: 12,
  children: [
    // Both with their pictures: an empty slot's fallback, shown here, read as a picture that failed to load (the
    // fallback has its own section).
    RetroDesktopPictureCard(
      art: RetroDesktopObjectArt(RetroDesktopObject.letter),
      title: Text('One thing'),
      subtitle: Text('A kind'),
      figure: Text('42'),
    ),
    RetroDesktopPictureCard(
      art: RetroDesktopObjectArt(RetroDesktopObject.folder),
      title: Text('Another'),
      subtitle: Text('A kind'),
      figure: Text('38'),
    ),
  ],
);

Widget kitSpecimenLoadingState() =>
    const SizedBox(height: 180, child: RetroDesktopLoadingState());

Widget kitSpecimenErrorState() => const RetroDesktopErrorState(
  title: Text('That did not load'),
  message: Text('Check the line and try again.'),
);

Widget kitSpecimenButton() => kitAction(
  'Button pressed',
  (press) =>
      RetroDesktopButton(Text('A plain button'), wide: true, onPressed: press),
);

Widget kitSpecimenScreen() => const RetroDesktopScaffold(
  appBar: RetroDesktopAppBar(title: Text('A page')),
  body: RetroDesktopDesktop(
    tiles: [
      RetroDesktopWindowColumn(
        span: 12,
        windows: [
          RetroDesktopWindow(
            title: Text('A page'),
            child: RetroDesktopDescriptionList([
              RetroDesktopFact('A label', 'A value'),
            ]),
          ),
        ],
      ),
    ],
  ),
);
