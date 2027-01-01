The main button says what happens next. It suits a service that everybody has to be able to use, such as a permit, a booking or a health app.

## Build an app

`CivicApp` takes the place of `MaterialApp`; for a router there is `CivicApp.router`. To keep your `MaterialApp`, put a `CivicHost` in its `builder:`.

For an app with several main pages, `CivicAppShell` shows them in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a navigation at the side from 1024. With `CivicAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open. For a page without a question, such as a list, use a `CivicScreen`.

Civic's fields don't take part in a `Form`. Check the answers when the button is pressed, and give each field its error as `errorText`.

## A service, page by page

A service is a row of pages: a start page with `CivicButton.start`, one page for each question, one to check the answers and one that says it is done.

Such a page is a `CivicScaffold` with a `CivicPageBody`. It scrolls when it is long:

```dart
CivicScaffold(
  topBar: CivicTopBar(
    title: const Text('Parking permit'),
    leading: CivicTopBar.autoLeading(context),
  ),
  body: CivicPageBody(
    caption: const Text('Question 2 of 5'),
    title: const Text('Your address'),
    action: CivicButton(
      onPressed: next,
      child: const Text('Continue'),
    ),
    children: [
      CivicTextField(
        labelText: 'Street',
        controller: street,
        errorText: error,
      ),
    ],
  ),
)
```

`autoLeading` is a back button where there is a page to go back to. If a form has errors, list them at the top with a `CivicErrorSummary` as the `errorSummary`.

## Change the colours

The buttons, links and marks are blue. `action` changes them; `danger`, `success` and `focus` change the colours for an error, for success and for the focus:

```dart
CivicApp(
  theme: CivicThemeData.from(
    action: const Color(0xFF00586A),
    brightness: Brightness.light,
  ),
  darkTheme: CivicThemeData.from(
    action: const Color(0xFF66C8DA),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`CivicThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `edge` | The solid edge under a button: how deep it is, its colour and whether a press sinks onto it. `CivicEdge.flat` has none. |
| `fieldSide` | The border of a field, a select and a date. |
| `noticeRule` | How thick the line beside a hint, a warning or an error is. |
| `underline` | The line under a link, and when it shows. |
| `tabForm`, `tagForm` | Tabs with a line or a box, tags tinted or solid. |
| `shapeScheme` | How round the corners are. Fields and checkboxes stay square unless the scheme's `small` corner is over 4. |
| `density` | How tall controls and rows are. |
| `glyphs` | Your own icons. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
CivicButton(
  style: CivicButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:civic_ui/civic_parts.dart`.

## On a computer, a tablet and a phone

There is no setting for the device: controls are 48 high everywhere, since a public service is used by everybody on whatever they have, and a large control is easier to hit with a mouse too. Text is a little larger from a width of 600 on.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CivicSurface` draws the surface of a button with its edge, pressed down, or yellow with the keyboard focus. For what else moves, `theme.motion` has Civic's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CivicTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        return CivicSurface(
          fill: off
              ? theme.disabledFill
              : chosen
              ? theme.action
              : theme.secondaryFill,
          edgeColor: chosen ? theme.actionEdge : theme.secondaryEdge,
          edgeHeight: off ? 0 : CivicMetrics.bar,
          pressed: states.contains(WidgetState.pressed),
          focused: focused,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + CivicMetrics.bar,
            ),
            child: Text(
              seat,
              style: theme.text.headingS.copyWith(
                color: off
                    ? theme.textDisabled
                    : focused
                    ? theme.onFocus
                    : chosen
                    ? theme.onAction
                    : theme.onSecondary,
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `CivicLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<CivicLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The focused control is marked in yellow with a dark line, in light and dark mode.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(civicLoadFonts)`.