# mac_os_9_ui

A design system for Flutter in the style of Mac OS 8 and 9: warm grey windows, rounded buttons that turn dark when they are
pressed, and letters made of pixels. Every line is a whole number of device pixels, so it is sharp on every screen.

## A first form

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class BookForm extends StatelessWidget {
  const BookForm({super.key, required this.title, required this.onSave});

  final TextEditingController title;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => MacOs9Defaults(
    child: MacOs9GroupBox(
      label: const Text('Book'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 12,
        children: [
          MacOs9Field(
            labelText: 'Title:',
            labelWidth: 60,
            child: MacOs9TextField(controller: title),
          ),
          MacOs9Button(
            isDefault: true,
            onPressed: onSave,
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
```

Return presses the button with `isDefault`, which has a ring round it, and Escape the one with `isCancel`.

## Menus

```dart
MacOs9MenuBar(
  menus: [
    MacOs9MenuEntry(
      label: 'File',
      children: [
        MacOs9MenuEntry(label: 'New Task…', shortcut: '⌘N', onPressed: add),
        const MacOs9MenuEntry.divider(),
        MacOs9MenuEntry(label: 'Close Window', shortcut: '⌘W', onPressed: close),
      ],
    ),
  ],
)
```

A menu opens as the mouse is pressed. Let go at once, it stays open; held, the mouse chooses the command it is let go on,
which blinks before it runs.

## Windows

A `MacOs9Window` moves, collapses and changes its size. Your app keeps its place:

```dart
Positioned.fromRect(
  rect: place,
  child: MacOs9Window(
    title: const Text('Notes'),
    info: const Text('12 items'),
    onClose: close,
    place: place,
    onPlaceChanged: (now) => setState(() => place = now),
    child: notes,
  ),
)
```

Only an outline follows the mouse; `onPlaceChanged` comes when it is let go. `isResizable: false` is a window that only
moves, and without `onPlaceChanged` it stays where it is. `isActive: false` is a window behind another one: everything in it
looks switched off, and the first press only brings it to the front. `showMacOs9Dialog` opens a `MacOs9Dialog` or a
`MacOs9Alert`.

## On a phone

With a finger the letters are larger, each size drawn for itself, and every control has a target of 40 pixels. A page has a
title bar and, at the bottom, the main pages of the app, and keeps above the on-screen keyboard:

```dart
MacOs9Scaffold(
  appBar: MacOs9AppBar(
    title: const Text('Tasks'),
    actions: [
      MacOs9IconButton(
        icon: const MacOs9Icon(MacOs9Icons.add),
        semanticLabel: 'New task',
        onPressed: add,
      ),
    ],
  ),
  body: pages[place],
  navigationBar: MacOs9NavigationBar(
    destinations: const [
      MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.check), label: 'Tasks'),
      MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.more), label: 'More'),
    ],
    selectedIndex: place,
    onDestinationSelected: (index) => setState(() => place = index),
  ),
)
```

They work in a window too, where they have the sizes for a mouse. `MacOs9Field` puts its label above the control when it has
no `labelWidth`, which leaves more room on a narrow phone.

## Colour

Everything is made of sixteen greys and one accent, a light violet. `MacOs9Accent.from` makes the steps of another one:

```dart
MacOs9Theme(
  data: MacOs9ThemeData(
    colors: MacOs9Colors.light(
      accent: MacOs9Accent.from(const Color(0xFF66CC99)),
    ),
  ),
  child: const Home(),
)
```

A `MacOs9App` follows the device between light and dark, with the accent of its theme in both. Give it a `brightness` to choose
one of them, or a `darkTheme` of your own. Dark mode has greys of its own, still lit from above.

## Sizes

A pixel of the letters is one logical pixel, rounded to whole device pixels: at a device pixel ratio of 1.5 it is two device
pixels wide, and everything is a third larger. The widths of labels, columns and dialogs count in these pixels, so the words
fit at every ratio. Do the same with a size of your own:

```dart
SizedBox(
  width: MacOs9Grid.of(context).size(120),
  child: MacOs9ProgressBar(semanticLabel: 'Copying', value: 0.4),
)
```

`MacOs9ThemeData.pixelSize` makes every pixel larger, and the letters with it.

## Components

| Group | Components |
|---|---|
| Actions | button, bevel button, icon button, help button |
| Pages | scaffold, app bar, navigation bar, section header, card |
| Menus | menu bar, menu, context menu |
| Inputs | text field, number field, date field, calendar, search field, checkbox, radio buttons, switch, chip, pop-up button, combobox, slider |
| Lists | list, list box, table, tree, avatar |
| Windows | window, dialog, alert, bottom sheet, group box, tabs, split view, disclosure triangle, divider, scroll area |
| Feedback | progress bar, step progress, skeleton, status view, balloon, toast |
| Data | bar chart |
| Chats | chat bubble, work mark |

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

This is the first version. Next come a data grid, a schedule, more date pickers and a documentation site with each component
live.

## Licence

BSD 3-Clause. Its typefaces, MacOs9 Sans and MacOs9 Sans Small, were drawn for this package and come under the same licence, but
for the larger MacOs9 Sans Small for a finger: that is DejaVu Sans, redrawn in whole pixels, under the licence of Bitstream
Vera in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

This package is not made by Apple and has no connection with it. Mac OS is a trademark of Apple. No picture, sound, font or code of the
original system is in it: everything is drawn anew.
