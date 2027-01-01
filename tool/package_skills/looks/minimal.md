---
look: minimal
fontLoader: minimalLoadFonts
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the minimal_ui package, the Minimal design system: which component to
  use for what, its exact names and parameters, how a page is laid out on a phone and a desktop, in light and dark mode,
  and a checklist to finish with. Use it whenever a Flutter app depends on minimal_ui or imports
  package:minimal_ui/minimal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  MinimalTextTheme: theme.text.body
  MinimalColors: theme.colors.mutedForeground
  MinimalSpacing: MinimalSpacing.s16
  MinimalLayout: MinimalLayout.formWidth(context)
  MinimalFormat: MinimalFormat.money(context, 1250)
  MinimalTone: MinimalTone.success
  MinimalTaskStatus: MinimalTaskStatus.active
texts:
  class: MinimalLocalizations
  extended: MinimalLocalizationsEn
  change: noActivity
  to: Nothing yet
---

## Intro

Minimal has neutral backgrounds, thin lines in place of boxes, small text and one accent colour. Rows and forms are directly
on the page; order, font weight and aligned numbers show what matters, not frames or colour.

## Set up

```sh
flutter pub add minimal_ui lucide_icons_flutter
```

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Issues',
    debugShowCheckedModeBanner: false,
    home: IssuesPage(),
  ),
);
```

`MinimalApp` is the whole app: light and dark mode as the device has it, page transitions, toasts and ui_core's texts. Put no
other app widget around it. For your own accent colour give it two themes: `MinimalThemeData.from(primary: …)` as `light:` and
the same with `brightness: Brightness.dark` as `dark:`.

Icons are `LucideIcons`, given to a component as `Icon(LucideIcons.plus)`: it sets their size, stroke and
colour.

## A page

```dart
class IssuesPage extends StatefulWidget {
  const IssuesPage({super.key});

  @override
  State<IssuesPage> createState() => _IssuesPageState();
}

class _IssuesPageState extends State<IssuesPage> {
  static const issues = [
    ('Login code arrives late', MinimalPriority.urgent, 'Today'),
    ('Search forgets the filter', MinimalPriority.high, 'Wed'),
    ('Receipts print twice', MinimalPriority.medium, 'Fri'),
    ('Maps are too dim at night', MinimalPriority.low, '12 Jan'),
    ('Export leaves out notes', MinimalPriority.low, '15 Jan'),
  ];

  final closed = <String>{'Receipts print twice'};

  Future<void> _close(String issue) async {
    final sure = await showMinimalDialog<bool>(
      context,
      builder: (context) => MinimalDialog(
        title: const Text('Close this issue?'),
        message: Text('“$issue” leaves the open list.'),
        confirmLabel: const Text('Close issue'),
        cancelLabel: const Text('Keep open'),
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => closed.add(issue));
    showMinimalSnackBar(
      context,
      'Issue closed',
      actionLabel: 'Undo',
      onAction: () => setState(() => closed.remove(issue)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final figures = MinimalStatRow.joined(
      children: [
        MinimalStat(label: 'Open', value: '${issues.length - closed.length}'),
        const MinimalStat(label: 'Due today', value: '1'),
        const MinimalStat(label: 'Median age', value: '2 d'),
      ],
    );
    final list = MinimalListSection(
      gutter: false,
      children: [
        for (final (issue, priority, due) in issues)
          MinimalListTile(
            leading: MinimalStatusIcon(
              closed.contains(issue)
                  ? MinimalTaskStatus.done
                  : MinimalTaskStatus.todo,
            ),
            title: Text(issue),
            meta: Text(due),
            metaWidth: 48,
            trailing: MinimalPriorityIcon(priority),
            muted: closed.contains(issue),
            onTap: closed.contains(issue) ? null : () => _close(issue),
          ),
      ],
    );
    const week = MinimalSection(
      title: 'Closed this week',
      count: Text('24'),
      child: MinimalBarChart(
        [3, 6, 4, 7, 4],
        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
        height: 180,
        semanticLabel: 'Issues closed on each day of this week',
      ),
    );
    final wide = MediaQuery.sizeOf(context).width >= MinimalLayout.expanded;
    return MinimalScaffold(
      maxWidth: wide ? 1200 : null,
      topBar: MinimalAppBar(
        title: 'Issues',
        actions: [
          MinimalButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () {},
            child: const Text('New issue'),
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MinimalSpacing.s40,
              children: [
                Expanded(flex: 3, child: list),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: MinimalSpacing.s24,
                    children: [figures, week],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s24,
              children: [figures, list, week],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` around it. For hundreds of rows set
  `scroll: false` on `MinimalScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its main action at the end of `MinimalAppBar`, in `actions:`. A form has it in the `footer:` of
  `MinimalScaffold`; with a total or a count beside it, as a `MinimalActionBar`. There is no floating button.
- Two to five main pages: `MinimalAppShell.branches` with a `MinimalScaffold` for each. It is a tab bar on a phone, a
  rail from 600 and a sidebar from 960.
- On a computer controls are 28 high and rows of a menu 32; on a phone and a tablet controls are 32 high and rows of a menu 40. That comes by itself. Set `device: MinimalDevice.mobile` on `MinimalApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const IssuesPage()))`. The bar
  shows its back button by itself.

## Choices

| A page of settings | `MinimalFormSection` for each subject, with `MinimalFormRow` in it: the label, and a `MinimalSwitch` or the value as `trailing:` | a `MinimalCard` for each setting |
| One of two to four short words, all in view | `MinimalSegmentedButton` | `MinimalSelect`: it hides them |
| One of a few options that need a line of text each | `MinimalSelectionGroup` with `MinimalChoiceRow` | `MinimalSegmentedButton` |
| Fields of a form | `MinimalTextFormField` in a `MinimalForm`, sent with `MinimalForm.submit(context)` | `MinimalTextField` with checks of your own |
| The properties of a new thing (due, priority, project) | `MinimalPropertyBar` with `MinimalPropertyPill` | a field with a label for each |
| Filters over a list | `MinimalFilterBar` | `MinimalTabBar` |
| Where a piece of work stands | `MinimalStatusIcon` before its title | a coloured row or a coloured title |
| Rows, cards or folders that people drag from one part of a page to another | `RawDragArea` round both; a `MinimalTreeView` takes them with `onAccept:` | a menu with Move to as the only way |
| The status of a record (Paid, Late) | `MinimalTag` or `MinimalStatusBadge` with a `tone:` | coloured text |
| The main numbers of a page | `MinimalStatRow.joined` with two to four `MinimalStat` | a `MinimalCard` for each number |

## Rules

Each rule has a way to check it.

1. **Lines, not boxes.** `MinimalListSection`, `MinimalFormSection`, `MinimalSection`, `MinimalTable` and charts are
   directly on the page. `MinimalCard` is for one thing that is separate (a plan, a note, an order's total).
   *Check: no list, form, table or chart is in a `MinimalCard`, and no card in a card.*
2. **One main action.** The plain `MinimalButton` has the accent colour: it is the page's main action. Others take
   `variant: MinimalButtonVariant.secondary` or `variant: MinimalButtonVariant.ghost`; what deletes takes
   `variant: MinimalButtonVariant.destructive`. *Check: on any page at most one plain `MinimalButton` can be seen.*
3. **Colour shows a state.** It comes from a `MinimalTone` on a `MinimalTag`, a `MinimalStatusBadge` or a `MinimalStat`,
   always with a word or a number. *Check: no row, title or background is coloured as decoration.*
4. **Numbers align.** Money, days and times come from `MinimalFormat`; an id, a time or a code is in `theme.text.mono`, a
   number that matters in `theme.text.figure`. In a list they are in `meta:` of `MinimalListTile`, with one `metaWidth:` for
   all rows, so that what is before them aligns too. *Check: go down the end of a list: icons are below icons, and numbers
   end on one line.*
5. **Small headings.** `MinimalSection`, `MinimalFormSection` and `MinimalSectionHeader` show their title in small
   capitals by themselves: write it in sentence case. `theme.text.h1` and larger are for a page that is one text.
   *Check: no text typed in capitals; no heading larger than the bar's title on a page of lists.*
6. **Dense, and the same everywhere.** A `MinimalListTile` is 44 high, with `dense: true` 36; a button, a field and a select in one
   line share their height. For more or less space set `density:` on `MinimalApp`, never a height on one component.
   *Check: no `SizedBox` with a height and no `Padding` around a row, a field or a button.*
7. **Supporting text has its own style.** A second line, a note and a caption take `theme.text.caption` or
   `theme.colors.mutedForeground`; no third grey. *Check: no `TextStyle(`, no opacity on text.*
8. **Its own spacing.** `MinimalSpacing.s24` between sections of a page, `MinimalSpacing.s16` between fields,
   `MinimalSpacing.s8` between things in a row, `MinimalSpacing.s40` between two columns.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **A width for reading.** `MinimalScaffold` takes `maxWidth: MinimalLayout.contentWidth(context)` for one list and
   `maxWidth: MinimalLayout.formWidth(context)` for a form or settings; a page of two columns goes to 1200.
   *Check at 1440: a label and its control are never more than 640 apart, and no page of several sections is one narrow
   column beside an empty half.*

## Never

- No shadow on the page: only what floats (a menu, a dialog, a toast) has one, and it brings its own.
- No filled panel behind a group, no icon in a coloured square, no emoji, no gradient.
- No second accent colour. The colour of a category is a small dot or a chart.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.minimalTheme

## App in the test

## More parts

### Page
- MinimalApp: The app itself: Minimal in light and dark mode, page transitions, toasts.
- MinimalScaffold: Every page: its top bar, its body, its footer for the page's buttons.
- MinimalPageRoute: Pushes a page.
- MinimalNavItem: One of the main pages in the app shell.
- MinimalSection: A section of a page with its small heading, for what isn't a list.
- RawDragArea: The part of a page in which rows, cards and folders are dragged from one place to another.
- RawDraggable: Something of your own that can be dragged in a RawDragArea.
- RawDragTarget: A place of your own that takes what is dragged, such as a bin.
- MinimalActionBar: A bar at the bottom of a page, with a total or a count beside the main action.
- MinimalLayout: The widths the layout changes at, and how wide a page's content gets.

### Rows and forms
- MinimalForm: The fields of a form, checked together when it is sent.
- MinimalTextFormField: A text field that is checked in a MinimalForm.
- MinimalFormSection: Form rows under a small heading and a line, without a card.
- MinimalFormRow: A setting or a form row: a label with its control at the end.
- MinimalInputRow: A text field inside a row of a form.
- MinimalSelectionGroup: One choice out of a few, as rows with a line between them.
- MinimalChoiceRow: One option of a MinimalSelectionGroup.
- MinimalPropertyBar: The properties of a new thing (due, priority, project) as small buttons in a row.
- MinimalPropertyPill: One property of a MinimalPropertyBar.
- MinimalFilterBar: The filters above a list, in one row.
- MinimalMetaRow: Small facts about one thing, on one line.

### Marks and figures
- MinimalStatRow: Statistics side by side, equally high.
- MinimalStatusBadge: The status of a record, as a small label with a border and a dot.
- MinimalPriorityIcon: How urgent a piece of work is, as three bars.
- MinimalSegmentBar: A count out of a small whole.
- MinimalFormat: Money, days and times, in the format of the app's language.

### Over the page
- showMinimalDialog: Opens a dialog and waits for its answer.
- MinimalComposer: The field a message is written in, growing line by line.
- MinimalHoldToConfirm: A button that fills while it is held, for what can't be undone.
