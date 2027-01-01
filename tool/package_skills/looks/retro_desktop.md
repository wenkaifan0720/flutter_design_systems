---
look: retro_desktop
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the retro_desktop_ui package, the Retro Desktop design system: which component to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on retro_desktop_ui or imports
  package:retro_desktop_ui/retro_desktop_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  RetroDesktopTextTheme: theme.textTheme.body
  RetroDesktopColors: theme.colors.textSecondary
  RetroDesktopSpacing: RetroDesktopSpacing.s12
  RetroDesktopTone: RetroDesktopTone.warning
  RetroDesktopGlyphs: Icon(RetroDesktopGlyphs.folder)
width: >-
  A window is as wide as its columns on the desktop; a form in one is at most 760 wide.
texts:
  class: RetroDesktopLocalizations
  extended: RetroDesktopLocalizationsEn
  change: noData
  to: No files yet
---

## Intro

Retro Desktop makes an app look like a desktop of the late 1990s: grey windows with striped title bars on a patterned
background, raised buttons with light and dark edges, white panels for what is read and written, a font made of pixels for
titles and buttons, and an easy one for text.

## Set up

```sh
flutter pub add retro_desktop_ui
```

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    title: 'Tapes',
    debugShowCheckedModeBanner: false,
    home: TapesPage(),
  ),
);
```

`RetroDesktopApp` is the whole app: light and dark mode, the desktop, toasts, scroll bars and the texts of all
components. Put no other app widget around it. For a brand colour give it two themes:
`RetroDesktopThemeData.from(primary: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`.

Icons are `Icon(RetroDesktopGlyphs.folder)`. For one it lacks, run `flutter pub add lucide_icons_flutter` and use
`LucideIcons`.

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
  int place = 0;

  Future<void> _takeBack(String tape) async {
    final sure = await showRetroDesktopDialog<bool>(
      context,
      builder: (context) => RetroDesktopDialog(
        title: const Text('Take back'),
        message: Text('Is “$tape” back on its shelf?'),
        actions: const [
          RetroDesktopDialogAction(Text('Cancel'), value: false),
          RetroDesktopDialogAction(
            Text('It is back'),
            value: true,
            isDefaultAction: true,
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => back.add(tape));
    showRetroDesktopSnackBar(context, '“$tape” is back on its shelf');
  }

  @override
  Widget build(BuildContext context) => RetroDesktopAppShell(
    brand: 'Tape library',
    destinations: const [
      RetroDesktopNavItem(
        label: 'Loans',
        short: 'Loans',
        icon: Icon(RetroDesktopGlyphs.folder),
      ),
      RetroDesktopNavItem(
        label: 'Shelves',
        short: 'Shelves',
        icon: Icon(RetroDesktopGlyphs.listChecks),
      ),
      RetroDesktopNavItem(
        label: 'People',
        short: 'People',
        icon: Icon(RetroDesktopGlyphs.contacts),
      ),
    ],
    selectedIndex: place,
    onDestinationSelected: (next) => setState(() => place = next),
    body: RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Loans')),
      body: _desk(),
    ),
  );

  Widget _desk() => RetroDesktopDesktop(
    active: 'On loan',
    tiles: [
      RetroDesktopWindowColumn(
        span: 7,
        windows: [
          RetroDesktopWindow(
            title: const Text('On loan'),
            icon: const Icon(RetroDesktopGlyphs.folder),
            toolbar: RetroDesktopToolbar(
              children: [
                RetroDesktopButton(
                  const Text('Lend a tape'),
                  isDefaultAction: true,
                  onPressed: () {},
                ),
                RetroDesktopButton(
                  const Text('Print the list'),
                  onPressed: () {},
                ),
              ],
            ),
            status: [Text('${loans.length - back.length} tapes out')],
            child: RetroDesktopWell(
              child: RetroDesktopList(
                children: [
                  for (final (tape, who, due) in loans)
                    RetroDesktopListTile(
                      leading: const Icon(RetroDesktopGlyphs.microphone),
                      title: Text(tape),
                      subtitle: Text(who),
                      trailing: RetroDesktopTag(
                        Text(back.contains(tape) ? 'Back' : due),
                      ),
                      onPressed: back.contains(tape)
                          ? null
                          : () => _takeBack(tape),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      const RetroDesktopWindowColumn(
        span: 5,
        windows: [
          RetroDesktopWindow(
            title: Text('Lent this week'),
            icon: Icon(RetroDesktopGlyphs.calendar),
            child: RetroDesktopDayBars(
              semanticLabel: 'Tapes lent on each day of this week',
              values: [4, 7, 3, 9, 6],
              labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            ),
          ),
          RetroDesktopWindow(
            title: Text('The shelves'),
            icon: Icon(RetroDesktopGlyphs.listChecks),
            child: RetroDesktopStats([
              ('Tapes', '412', null),
              ('Shelves', '9', null),
              ('Missing', '2', null),
            ]),
          ),
        ],
      ),
    ],
  );
}
```

- `RetroDesktopDesktop` puts its windows into 12 columns from 1024 wide: give each `RetroDesktopWindowColumn` its share
  as `span:`, together 12. On a phone the windows are below each other, the active one first. It scrolls by itself: put
  no `ListView` or `SingleChildScrollView` around it.
- Name the window the page is about in `active:` of `RetroDesktopDesktop`, by its title. Only that one has the striped bar.
- Give `RetroDesktopScaffold` its `appBar:` even where you see no bar: it has the title of the page's window when `body:`
  is no `RetroDesktopDesktop`, and the back button of a page that was pushed.
- The buttons of a window go into its `toolbar:` and its counts into its `status:`, both on `RetroDesktopWindow`. There
  is no floating button.
- `RetroDesktopAppShell` has the app's navigation: a bar at the bottom of a phone, and the menu bar at the top from 1024
  wide. With `RetroDesktopAppShell.branches` each destination keeps its own pages.
- On a computer fields are 34 high; on a phone and a tablet they are 40 high. That comes by itself. Set `device: RetroDesktopDevice.mobile` on `RetroDesktopApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(RetroDesktopPageRoute<void>(builder: (context) => const TapesPage()))`. The
  back button comes by itself.
- A form is checked when it is sent: put a `RawForm` around the page, give `RetroDesktopTextField` a `validator:`, and
  let the button, in a `Builder` of its own, call `RawForm.of(context).submit()`. Each error is then shown at its field,
  and the first of them gets the focus.

## Choices

| A section of a page | a `RetroDesktopWindow` in a `RetroDesktopWindowColumn` | a `RetroDesktopCard` directly on the desktop |
| Rows people read or press | `RetroDesktopListTile` in a `RetroDesktopList` in a `RetroDesktopWell`, or a `RetroDesktopListTable` where they have columns | rows on the window's grey |
| A page of settings | a `RetroDesktopGroupBox` for each subject, with `RetroDesktopSwitchRow`, `RetroDesktopCheckRow` or a `RetroDesktopSelect` in it | a window for each setting |
| Fields of a form | `RetroDesktopTextField` in a `RawForm`, its buttons at the bottom of the window | a dialog for each field |
| Several options of a list | `RetroDesktopCheckboxGroup` in a `RetroDesktopWell` | `RetroDesktopChip` |
| Folders and files | `RetroDesktopFolderGrid`, `RetroDesktopFileGrid` | a `RetroDesktopCard` for each |
| Commands on one thing | `RetroDesktopMenuAnchor` from its button, or a right click | buttons on every row |
| All commands of a large app | `RetroDesktopMenuBar` | `RetroDesktopToolbar` with twenty tools |
| Facts at the bottom of the desktop (synced, the time) | `RetroDesktopDeskStrip` | a `RetroDesktopBanner` |

## Rules

Each rule has a way to check it.

1. **Every section of a page is a window.** It has a title, an icon and, where there is something to count, a line in
   `status:` of `RetroDesktopWindow`. Only a `RetroDesktopDeskIcon` is directly on the desktop. Text outside a window has
   the colour for the desktop, white in light mode: on a background of your own, set its colour too.
   *Check: no text and no control is directly on the desktop's pattern, and no `ColoredBox` replaces a window.*
2. **One active window.** `active:` of `RetroDesktopDesktop` names it. *Check: one striped title bar on the page.*
3. **White for content, grey for controls.** Text to read, rows and fields are on a white panel: put text and a
   `RetroDesktopList` into a `RetroDesktopWell`; tables and fields have one already. Buttons, labels and numbers are on the
   window's grey. *Check: no paragraph and no list on the grey, no button on a white panel.*
4. **One main button.** `isDefaultAction: true` on `RetroDesktopButton` marks the button that Enter presses, one in a
   window with buttons and only in the active one; in a dialog it is on a `RetroDesktopDialogAction`, at the end of the
   row. Buttons beside each other have the same height and their labels on one line. *Check: at most one can be seen; an open dialog counts as a
   page of its own.*
5. **Edges, not shadows.** What is raised can be pressed, and what is set in has something in it. The components draw
   both; for a panel of your own, use a `RetroDesktopSurface` or a `RetroDesktopWell`. *Check: no `BoxShadow`, `BorderRadius`, `Gradient` or `Opacity` in the
   app, and nothing raised that can't be pressed.*
6. **Groups with a title.** Controls that belong together are in a `RetroDesktopGroupBox`.
   *Check: no group box in a group box, and no group of controls without a title.*
7. **Nothing slides.** Windows, menus and pages open at once. *Check: no `AnimatedContainer`, `SlideTransition` or
   `AnimatedOpacity`; while something loads, there is a `RetroDesktopCircularProgressIndicator`.*
8. **Two fonts.** Titles, buttons and menus have the pixel font by themselves; for text use `theme.textTheme.body`,
   `theme.textTheme.read` for a long one, `theme.textTheme.note` for a small one, and `theme.textTheme.figure` for numbers
   in a column. *Check: no `TextStyle(`, and no sentence in the pixel font.*
9. **The accent colour is for the main button and for what is chosen.** A state is a word in a `RetroDesktopTag` or a
   `RetroDesktopFlag`, with an icon where it matters. *Check: no row, title or window has a colour only as decoration.*
10. **The same spaces everywhere.** `RetroDesktopSections` spaces what is in a window; between things in a row use
    `RetroDesktopSpacing.s8`. A form is one window of `span: 7` on `RetroDesktopWindowColumn` or less, never the whole
    desktop. *Check at 1440: no field is wider than 760, and no other number in a `SizedBox` or the `spacing:` of a `Row`.*

## Never

- No card grids, no large pictures behind text, no round avatars in rows.
- No swiping a row aside, no pulling to refresh, no floating button: desktops of that time had none of them.
- No jokes about old computers in the texts: no fake errors, no "loading…" that isn't true.

## Check

- [ ] The ten rules above, each with its check.

## Theme

context.retroDesktopTheme

## App in the test

## More parts

### Page
- RetroDesktopApp: The whole app, with light and dark mode, the desktop and toasts.
- RetroDesktopScaffold: A page with its bar and its windows.
- RetroDesktopDesktop: A page of several windows.
- RetroDesktopWindow: A window with a title bar; each section of a page is one.
- RetroDesktopWindowColumn: Windows below each other in a column of the desktop.
- RetroDesktopWell: The white panel for what is read and written.
- RetroDesktopPageRoute: Opens a page with the `Navigator`.
- RetroDesktopNavItem: A page of the app's navigation.
- RetroDesktopDeskIcon: An icon on the desktop that opens something.
- RetroDesktopSurface: A raised panel, for something of your own that can be pressed.
- RetroDesktopFlag: A black label for what can't wait.
- RetroDesktopDeskStrip: Small facts at the bottom of a desktop.

### Rows and forms
- RetroDesktopGroupBox: A frame with a title around controls in a window.
- RetroDesktopFieldset: Several fields with one title, one help text and one error.
- RetroDesktopSwitchRow: A switch with its label.
- RetroDesktopCheckRow: A checkbox with its label.
- RetroDesktopPopupButton: A button that shows what is chosen, and opens a list of your own.
- RetroDesktopDateField: A field for a day.
- RetroDesktopList: Rows below each other, with lines between them.
- RetroDesktopListTable: A list with columns, such as the files of a folder.
- RetroDesktopTaskRow: A task with a checkbox and when it is due.
- RetroDesktopSections: What is in a window, with the same space between.
- RetroDesktopHoldToConfirm: A button that is held, for what can't be undone.

### Numbers and files
- RetroDesktopStats: Three or four large numbers beside each other.
- RetroDesktopFigureHero: The one number a page is about, with what it means.
- RetroDesktopDayBars: A bar for each of a few days, with its number above it.
- RetroDesktopThumbGauge: A bar that shows how much of something is used.
- RetroDesktopFolderGrid: Folders as icons.
- RetroDesktopFileGrid: Files as icons.
- RetroDesktopTreeBars: Names with a bar for the share of each.

### Over the page
- showRetroDesktopDialog: Opens a dialog and returns what it was closed with.
- RetroDesktopDialogAction: A button of a dialog, with what it returns.
- RetroDesktopAlert: A message in a page with an icon and buttons.
- showRetroDesktopBottomSheet: Opens a sheet.
