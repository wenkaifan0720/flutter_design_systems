# mac_os_x_ui

A design system for Flutter in the style of the first versions of Mac OS X: blue gel, fine stripes and soft shadows. It is drawn as
shapes with colours along them, not from pictures, so it is sharp on every screen.

On a phone the letters and the controls are larger, and there are components for its pages, such as a bar with the main pages,
cards and a sheet at the bottom. In light and in dark mode: an app follows the device, or takes the `brightness` you give it.

Its components so far:

| Group | Components |
|---|---|
| Windows | window with its round buttons and a tool bar that can be hidden, drawer, sheet, dialog, alert |
| Actions | push button, with a default button that breathes and the keys of a dialog, round button, tool bar |
| Pages of a phone | title bar, bar with the main pages, bar with buttons, heading, card, row with two lines, sheet at the bottom |
| Inputs | text field, search field, number field with two little arrows, date field, calendar, pop-up button, checkbox, radio buttons, switch, segments, chip, slider |
| Menus | menu bar, menu of a button, menu on the secondary button, submenus and keys |
| Lists | list, table with heads that sort and edges to drag, scroll bar, scroll area |
| Status | progress bar, with a turning pole while nobody knows how long it takes, help tag, toast, steps, sign for work, placeholder, empty page |
| Content | bar chart, chat message, avatar, link |
| Layout | tabs with their page, a part that folds away, dividing line, the striped ground of a window |
| Pictures | 31 pictures for tool bars, folders and alerts, and 12 signs, all drawn by this package |

## A first page

`MacOsXApp` gives its pages the theme, the stripes and the scroll bars:

```dart
import 'package:mac_os_x_ui/mac_os_x_ui.dart';

void main() => runApp(
  MacOsXApp(
    title: 'Library',
    home: Center(
      child: MacOsXButton(
        isDefault: true,
        onPressed: () {},
        child: const Text('Find a Book'),
      ),
    ),
  ),
);
```

An app that has a `WidgetsApp` or a `MaterialApp` of its own puts a `MacOsXHost` round its pages instead.

## Windows and sheets

A question about one window comes out from under its title bar, and the window waits for the answer:

```dart
final saves = await showMacOsXSheet<bool>(
  context: context,
  isAlert: true,
  builder: (context) => MacOsXAlert(
    title: const Text('Do you want to save the changes?'),
    message: const Text('They are lost otherwise.'),
    actions: [
      MacOsXButton(
        isCancel: true,
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      MacOsXButton(
        isDefault: true,
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Save'),
      ),
    ],
  ),
);
```

`context` has to be in the `MacOsXWindow`. `showMacOsXDialog` opens the same alert as a window of its own, for what
concerns the whole app.

## The default button

One button of a dialog or a page of settings can be the default one. It is blue and breathes, and Return presses it from
anywhere in the `MacOsXDefaults` round them. Escape presses the one that cancels:

```dart
MacOsXDefaults(
  child: Row(
    spacing: 12,
    children: [
      MacOsXButton(isCancel: true, onPressed: close, child: const Text('Cancel')),
      MacOsXButton(isDefault: true, onPressed: save, child: const Text('OK')),
    ],
  ),
)
```

The button stands still with Reduce Motion, and asks for no frames while nobody sees it.

## Menus

A menu opens on the press, and the row under the pointer as it comes up is chosen. It blinks once before its command runs:

```dart
MacOsXMenuBar(
  menus: [
    MacOsXMenuEntry(
      label: 'File',
      children: [
        MacOsXMenuEntry(label: 'Open…', shortcut: '⌘O', onPressed: open),
        const MacOsXMenuEntry.divider(),
        MacOsXMenuEntry(label: 'Repeat', checked: repeats, onPressed: repeat),
      ],
    ),
  ],
)
```

## On a phone

With a finger the letters and the controls are larger, and each has room for it. A page has a title bar, its content and the
bar with the main pages:

```dart
Column(
  children: [
    const MacOsXAppBar(title: Text('Today')),
    Expanded(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          MacOsXCard.rows(
            title: const Text('Plan'),
            children: [
              for (final task in tasks)
                MacOsXListTile(
                  title: Text(task.name),
                  description: Text(task.project),
                  onPressed: () => open(task),
                ),
            ],
          ),
        ],
      ),
    ),
    MacOsXNavigationBar(
      destinations: const [
        MacOsXDestination(icon: MacOsXIcon(MacOsXIcons.calendar), label: 'Today'),
        MacOsXDestination(icon: MacOsXIcon(MacOsXIcons.tasks), label: 'Tasks'),
      ],
      selectedIndex: page,
      onDestinationSelected: show,
    ),
  ],
)
```

`showMacOsXBottomSheet` opens a sheet over the page, and `MacOsXPageRoute` a page that slides in from the side.

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

This is the first version. Next come more components and a documentation site with each of them live.

## Licence

BSD 3-Clause. Its typeface, MacOsX Sans, is Go by Bigelow & Holmes with other spacing, under Go's own licence, which is
in `THIRD_PARTY_NOTICES/`.

This package is not made by Apple and has no connection with it. Mac OS X is a trademark of Apple. No picture, sound, font or code of the
original system is in it: everything is drawn anew.
