# windows_xp_ui

A design system for Flutter in the style of Windows XP: blue and green on a warm background, soft light on every button, and
small letters made of pixels. Lines are a whole number of device pixels, so they are sharp on every screen, and
the colours between them run smoothly.

## A first form

```dart
import 'package:windows_xp_ui/windows_xp_ui.dart';

class BookForm extends StatelessWidget {
  const BookForm({super.key, required this.title, required this.onSave});

  final TextEditingController title;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => WinXpDefaults(
    child: WinXpGroupBox(
      label: const Text('Book'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          WinXpTextField(labelText: '&Title:', controller: title),
          WinXpButton(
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

Enter presses the button with `isDefault`, which has a blue ring. Under the pointer a button has an orange one. Alt with
the letter after an `&` goes to the field; the letter is underlined once Alt is pressed.

## Light and dark

```dart
void main() => runApp(const WinXpApp(title: 'Books', home: Home()));
```

A `WinXpApp` follows the device between light and dark. Give it a `brightness` to choose one of them, or a `darkTheme` of
your own. In an app that is another `WidgetsApp`, a `WinXpHost` in its `builder` does the same.

## Sizes

A pixel of the letters is one logical pixel, rounded to whole device pixels: at a device pixel ratio of 1.5 it is two device
pixels wide, and everything is a third larger. Use the same pixels for a size of your own:

```dart
SizedBox(
  width: WinXpGrid.of(context).size(120),
  child: WinXpTextField(controller: title),
)
```

`WinXpThemeData.pixelSize` makes every pixel larger, and the letters with it.

## Components

| Group | Components |
|---|---|
| Windows | window, dialog, message box, task bar with a start button and its menu |
| Actions | button, icon button, link, chip, tool bar |
| Menus | menu bar, menu of a button, context menu |
| Inputs | text field, number field, search field, date field, time field, calendar, checkbox, radio buttons, switch, drop-down list, combobox, slider |
| Data | list box, list with rows, table with columns to sort and resize, tree, bar chart, avatar |
| Conversation | chat bubble, work mark |
| Status | status bar, progress bar, step progress, skeleton, status view, toast, tooltip |
| Layout | side with folding boxes, card, section header, group box, tabs, split view, scroll area, scroll bar, divider |

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

This is the first version, for a mouse and a keyboard. The design for phones comes next, then more components and a
documentation site with each of them live.

## Licence

BSD 3-Clause. Its typeface, WinXp Sans, was drawn for this package and comes under the same licence. Window titles are in
Fira Sans and the word on the start button and the name in its menu in Libre Franklin, both under the SIL Open Font License 1.1, which is in
`THIRD_PARTY_NOTICES`.

This package is not made by Microsoft and has no connection with it. Windows is a trademark of Microsoft. No picture, sound, font or code of the
original system is in it: everything is drawn anew.
