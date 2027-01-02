---
look: windows_95
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the windows_95_ui package, the Windows 95 design system: which component to use
  for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on windows_95_ui or imports
  package:windows_95_ui/windows_95_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  Win95TextTheme: theme.textTheme.body
  Win95Colors: theme.colors.secondaryText
  Win95Tone: Win95Tone.caution
  Win95Icons: Win95Icon(Win95Icons.add)
  Win95Pictures: Win95Picture(Win95Pictures.folder)
width: >-
  Lists and tables fill their window from edge to edge; a form in one is at most 480 wide and begins at the start side.
hand: >-
  A mouse shows it over a `Win95Link` alone, and an arrow over everything else. Where you make something to press with `RawButton`,
  set its `mouseCursor:` to `SystemMouseCursors.basic`.
---

## Intro

Windows 95 makes an app look like a computer of the middle 1990s: grey windows with a dark blue title bar, buttons that stand
out by one pixel of light and one of shadow, white lists and fields that lie deeper, and letters made of pixels. Everything
is drawn on whole pixels, and only menus move: they slide open.

## Set up

```sh
flutter pub add windows_95_ui
```

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(
  const Win95App(
    title: 'Repairs',
    debugShowCheckedModeBanner: false,
    home: RepairsPage(),
  ),
);
```

`Win95App` is the whole app: light and dark mode after the device, toasts, scroll bars and the texts of all components. Put no
other app widget around it. Another accent is a dark colour of the brand:
`Win95ThemeData(colors: const Win95Colors.light().withAccent(…))` as `theme:`, and the same with `Win95Colors.dark` as
`darkTheme:`.

Icons are `Win95Icon(Win95Icons.add)`, in one colour beside words. `Win95Picture(Win95Pictures.folder)` has several colours and is
32 pixels wide, for a message box or an empty page. One that is missing is drawn as rows of letters:
`Win95Icon(Win95IconData([…]))`.

## A page

```dart
class RepairsPage extends StatefulWidget {
  const RepairsPage({super.key});

  @override
  State<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends State<RepairsPage> {
  static const bikes = [
    ('Blue touring bike', 'Ines, new chain', 'Due today'),
    ('Cargo bike', 'Tom, rear brake', 'Due Friday'),
    ('Child’s bike', 'Mara, flat tyre', 'Due 14 March'),
  ];

  final pickedUp = <String>{};

  Future<void> _handOver(String bike) async {
    final sure = await showWin95Dialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => Win95MessageBox(
        title: const Text('Hand Over'),
        message: Text('Has the owner picked up “$bike”?'),
        actions: [
          Win95Button(
            isDefault: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Win95AccessText('&Yes'),
          ),
          Win95Button(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Win95AccessText('&No'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => pickedUp.add(bike));
    showWin95Toast(context, Text('“$bike” is with its owner'));
  }

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95SectionHeader(
          title: const Text('In repair'),
          trailing: Text('${bikes.length - pickedUp.length} bikes'),
        ),
        Win95List(
          semanticLabel: 'Bikes in repair',
          children: [
            for (final (bike, work, due) in bikes)
              Win95ListTile(
                title: Text(bike),
                description: Text(work),
                trailing: Text(pickedUp.contains(bike) ? 'Picked up' : due),
                onPressed: pickedUp.contains(bike)
                    ? null
                    : () => _handOver(bike),
              ),
          ],
        ),
      ],
    );
    const week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95SectionHeader(
          title: Text('This week'),
          trailing: Text('26 of 40 hours'),
        ),
        Win95ProgressBar(
          semanticLabel: 'Hours of this week that are taken',
          value: 26 / 40,
        ),
      ],
    );
    return Win95Scaffold(
      appBar: Win95AppBar(
        title: const Text('Repairs'),
        actions: [
          Win95IconButton(
            icon: const Win95Icon(Win95Icons.add),
            semanticLabel: 'Take in a bike',
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(grid.size(12)),
        child: MediaQuery.sizeOf(context).width >= 1024
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: grid.size(12),
                children: [
                  Expanded(flex: 2, child: list),
                  const Expanded(child: week),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: grid.size(16),
                children: [list, week],
              ),
      ),
    );
  }
}
```

- A page is a `Win95Scaffold` with its title and its acts in a `Win95AppBar`. There is no floating button.
- Two to five main places: `Win95Scaffold.branches` with a page for each. They are tabs at the bottom of a phone, a column of
  buttons from 600 wide, and a list with their names from 1000.
- A tool for a desktop may have windows instead: a `Stack` on `theme.colors.desktop` with a `Win95Window` in a
  `Positioned.fromRect` for each. A window has its own `menuBar:`, `toolbar:` and `statusBar:`. The app keeps the `place:` of a
  `Win95Window` and changes it in `onPlaceChanged:`. `isActive: false` marks the ones behind.
- On a computer a button is 23 high, on a phone and a tablet 40, with larger letters. That comes by itself. Set
  `device: Win95Device.mobile` on `Win95App` only for a till or a screen on a wall.
- Sizes of your own are in Windows 95's pixels: `Win95Grid.of(context).size(12)`.
- Another page: `Navigator.of(context).push(Win95PageRoute<void>(builder: (context) => const RepairsPage()))`. The back button
  comes by itself.
- A form is a `Win95Dialog` on a desktop and a page of its own on a phone. Return presses the `Win95Button` with
  `isDefault: true`, Escape closes the dialog. Check the values when it is sent, and give each `Win95TextField` its `errorText:`.
- The letter after an `&` in a `Win95AccessText`, in a field's label and in a menu is underlined, and Alt with it presses the button
  or goes to the field.

## Choices

| A section of a page | a `Win95SectionHeader` over a `Win95List`, or a `Win95GroupBox` around controls | a `Win95Card` around every section |
| Rows people read or press | `Win95ListTile` in a `Win95List` | rows on the grey |
| Records with the same facts | `Win95Table` with a `Win95TableColumn` for each fact; on a phone a `Win95List` | a `Win95Card` for each record |
| Folders, and what is in them | `Win95Tree` with a `Win95TreeController` | `Win95Disclosure` in `Win95Disclosure` |
| A page of settings | a `Win95GroupBox` for each subject, with `Win95Checkbox`, `Win95Select` and `Win95Field` in it | a window for each setting |
| A control without a label of its own | `Win95Field` around it, in a form with the same `labelWidth:` on all | a `Text` beside it |
| All commands of a window on a desktop | `Win95MenuBar`, and the five that are used most in a `Win95Toolbar` | a `Win95Toolbar` with twenty tools |
| A command on a row | `Win95ContextMenu` around the list, and the same command in a menu | buttons on every row |
| A question that must be answered | `showWin95Dialog` with a `Win95MessageBox` | `showWin95BottomSheet` |
| How many, how far, who is signed in, in a window | a `Win95StatusPane` for each in a `Win95StatusBar` | a row of `Win95Tag` |
| A tool that is on or off | `Win95ToolButton` with `isSelected:` | `Win95Switch` |

## Rules

Each rule has a way to check it.

1. **Grey holds, white is read.** Buttons and labels are on the grey of a page or a window; rows, tables and fields are white
   and lie deeper. *Check: no `Win95Button` lies on a list, and no list is put in a `Win95Card`.*
2. **One button with a black frame.** `isDefault: true` on `Win95Button` is what Return presses, one in a window or dialog. It is the first
   of its row, and Cancel comes after it. *Check: at most one such frame can be seen; an open dialog counts as a window of its own.*
3. **A group has a name.** Controls that belong together are in a `Win95GroupBox` with a `label:`. *Check: no group box
   without a label, and none in another.*
4. **Buttons answer.** A question has Yes and No, a form OK and Cancel, everything else a verb, with three dots where a dialog
   asks for more: “Print…”. *Check: read the message and then each button; no “OK” under a question.*
5. **Alt reaches everything.** Every button, field and menu of a window has an `&` in its label, except OK and Cancel. *Check: no
   letter stands twice behind an `&` in one window.*
6. **Dark blue is the title bar and what is chosen.** *Check: no label, panel or icon has it as decoration.*
7. **Whole pixels.** Each size and space goes through `Win95Grid.of(context).size`. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`, and no `Transform` that turns or scales.*
8. **Edges, not shadows.** Components draw their own edges of light and dark lines. *Check: no `BoxShadow`, `BorderRadius`,
   `Gradient` or `Opacity` in the app, and no `AnimatedContainer` or `AnimatedOpacity`.*
9. **One size of letters.** `theme.textTheme.body` for nearly everything, `theme.textTheme.title`, which is bold, for a row with news,
   `theme.textTheme.caption` in `theme.colors.secondaryText` for what explains. *Check: no `TextStyle(`, and no `fontSize`.*
10. **Even spaces.** 12 round a page and between panes, 8 between a control and the next, 16 between sections. *Check: no other
    number in `size(`.*

## Never

- No card grids, no large pictures behind text, no round avatars, no large titles.
- No jokes about old computers in the texts: no fake errors, no blue screens, no “loading…” that isn't true.
- No name, sign, sound or picture of the company whose system looked like this, also not on a Start button.

## Check

- [ ] The ten rules above, each with its check.
- [ ] On a desktop: open each menu with the mouse held down, press each letter with Alt, and press Return and Escape in each
      dialog.

## Theme

Win95Theme.of(context)

## App in the test

## More parts

### Page
- Win95App: The whole app, with light and dark mode and toasts.
- Win95Host: Brings the theme and the toasts into an app that stays a `MaterialApp`.
- Win95PageRoute: Opens a page with the `Navigator`.
- Win95Destination: One of the main places of the app.
- Win95Window: A window that moves and changes its size.
- Win95StatusBar: The line at the foot of a window, in panes.
- Win95Icon: An icon in one colour, drawn in whole pixels.
- Win95Picture: A picture in several colours, drawn in whole pixels.
- Win95Grid: Turns a size in Windows 95's pixels into logical ones.

### Buttons
- Win95ToolButton: A flat button of a tool bar, which rises under the mouse.
- Win95HelpButton: A small button with a question mark.

### Rows and forms
- Win95GroupBox: A frame with a name around controls.
- Win95AccessText: A label with an underlined letter for the Alt key.
- Win95ListBox: A list to choose one or several rows from, with a scroll bar of its own.
- Win95DateField: A field for a day.
- Win95HoldToConfirm: A button that is held, for what can't be undone.

### Over the page
- showWin95Dialog: Opens a dialog and returns what it was closed with.
- Win95MessageBox: A question with a picture and its buttons.
- Win95Dialog: A window with a form and its buttons.
- Win95ContextMenu: Commands with the right button or a long press.
