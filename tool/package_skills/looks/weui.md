---
look: weui
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the we_design_ui package, the WeUI design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on we_design_ui or imports
  package:we_design_ui/we_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
systemTypeface: true
fontLoader: weLoadFonts
lists:
  WeTextTheme: theme.textTheme.body
  WeColors: theme.colors.link
  WeTone: WeTone.success
  WeIcons: WeIcon(WeIcons.add)
---

## Intro

WeUI is white rows from edge to edge on pale grey, one green button in the middle of the page, half-screen dialogs, wheels
and a dark square that says something went well. Nothing has a shadow; quiet is the point.

## Set up

```sh
flutter pub add we_design_ui
```

```dart
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    title: 'Table',
    debugShowCheckedModeBanner: false,
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: const TablePage(),
  ),
);
```

`WeApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other app
widget around it. A brand's colour takes the green's place: `WeThemeData.light(accent: …)` and the same for
`WeThemeData.dark`.

Icons are `WeIcon(WeIcons.search)`.

## A page

```dart
class TablePage extends StatefulWidget {
  const TablePage({super.key});

  @override
  State<TablePage> createState() => _TablePageState();
}

class _TablePageState extends State<TablePage> {
  String day = 'Friday';
  String place = 'By the window';
  bool chair = false;
  bool quiet = true;

  Future<void> _ask(
    String question,
    List<String> answers,
    ValueChanged<String> onAnswer,
  ) => showWeActionSheet(
    context: context,
    title: Text(question),
    actions: [
      for (final answer in answers)
        WeSheetAction(
          answer,
          onPressed: () => setState(() => onAnswer(answer)),
        ),
    ],
  );

  Future<void> _book() async {
    final sure = await showWeDialog<bool>(
      context: context,
      builder: (context) => WeDialog(
        title: Text('Book for $day?'),
        content: const Text('Until noon you can still change it.'),
        actions: [
          WeButton.text(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          WeButton.text(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Book'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    showWeToast(
      context,
      const Text('Booked'),
      icon: const WeIcon(WeIcons.doneFilled),
    );
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      const WeSliverAppBar(title: 'Book a table', maxWidth: 760),
      WeSliverPage(
        maxWidth: 760,
        sliver: SliverList.list(
          children: [
            WeListGroup(
              header: const Text('Your table'),
              children: [
                WeListTile(
                  title: const Text('Day'),
                  trailing: Text(day),
                  showChevron: true,
                  onTap: () => _ask('Which day?', [
                    'Friday',
                    'Saturday',
                    'Sunday',
                  ], (next) => day = next),
                ),
                WeListTile(
                  title: const Text('Place'),
                  trailing: Text(place),
                  showChevron: true,
                  onTap: () => _ask('Where would you like to sit?', [
                    'By the window',
                    'In the garden',
                    'At the bar',
                  ], (next) => place = next),
                ),
                WeListTile.toggle(
                  title: const Text('A quiet corner'),
                  value: quiet,
                  onChanged: (next) => setState(() => quiet = next),
                ),
                WeListTile.toggle(
                  title: const Text('A chair for a child'),
                  value: chair,
                  onChanged: (next) => setState(() => chair = next),
                ),
              ],
            ),
            const SizedBox(height: 16),
            WeListGroup(
              header: const Text('Been before'),
              children: const [
                WeListTile(
                  title: Text('Two, in the garden'),
                  subtitle: Text('A Sunday in May'),
                ),
                WeListTile(
                  title: Text('Four, by the window'),
                  subtitle: Text('New year’s eve'),
                ),
              ],
            ),
            const SizedBox(height: 48),
            Center(
              child: WeButton.primary(
                onPressed: _book,
                child: const Text('Book'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
```

- A page that scrolls is a `CustomScrollView`: `WeSliverAppBar`, then `WeSliverPage`, which has no margin on a phone, so
  groups go from edge to edge. Words and controls that stand on the page itself get a `Padding` of 16. For hundreds of rows
  use `WeSliverListGroup`.
- `WeSliverAppBar` and `WeSliverPage` hold a page to 1200 by themselves; the page above is a form, so both have
  `maxWidth: 760`.
- The act is `WeButton.primary` in the middle, 48 under the last group and as wide as it is by itself. It is not at the end
  of the bar and not pinned to the foot.
- Two to five main places: `WeScaffold.branches` with a page for each. It is a bar on a phone and stands at the side from 640.
- On a computer the parts are lower with `device: WeDevice.adaptive(context)` on `WeApp`: rows and fields 44 high, text of 15. A phone and a tablet
  keep the larger ones. Without it a computer gets them too.
- Another page: `Navigator.of(context).push(WePageRoute<void>(builder: (context) => const TablePage()))`. The bar shows its
  way back by itself.
- A form is checked when it is sent: `WeTextField` takes a `validator:`, the fields stand in Flutter's `Form` with a
  `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. What is wrong then stands at
  its field.

## Choices

| A row that opens something | `WeListTile` with its answer as `trailing:` and `showChevron: true` | a button at the end of the row |
| One of a few things to do with one thing | `showWeActionSheet`: from the foot of a phone, a menu in a wide window | `WeMenu` on a phone |
| One of many values that lie in a row (a year, a size) | `WeWheelPicker` in `showWeBottomSheet` | a `WeSelect` with forty items |
| It went well | `showWeToast` with an `icon:` and one or two words | `WeBanner` |
| It went wrong | the `errorText:` of the `WeTextField`, or a `WeDialog` | `showWeToast` |
| A question with two answers | `WeDialog` with two `WeButton.text`, the answer that goes on at the end | `WeButton.primary` in a dialog |
| The end of a longer task | `WeStatusView`: a large sign, a line, one button | `WeDialog` |

## Rules

Each rule has a way to check it.

1. **One green button.** `WeButton.primary` is what the page is for: one, in the middle, as wide as it is by itself on a
   phone too. Every other is a grey `WeButton`; the least is `WeButton.text`. *Check: count them; and none runs from side to
   side.*
2. **Green is for that button, the open place and what is on.** Words to press take `theme.colors.link`, a blue-grey, as
   `WeLink` does. *Check: no green words in a sentence.*
3. **Rows from edge to edge.** On a phone a `WeListGroup` has no margin and no round corners; in a wide window it draws
   itself as a block. *Check at 402: no margin of yours round a group, and no `inset:` set by hand.*
4. **Lines start with the words.** The line between two rows begins where their words begin and ends at the edge; the parts
   draw it. *Check: no `Border`, no `WeDivider` between rows.*
5. **No shadow, no large corners.** White lies on grey and that is all. *Check: no `BoxShadow`.*
6. **A row is one line.** What it is at the start in black, its answer at the end in grey, then the arrow; a `subtitle:`
   only where the name isn't enough. *Check: no `WeListTile` with three lines of words.*
7. **A toast says well done.** It is a dark square with a sign and one or two words, and it goes by itself. *Check: no
   sentence and no fault in one.*
8. **Text styles by role.** `theme.textTheme.body` for rows and reading, `theme.textTheme.secondary` for a note,
   `theme.textTheme.figure` for the one large number. Quieter words take `theme.colors.inkMuted`. *Check: no `TextStyle(`.*
9. **Its own distances.** 16 at a phone's sides, 16 between groups, 48 over the page's button. *Check: no other number in a
   `SizedBox` or a `Padding`.*

## Never

- No large name on every page: `largeTitle:` of `WeSliverAppBar` is for the first page of a place.
- No gradient, no glass, no picture behind rows.
- No name, sign or picture of the company: this is a look after its open system.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

WeTheme.of(context)

## App in the test

## More parts

### Page
- WeApp: The app itself: the look in light and dark mode, page motion, toasts.
- WeSliverAppBar: The bar of a page that scrolls, with a large name under it if wanted.
- WeSliverPage: What a page holds, in the middle of a wide window.
- WeSliverListGroup: A group for hundreds of rows.
- WePageRoute: Pushes a page.
- WeDestination: One place of the app shell.
- WeIcon: An icon, outlined or filled.

### Rows and forms
- WeField: Any control with its name over it and its help or error under it.
- WeDateField: A day typed in a form.
- WeHoldToConfirm: A button that fills while it is held, for what can't be undone.

### Over the page
- showWeDialog: Opens a dialog and waits for its answer.
- showWeActionSheet: A few things to do with one thing, from the foot of a phone.
- WeSheetAction: One row of that sheet.
- showWeDatePicker: Asks for a day.
- WeSideSheet: A sheet as tall as the window at its side.
- WeContextMenu: Commands on a right click or a long press.
