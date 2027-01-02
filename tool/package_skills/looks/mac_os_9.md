---
look: mac_os_9
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the mac_os_9_ui package, the Mac OS 9 design system: which component to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on mac_os_9_ui or imports
  package:mac_os_9_ui/mac_os_9_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  MacOs9TextTheme: theme.textTheme.body
  MacOs9Colors: theme.colors.secondaryText
  MacOs9Tone: MacOs9Tone.caution
  MacOs9Icons: MacOs9Icon(MacOs9Icons.add)
width: >-
  Lists and tables fill their window from edge to edge; a form in one is at most 560 wide and begins at the start side.
---

## Intro

Mac OS 9 makes an app look like a computer of the late 1990s: grey windows with striped title bars, rounded buttons that turn
dark when they are pressed, letters made of pixels, and one light violet on what is chosen. Everything is drawn on whole
pixels, and nothing slides or fades.

## Set up

```sh
flutter pub add mac_os_9_ui
```

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(
  const MacOs9App(
    title: 'Tapes',
    debugShowCheckedModeBanner: false,
    home: TapesPage(),
  ),
);
```

`MacOs9App` is the whole app: light and dark mode after the device, toasts, scroll bars and the texts of all components. Put no
other app widget around it. Another accent is a light colour of the brand:
`MacOs9ThemeData(colors: MacOs9Colors.light(accent: MacOs9Accent.from(…)))` as `theme:`, and the same with
`MacOs9Colors.dark` as `darkTheme:`.

Icons are `MacOs9Icon(MacOs9Icons.add)`. One it lacks is drawn as rows of letters, `MacOs9Icon(MacOs9IconData([…]))`.

## A page

```dart
class TapesPage extends StatefulWidget {
  const TapesPage({super.key});

  @override
  State<TapesPage> createState() => _TapesPageState();
}

class _TapesPageState extends State<TapesPage> {
  static const loans = [
    ('Night train', 'Ines, since 3 March', 'Due today'),
    ('Harbour songs', 'Tom, since 1 March', 'Due Friday'),
    ('Field recordings 2', 'Mara, since 28 February', 'Due 14 March'),
  ];

  final back = <String>{};

  Future<void> _takeBack(String tape) async {
    final sure = await showMacOs9Dialog<bool>(
      context: context,
      isAlert: true,
      builder: (context) => MacOs9Alert(
        message: Text('Is “$tape” back on its shelf?'),
        detail: const Text('Its reader gets a note.'),
        actions: [
          MacOs9Button(
            isCancel: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          MacOs9Button(
            isDefault: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('It is back'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => back.add(tape));
    showMacOs9Toast(context, Text('“$tape” is back on its shelf'));
  }

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9SectionHeader(
          title: const Text('On loan'),
          trailing: Text('${loans.length - back.length} tapes'),
        ),
        MacOs9List(
          semanticLabel: 'Tapes on loan',
          children: [
            for (final (tape, who, due) in loans)
              MacOs9ListTile(
                title: Text(tape),
                description: Text(who),
                trailing: Text(back.contains(tape) ? 'Back' : due),
                onPressed: back.contains(tape) ? null : () => _takeBack(tape),
              ),
          ],
        ),
      ],
    );
    const shelves = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9SectionHeader(
          title: Text('Shelves'),
          trailing: Text('371 of 412 tapes'),
        ),
        MacOs9ProgressBar(
          semanticLabel: 'Tapes on their shelves',
          value: 371 / 412,
        ),
      ],
    );
    return MacOs9Scaffold(
      appBar: MacOs9AppBar(
        title: const Text('Loans'),
        actions: [
          MacOs9IconButton(
            icon: const MacOs9Icon(MacOs9Icons.add),
            semanticLabel: 'Lend a tape',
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
                  const Expanded(child: shelves),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: grid.size(18),
                children: [list, shelves],
              ),
      ),
    );
  }
}
```

- A page is a `MacOs9Scaffold` with its title and its acts in a `MacOs9AppBar`. There is no floating button.
- Two to five main places: `MacOs9Scaffold.branches` with a page for each. They are tabs at the bottom of a phone, a column of
  icons from 600 wide, and have their names from 1000.
- A tool for a desktop may have windows instead: a `MacOs9MenuBar` across the top and under it a `Stack` with a
  `MacOs9Window` in a `Positioned.fromRect` for each. The app keeps the `place:` of a window and changes it in
  `onPlaceChanged:`. `isActive: false` marks the ones behind.
- On a computer a button is 20 high, on a phone and a tablet 40, with larger letters. That comes by itself. Set
  `device: MacOs9Device.mobile` on `MacOs9App` only for a till or a screen on a wall.
- Sizes of your own are in Mac OS 9's pixels: `MacOs9Grid.of(context).size(12)`.
- Another page: `Navigator.of(context).push(MacOs9PageRoute<void>(builder: (context) => const TapesPage()))`. The back
  button comes by itself.
- A form is a `MacOs9Defaults` around the fields and the buttons: Return then presses the `MacOs9Button`
  with `isDefault: true`, Escape the one with `isCancel: true`. Check the values when it is sent, and give each `MacOs9TextField` its `errorText:`.

## Choices

| A section of a page | a `MacOs9SectionHeader` over a `MacOs9List`, or a `MacOs9GroupBox` around controls | a `MacOs9Card` around every section |
| Rows people read or press | `MacOs9ListTile` in a `MacOs9List` | rows on the grey |
| Records with the same facts | `MacOs9Table` with a `MacOs9TableColumn` for each fact; on a phone a `MacOs9List` | a `MacOs9Card` for each record |
| Folders, and what is in them | `MacOs9Tree` with a `MacOs9TreeController` | `MacOs9Disclosure` in `MacOs9Disclosure` |
| A page of settings | a `MacOs9GroupBox` for each subject, with `MacOs9Checkbox`, `MacOs9Select` and `MacOs9Field` in it | a window for each setting |
| A control without a label of its own | `MacOs9Field` around it, in a form with the same `labelWidth:` on all | a `Text` beside it |
| All commands of an app on a desktop | `MacOs9MenuBar` | `MacOs9Toolbar` with twenty tools |
| A command on a row | `MacOs9ContextMenu` around the list, and the same command in a menu | buttons on every row |
| A question that must be answered | `showMacOs9Dialog` with a `MacOs9Alert` | `showMacOs9BottomSheet` |
| What a control means, for who wants to know | `MacOs9HelpButton` | a sentence under every control |
| A tool that is on or off | `MacOs9BevelButton` with `isSelected:` | `MacOs9Switch` |

## Rules

Each rule has a way to check it.

1. **Grey holds, white is read.** Buttons and labels are on the grey of a page or a window; rows, tables and fields bring a
   light panel of their own. *Check: no `MacOs9Button` lies on a list, and no list is put in a `MacOs9Card`.*
2. **One button with a ring.** `isDefault: true` on `MacOs9Button` is what Return presses, one in a page or dialog. It stands at
   the end of its row, Cancel before it. *Check: at most one ring can be seen; an open dialog counts as a page of its own.*
3. **A group has a name.** Controls that belong together are in a `MacOs9GroupBox` with a `label:`. *Check: no group box
   without a label, and none in another.*
4. **Buttons say what they do.** A verb, and three dots where a dialog asks for more: “Save”, “Print…”. *Check: read each
   button alone; no “OK” under a question.*
5. **The accent is for what is chosen.** A row, a slider, a bar that fills. *Check: no title, label or surface has it as
   decoration.*
6. **Whole pixels.** Each size and space goes through `MacOs9Grid.of(context).size`. *Check: no other number in a `SizedBox`, a
   `Padding` or the `spacing:` of a `Row` or `Column`, and no `Transform` that turns or scales.*
7. **Flat.** Components draw their own edges of light and dark lines. *Check: no `BoxShadow`, `BorderRadius`, `Gradient` or
   `Opacity` in the app.*
8. **Nothing slides.** What opens is there at once. *Check: no `AnimatedContainer`, `SlideTransition` or `AnimatedOpacity`.*
9. **Text styles by role.** `theme.textTheme.body` for labels and buttons, `theme.textTheme.list` to read,
   `theme.textTheme.caption` in `theme.colors.secondaryText` for what explains, `theme.textTheme.heading` for a title.
   *Check: no `TextStyle(`, and no `fontSize`.*
10. **Even spaces.** 12 round a page and between buttons, 8 between a control and the next, 18 between sections.
    *Check: no other number in `size(`.*

## Never

- No card grids, no large pictures behind text, no round avatars.
- No jokes about old computers in the texts: no fake errors, no “loading…” that isn't true.
- No name, sign or picture of a company whose computers looked like this.

## Check

- [ ] The ten rules above, each with its check.
- [ ] On a desktop: open each menu with the mouse held down, and press Return and Escape in each dialog.

## Theme

MacOs9Theme.of(context)

## App in the test

## More parts

### Page
- MacOs9App: The whole app, with light and dark mode and toasts.
- MacOs9PageRoute: Opens a page with the `Navigator`.
- MacOs9Destination: One of the main places of the app.
- MacOs9Window: A window that moves, collapses and changes its size.
- MacOs9Icon: An icon, drawn in whole pixels.
- MacOs9Grid: Turns a size in Mac OS 9's pixels into logical ones.

### Buttons
- MacOs9BevelButton: A square button, for a tool or a picture.
- MacOs9HelpButton: A round button with a question mark.

### Rows and forms
- MacOs9GroupBox: A frame with a name around controls.
- MacOs9Defaults: Has Return and Escape press the buttons of a form.
- MacOs9ListBox: A list to choose one or several rows from, with a scroll bar of its own.
- MacOs9DateField: A field for a day.
- MacOs9HoldToConfirm: A button that is held, for what can't be undone.

### Over the page
- showMacOs9Dialog: Opens a dialog and returns what it was closed with.
- MacOs9Alert: A question with a sign and its buttons.
- MacOs9ContextMenu: Commands with the right button or a long press.
