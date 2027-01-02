---
look: gloss
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the gloss_ui package, the Gloss design system: glossy buttons and
  recessed lists on off-white porcelain, with jade as the accent colour. Which component to use for what, its exact names
  and parameters, how a page is laid out on a phone and a desktop, in light and dark mode, and a checklist to finish with.
  Use it whenever a Flutter app depends on gloss_ui or imports package:gloss_ui/gloss_ui.dart and any screen, form, list,
  settings page, tracker, player, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  GlossTextTheme: theme.textTheme.secondary
  GlossColors: theme.colors.textSecondary
  GlossSpacing: GlossSpacing.large
  GlossTagTone: GlossTagTone.success
fontLoader: glossLoadFonts
texts:
  class: GlossLocalizations
  change: chooseFilesLabel
  to: Browse
---

## Intro

Gloss looks like porcelain and glass: buttons are raised and glossy, lists and fields are pressed into the page. One button is
filled with the accent colour, jade by default, and it is the main action.

## Set up

```sh
flutter pub add gloss_ui lucide_icons_flutter
```

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const GlossApp(
    title: 'Cellar',
    debugShowCheckedModeBanner: false,
    home: CellarApp(),
  ),
);
```

`GlossApp` is the whole app: light and dark mode as the device has it, the page background, page transitions, toasts and
ui_core's texts. Put no other app widget around it. For your own accent colour give it `GlossThemeData.from(gel: …)` as
`theme:` and the same with `brightness: Brightness.dark` as `darkTheme:`.

`GlossStyle(depth: …)` is how far a component stands out: 1 is Gloss's own, 0 is flat. `glaze:` of `GlossThemeData` is how
glossy the whole app is.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
/// The app's main pages. Each keeps its own stack.
class CellarApp extends StatelessWidget {
  const CellarApp({super.key});

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Cellar'),
    destinations: const [
      GlossDestination(icon: Icon(LucideIcons.beaker), label: Text('Jars')),
      GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes')),
    ],
    branches: [(_) => const JarsPage(), (_) => const RecipesPage()],
  );
}

class JarsPage extends StatefulWidget {
  const JarsPage({super.key});

  @override
  State<JarsPage> createState() => _JarsPageState();
}

class _JarsPageState extends State<JarsPage> {
  bool tasted = false;

  void _taste() {
    setState(() => tasted = true);
    showGlossToast(context, const Text('Noted: ginger beer, day 5'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = GlossTheme.of(context).textTheme;
    final next = GlossCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlossSpacing.regular,
        children: [
          Text('Ginger beer', style: text.title),
          const Center(
            child: GlossGauge(
              value: 21,
              min: 10,
              max: 30,
              label: 'In the jar',
              valueFormat: RawChartValueFormat(suffix: ' °C'),
            ),
          ),
          const GlossMeter(
            label: Text('Ready on Friday'),
            value: 5 / 7,
            valueText: Text('Day 5 of 7'),
          ),
          GlossButton.filled(
            onPressed: tasted ? null : _taste,
            child: Text(tasted ? 'Tasted today' : 'Taste it'),
          ),
        ],
      ),
    );
    final others = GlossWell(
      children: [
        for (final (name, day, state, tone) in const [
          ('Kimchi', 'Day 12 of 21', 'On its way', GlossTagTone.neutral),
          ('Pickled plums', 'Day 30 of 30', 'Ready', GlossTagTone.success),
          ('Sauerkraut', 'Day 3 of 28', 'On its way', GlossTagTone.neutral),
          ('Sourdough', 'Fed on Monday', 'Hungry', GlossTagTone.danger),
        ])
          GlossListTile(
            title: Text(name),
            subtitle: Text(day),
            trailing: GlossTag(Text(state), tone: tone),
            onTap: () {},
          ),
      ],
    );
    return GlossScreen(
      topBar: GlossTopBar(
        title: const Text('Jars'),
        large: true,
        actions: [
          GlossIconButton(
            icon: const Icon(LucideIcons.plus),
            tooltip: 'Add a jar',
            onPressed: () {},
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: GlossSpacing.extraLarge,
              children: [
                Expanded(child: next),
                Expanded(child: others),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GlossSpacing.large,
              children: [next, others],
            ),
    );
  }
}

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) => GlossScreen(
    topBar: const GlossTopBar(title: Text('Recipes'), large: true),
    body: GlossStateView(
      state: GlossState.empty,
      title: const Text('No recipes yet'),
      message: const Text('Write down how your best jar was made.'),
      actions: [
        GlossButton.filled(onPressed: () {}, child: const Text('New recipe')),
      ],
    ),
  );
}
```

- `GlossAppShell` is the app's navigation: a bar at the bottom of a phone, a rail from 600 wide and a sidebar from 1024, each
  destination with its own pages from `branches:`. A main action for the whole app is a `GlossActKey` as its `action:`; its
  pages then have no `GlossButton.filled`.
- `GlossScreen` is every page. It scrolls its content, within the page margins and at most 1080 wide: put no `ListView` and
  no `Expanded` around it. Keep a page that is one form in a `ConstrainedBox` of 760. For a long list set `scroll: false`
  and give it a `ListView.builder`.
- A page's own main action (Save) is the `footer:` of its `GlossScreen`.
- On a computer controls are 40 high and rows of a menu 36; on a phone and a tablet controls are 48 high and rows of a menu 44. That comes by itself. Set `device: GlossDevice.mobile` on `GlossApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(GlossPageRoute<void>(builder: (context) => const JarsPage()))`. Its `GlossTopBar`
  takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| A list of items of one kind | `GlossListTile`s in a `GlossWell` | a `GlossCard` for each item |
| Progress towards a goal | `GlossMeter` with its `label:` and `valueText:` | `GlossGauge`: that is for a measurement |
| A measurement on a scale (heat, speed) | `GlossGauge` in the `GlossCard` it belongs to | large text in a `GlossCard` |
| A status (ready, late) | `GlossTag` with a `tone:` | coloured text |
| A setting with a switch | `GlossListTile` with a `GlossSwitch` as `trailing:`, in a `GlossWell` | `GlossSwitch` beside a text in a `Row` |
| Actions on a row | `GlossMenu` as `trailing:` of the `GlossListTile`, and the same actions in a `GlossSwipeRow` for touch | `GlossSwipeRow` alone: people with a mouse won't find it |
| Fields of a form | `GlossForm` with `GlossTextFormField`s, `GlossSpacing.regular` between them | labels of your own |
| An empty list | `GlossStateView(state: GlossState.empty)`, with the first action | a blank space |
| A question that needs an answer (delete, discard) | `showGlossDialog` with a `GlossDialog` and its `GlossDialogAction`s | `showGlossSheet`, `showGlossToast` |

## Rules

Each rule has a way to check it.

1. **One filled button.** `GlossButton.filled`, or the `GlossActKey` of the app shell, is the main action. Others are a plain
   `GlossButton`, the least important a `GlossButton.text`. An open dialog counts as a page.
   *Check: at most one filled button can be seen at a time.*
2. **Buttons side by side are alike.** They have one height and one line of text; only the colour says which is the main one.
   *Check at 360: no label of a pair breaks into two lines.*
3. **Raised, recessed or flat.** What can be pressed is raised, what holds something is recessed (`GlossWell`, a field, a
   meter), text is flat. *Check: say for each thing which of the three it is.*
4. **The accent colour is for what is full, on or to be pressed**: a meter, a switch, the main action, a link. Other text never
   has it. *Check: every place with it is one of these.*
5. **Rows are in a `GlossWell`**, each a `GlossListTile`; a `GlossCard` holds one object. Neither is inside the other.
   *Check: no `GlossCard` in a `GlossWell`, no `GlossWell` in a `GlossCard`.*
6. **No light or shadow of your own.** They come from the components and the theme.
   *Check: no `BoxShadow` and no `LinearGradient` in the code.*
7. **Numbers with their meaning.** A number is in the `GlossGauge` or beside the `GlossMeter` it belongs to, with its unit.
   *Check: no number without a word that says what it is.*
8. **The theme's text styles.** `theme.textTheme.title` for a card's title, `theme.textTheme.body` for text to read,
   `theme.textTheme.secondary` for a second line. *Check: no `TextStyle`, no text in capitals in the code.*
9. **The theme's spacing.** `GlossSpacing.large` between groups on a phone, `GlossSpacing.extraLarge` between columns,
   `GlossSpacing.regular` inside a card. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*

## Never

- No flat coloured block and no thin outline as a button: a button is glossy.
- No picture or pattern behind the components.
- No second accent colour for decoration: red is for deleting and errors, amber for a warning.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

GlossTheme.of(context)

## App in the test

## More parts

### Page
- GlossApp: The app: themes, page background, toasts, page transitions.
- GlossScreen: Every page: its top bar, its content, its footer.
- GlossPageRoute: Pushes a page.
- GlossBrand: The app's name above the navigation.
- GlossActKey: The main action of an app, in its GlossAppShell.

### Forms
- GlossForm: The fields of a form, checked together.
- GlossTextFormField: A field with a label, checked by its form.
- GlossHoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- showGlossDialog: Shows a dialog and gives back its answer.
- GlossDialogAction: A button of a GlossDialog.
