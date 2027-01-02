# windows_95_ui

A design system for Flutter in the style of Windows 95 and 98: grey windows, edges of light and shadow one pixel wide, and
letters made of pixels. Every line is a whole number of device pixels, so it is sharp on every screen. It suits tools and
games that want that time's look with a mouse and a keyboard.

On a phone the letters and the controls are larger, and there are components for its pages, such as a bar with the main pages and
lists with two lines in a row. In light and in dark mode: an app follows the device, or takes the `brightness` you give it.

## A first app

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(const Win95App(title: 'Books', home: BooksPage()));

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) => Win95Window(
    title: const Text('Books'),
    child: Center(
      child: Win95Button(
        onPressed: () => showWin95Dialog<void>(
          context: context,
          builder: (context) => Win95MessageBox(
            title: const Text('Books'),
            message: const Text('Middlemarch is on the shelf.'),
            actions: [
              Win95Button(
                isDefault: true,
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        ),
        child: const Win95AccessText('&Find a Book'),
      ),
    ),
  );
}
```

The letter after an `&` is underlined, and Alt with that letter presses the button. `Win95App` takes the place of
`MaterialApp`. To keep your `MaterialApp`, put a `Win95Host` round its pages in its `builder`.

## The year and the size

Windows 95 and Windows 98 differ in small things, such as how a menu opens and whether a title bar has a gradient.
`Win95ThemeData.year` chooses one, the later one by default. `pixelSize` makes every pixel larger, and the letters
with it:

```dart
Win95App(
  theme: Win95ThemeData(year: Win95Year.y1995, pixelSize: 2),
  home: const BooksPage(),
)
```

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, link, tool bar with its buttons, menu of a button, menu bar, context menu |
| Inputs | text field with its menu, its handles and its magnifier, search field, number field, date field, calendar for a day or a range, time field, combo box, drop-down list, checkbox, radio buttons, switch, slider, chip |
| Lists | list box, list with rows of two lines, table, tree, picture of a person or an agent, chat bubble |
| Windows | window, dialog, message box, bottom sheet, tabs, group box, split view, status bar, divider, scroll area, scroll bar |
| Pages | title bar of a page, navigation bar, section header, card, empty page |
| Feedback | progress bar, tooltip, toast, placeholder while something loads, steps of a longer task, sign for the state of some work |
| Charts | columns |

## From a phone to a desktop

On a desktop an app is a `Win95Window`, and it needs no other scaffold. On a phone it is a page: a `Column` with a
`Win95AppBar`, the content, and a `Win95NavigationBar` if there are several main pages. Change from one to the other at
a width of 600, where a table or two panes side by side begin to have room:

```dart
@override
Widget build(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600 ? _page() : _window();
```

Keep what the user has chosen in the `State` above both, so that it stays when a tablet is turned. Each part of the window has one
on the page that does the same:

| In the window | On the page |
|---|---|
| Menu bar, tool bar | the buttons of the `Win95AppBar`, and a `Win95Menu` for the rest |
| Tree at the side | `Win95NavigationBar`, and a page for each branch |
| `Win95Table` | `Win95List`, with the second column as the `description` of a row |
| `Win95Dialog` with a form | a page of its own, with a `Win95PageRoute` |
| `Win95MessageBox` | the same |
| Status bar | the `trailing` text of a `Win95SectionHeader` |

The width chooses the layout only. How large the letters and the buttons are follows from the finger or the mouse, so a
tablet has the window with large controls. The package's example changes in this way.

## A task bar

For a part of your own, `Win95Paint` draws in whole pixels, with the same edges that the components have. This is the button of a
window in a task bar, which stays down while its window is in front:

```dart
@override
Widget build(BuildContext context) {
  final Win95ThemeData(:colors, :textTheme) = Win95Theme.of(context);
  final px = Win95Grid.of(context).size;
  // A finger needs more room than a mouse.
  final (height, top) = Win95Theme.isTouched(context) ? (40, 10) : (22, 4);
  return RawButton(
    selected: isActive,
    onPressed: onPressed,
    builder: (context, states, _) {
      final isDown = isActive || states.contains(WidgetState.pressed);
      final edge = isDown ? Win95Edge.pressed : Win95Edge.button;
      final shift = isDown ? 1 : 0;
      return Win95Paint(
        minSize: (160, height),
        painter: (canvas) {
          final Win95Canvas(width: w, height: h) = canvas;
          if (isActive) canvas.chequer(0, 0, w, h, colors.face, colors.light);
          canvas.edge(edge, colors);
        },
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: px(4 + shift),
            top: px(top + shift),
            end: px(4),
            bottom: px(4),
          ),
          child: Text(
            name,
            style: isActive ? textTheme.title : textTheme.body,
          ),
        ),
      );
    },
  );
}
```

The whole bar is in the package's example.

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

This is the first version. Next come a data grid, a schedule, more date pickers and a documentation site with each component
live.

## Licence

BSD 3-Clause. Its typeface, Win95 Sans, was drawn for this package and comes under the same licence, but for the larger sizes
for a finger: those are Liberation Sans, redrawn in whole pixels, under the SIL Open Font License 1.1 in
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

This package is not made by Microsoft and has no connection with it. Windows is a trademark of Microsoft. No picture, sound, font or code of the
original system is in it: everything is drawn anew.
