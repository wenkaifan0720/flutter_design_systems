---
look: fluent2
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the fluent2_design_ui package, Microsoft's Fluent 2 design system for
  Flutter: which part to use for what, its exact names and parameters, how a page is put together on a phone and a
  desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on fluent2_design_ui
  or imports package:fluent2_design_ui/fluent2_design_ui.dart and any screen, form, list, table, settings page, dialog,
  menu, chart, dashboard, navigation or theme is to be made, changed or reviewed, or when a page has to look at home beside
  Microsoft 365.
lists:
  Fluent2BadgeColor: Fluent2BadgeColor.success
  Fluent2Spacing: Fluent2Spacing.l
  Fluent2Icons: Fluent2Icon(Fluent2Icons.add)
width: >-
  On a wide window the content starts at the navigation, as in Microsoft's apps, and is at most 1120 wide, a form at most
  760.
texts:
  class: Fluent2Localizations
  extended: Fluent2LocalizationsEn
  change: typeAMessage
  to: Write to the team
---

## Intro

Fluent 2 is how Microsoft 365 looks today: white cards on a soft grey, small quiet controls, people by their faces, and the
brand's blue for the one thing a page is for. Its names here are Fluent's own.

## Set up

```sh
flutter pub add fluent2_design_ui
```

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(
  const Fluent2App(
    title: 'Time off',
    debugShowCheckedModeBanner: false,
    home: TimeOffPage(),
  ),
);
```

`Fluent2App` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other
app widget around it. For a brand give it `light: Fluent2ThemeData.from(brand: …)` and
`dark: Fluent2ThemeData.from(brand: …, brightness: Brightness.dark)`: Fluent's sixteen shades are made from the one colour.
For someone who asks the system for high contrast the app changes to black, white and bright blue by itself: write nothing for
it, and take every colour from the theme.

Icons are `Fluent2Icon(Fluent2Icons.add)`. What is chosen wears the filled drawing of its icon, by the part itself.

## A page

```dart
class TimeOffPage extends StatefulWidget {
  const TimeOffPage({super.key});

  @override
  State<TimeOffPage> createState() => _TimeOffPageState();
}

class _TimeOffPageState extends State<TimeOffPage> {
  int place = 0;
  final waiting = {
    'Mara Okafor': '4 to 8 January · 5 days',
    'Theo Lindqvist': '16 January · 1 day',
    'Ines Duarte': '2 to 13 February · 10 days',
  };

  void _answer(String name, String word) {
    final days = waiting[name]!;
    setState(() => waiting.remove(name));
    showFluent2Toast(
      context,
      '$word: $name',
      actionLabel: 'Undo',
      onAction: () => setState(() => waiting[name] = days),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final requests = Fluent2ListSection(
      title: const Text('Waiting for you'),
      aside: Text('${waiting.length}'),
      rows: [
        for (final MapEntry(key: name, value: days) in waiting.entries)
          Fluent2ListItem(
            leading: Fluent2Avatar(
              name: name,
              color: Fluent2AvatarColor.colorful,
            ),
            title: Text(name),
            subtitle: Text(days),
            action: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Fluent2Spacing.xs,
              children: [
                Fluent2IconButton(
                  const Fluent2Icon(Fluent2Icons.dismiss),
                  semanticLabel: 'Decline $name',
                  onPressed: () => _answer(name, 'Declined'),
                ),
                Fluent2Button(
                  onPressed: () => _answer(name, 'Approved'),
                  child: const Text('Approve'),
                ),
              ],
            ),
          ),
      ],
    );
    final away = Fluent2ListSection(
      title: const Text('Away this week'),
      rows: [
        for (final (name, until, color, kind) in const [
          ('Aino Virtanen', 'Back on Thursday', Fluent2BadgeColor.brand, 'Holiday'),
          ('Jonas Weber', 'Back on Friday', Fluent2BadgeColor.brand, 'Holiday'),
          ('Priya Raman', 'Back tomorrow', Fluent2BadgeColor.informative, 'Course'),
        ])
          Fluent2ListItem(
            leading: Fluent2Avatar(
              name: name,
              color: Fluent2AvatarColor.colorful,
            ),
            title: Text(name),
            subtitle: Text(until),
            trailing: Fluent2LabelBadge(
              label: Text(kind),
              color: color,
              appearance: Fluent2BadgeAppearance.tint,
            ),
          ),
      ],
    );
    return Fluent2AppShell(
      header: const Text('Contoso Studio'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      action: Fluent2ShellAction(
        icon: const Fluent2Icon(Fluent2Icons.add),
        label: 'Ask for time off',
        accent: true,
        onPressed: (context) {},
      ),
      destinations: const [
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.calendarLtr), 'Time off'),
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.people), 'Team'),
        Fluent2NavItem(Fluent2Icon(Fluent2Icons.settings), 'Settings'),
      ],
      body: Fluent2Scaffold(
        topBar: const Fluent2AppBar(title: Text('Time off')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Fluent2Spacing.xxl,
          children: [
            const Fluent2MessageBar(
              intent: Fluent2MessageIntent.warning,
              body: Text('Three of eight people are away on 6 January.'),
            ),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Fluent2Spacing.xxl,
                children: [
                  Expanded(flex: 3, child: requests),
                  Expanded(flex: 2, child: away),
                ],
              )
            else ...[
              requests,
              away,
            ],
          ],
        ),
      ),
    );
  }
}
```

- `Fluent2AppShell` is the app's frame: its places stand in a tab bar at a phone's foot, in a rail from 640 wide and in a
  pane from 1024. `Fluent2AppShell.branches` keeps each place's own pages. Its `action:` is the one act of every place.
- `Fluent2Scaffold` is every page. Its body scrolls by itself, in the page's margins and at most 1120 wide: put no `ListView`
  and no `Expanded` round it. A page that is one form keeps it in a `ConstrainedBox` of 760. For a long list set
  `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `Fluent2Scaffold`. By itself it is
  as wide as the page on a phone and as wide as its words from 600 wide: put no `Row` round it.
- Another page: `Navigator.of(context).push(Fluent2PageRoute<void>(builder: (context) => const TimeOffPage()))`. The way back
  comes by itself; `backLabel:` of its `Fluent2AppBar` names where it goes.

## Choices

| Items of one kind, one under the other | `Fluent2ListItem`s in the `rows:` of a `Fluent2ListSection` | a `Fluent2Card` for each item |
| The same facts of several records | `Fluent2DataGrid` on a computer, `Fluent2ListItem`s on a phone | a table that scrolls sideways on a phone |
| Thousands of rows, or cells that people select, copy and type in as in a spreadsheet | `Fluent2TableView` | `Fluent2DataGrid` with a field in every cell |
| Meetings, bookings or shifts, by days and hours | `Fluent2Schedule` | a `Fluent2Calendar` with a list under it |
| A person | `Fluent2Avatar` with `color: Fluent2AvatarColor.colorful`; `Fluent2AvatarGroup` for several | the name alone |
| What kind of thing a row is | `Fluent2IconTile` as `leading:` of the `Fluent2ListItem` | a coloured row |
| How something stands (holiday, late) | `Fluent2LabelBadge` with a `color:` and `appearance: Fluent2BadgeAppearance.tint` | coloured text |
| A number of new things | `Fluent2Badge` | `Fluent2LabelBadge` |
| An act on one row | one plain `Fluent2Button` or `Fluent2IconButton` as `action:` of the `Fluent2ListItem`, more in a `Fluent2Menu` | a blue button in every row |
| Commands on what is open or chosen | `Fluent2Toolbar` over it | buttons spread over the page |
| Fields of a form | `Fluent2Form` with `Fluent2TextFormField`s, in `Fluent2FormSection`s where they fall into groups | labels written by hand |
| A short task or form that leaves the page in place | `Fluent2Sheet.show`: from the foot of a phone, in the middle of a computer | `Fluent2Dialog`: it is for one question |
| A short look at an item, over the page | `showFluent2Sheet` with a `Fluent2Sheet` | `Fluent2Dialog` |
| An answer that is needed before going on (delete, discard) | `showFluent2Dialog` with a `Fluent2Dialog` | `Fluent2BottomSheet`, `showFluent2Toast` |

## Rules

Each rule has a way to check it.

1. **One blue button.** `Fluent2ButtonAppearance.primary`, or `accent: true` on the `Fluent2ShellAction`, is for the one act a
   page is for. All others are the plain `Fluent2Button`; commands among others are `Fluent2ButtonAppearance.subtle`. An open
   dialog counts as a page. *Check: at most one filled blue button can be seen at a time.*
2. **White on grey.** What belongs together stands on one white surface, a `Fluent2ListSection` or a `Fluent2Card`, and the
   page's grey is between them. No card stands in a card. *Check: every row and field lies on white.*
3. **Blue means chosen or pressable.** The open place, a link, the main act. How something stands comes through
   `Fluent2BadgeColor`. *Check: no title, figure or icon is blue for its looks.*
4. **People are faces.** Where a row is about a person their `Fluent2Avatar` leads it, in their own colour, the same on every
   page. *Check: no list of people without `Fluent2Avatar`.*
5. **Fluent's sizes of words.** `theme.subtitle2` for a section, `theme.body1` to read, `theme.caption1` for a note, and
   `theme.body1Strong` for what counts in a line. *Check: no `TextStyle`, and no word larger than the page's title.*
6. **Small icons with words.** An icon stands before a command's word, or alone in a `Fluent2IconButton` with its
   `semanticLabel:`. Filled icons only mark what is chosen. *Check: no icon stands there as an ornament.*
7. **Controls side by side are alike.** One height and one line of words; in a dialog the main act stands first on a computer
   and on top on a phone, from `Fluent2Dialog` itself. *Check at 360: no button of a pair breaks into two lines.*
8. **Say it where it belongs.** What went well is a `showFluent2Toast`, with Undo where that can be done; what stays true is
   a `Fluent2MessageBar` over the content; what is wrong with a field is its own error text. *Check: every act answers in one
   of these ways, and none in two.*
9. **Its own distances.** `Fluent2Spacing.xxl` between sections, `Fluent2Spacing.l` between fields, `Fluent2Spacing.s` between
   buttons. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No capitals for labels and no centred page: words begin at the left.
- No strong shadow under a resting card: only what floats has one.
- No clear or tinted panel for content: that material belongs to bars, menus and sheets, and the parts bring it.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

Fluent2Theme.of(context)

## App in the test

## More parts

### Page
- Fluent2App: The app itself: light, dark, density, toasts, page motion.
- Fluent2Scaffold: Every page: its bar, its scrolling body, its footer.
- Fluent2PageRoute: Pushes a page.
- Fluent2ShellAction: The one act of an app, in its Fluent2AppShell.
- Fluent2IconTile: An icon on a small coloured square.
- Fluent2CardHeader: The head of a Fluent2Card: a picture, a name, a line, an act.
- Fluent2LabelBadge: A word that says how something stands.

### Forms
- Fluent2Form: The fields of a form, checked together.
- Fluent2TextFormField: A field with its name, checked by its form.
- Fluent2FormSection: A titled group of fields.
- Fluent2HoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- showFluent2Dialog: Shows a dialog and gives back its answer.
- showFluent2Sheet: Shows a panel at the side of the window.
