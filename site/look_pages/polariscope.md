You see such colours in clear plastic between two polarising filters. Labels are on the clear middle, where they are easy to read. It suits an app to play with, such as music, a puzzle or an exhibition.

## Build an app

`PolariscopeApp` takes the place of `MaterialApp`; for a router there is `PolariscopeApp.router`. To keep your `MaterialApp`, put a `PolariscopeHost` in its `builder:`.

`PolariscopeScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `PolariscopeScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

There is no component for a whole page: put a `PolariscopeAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form.

On the web the first frame waits, for three seconds at most, until the shader is ready.

## Change the bands

`PolariscopeEffects.vivid`, `standard`, `quiet` and `plain` go from the most colour to none. `PolariscopeBands` sets the bands that show before anything is pressed:

```dart
PolariscopeThemeData.light(
  effects: PolariscopeEffects.standard.copyWith(
    bands: const PolariscopeBands(
      strength: 0.4,
      cover: 0.4,
    ),
  ),
)
```

| Value | What it changes |
| --- | --- |
| `strength` | How strong the colours are. |
| `cover` | How much of a surface they cover. |
| `width` | How wide a band is. |
| `colors` | How many colours they go through. |
| `shift` | How far they move with the mouse or as the page scrolls. |
| `drift` | How fast they move by themselves. |

`asStyle()` makes a `style` of either of them, for one component or, in the theme, for all of its kind:

```dart
PolariscopeButton(
  style: PolariscopeBands.rich.asStyle(),
  onPressed: start,
  child: const Text('Start'),
)
```

What is on a card shares the card's bands. To draw it with its own, put it in a `PolariscopeMergeScope` with `PolariscopeMerge.separate`.

## Change the colours

The plastic is clear. `dye` colours the main button, what is chosen, links and the focus:

```dart
PolariscopeApp(
  theme: PolariscopeThemeData.light(
    dye: PolariscopeDye.amber,
  ),
  darkTheme: PolariscopeThemeData.dark(
    dye: PolariscopeDye.amber,
  ),
  home: const HomePage(),
)
```

`PolariscopeDye.blue` is ready too, and `PolariscopeDye(color)` takes any colour. `PolariscopeThemeData.from` makes a theme from a `key` colour for the main action.

## Change the rest

`PolariscopeDensity.compact` as the theme's `density` makes controls lower, and `motion` sets how fast the bands follow a press.

## On a computer, a tablet and a phone

There is no setting for the device: buttons are 40 high and fields 46 everywhere, which suits a mouse and a finger.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `PolariscopeCard` draws the plastic, whose coloured bands move by themselves when the button round it is hovered or pressed. Pass the keyboard focus on to it.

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
    final theme = PolariscopeTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return PolariscopeCard(
          focused: states.contains(WidgetState.focused),
          style: PolariscopeStyle(
            backgroundColor: WidgetStatePropertyAll(on ? c.key : c.plate),
          ),
          child: Text(
            seat,
            style: theme.textTheme.heading.copyWith(
              color: off
                  ? c.annealedInk
                  : on
                  ? c.onKey
                  : c.ink,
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
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The bands of a focused control become calm and take one colour.
- With Reduce Motion the bands stay still.
- The area that takes a tap is at least 32 by 32. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` around the app.

In a widget test that draws text, load the fonts first: `setUpAll(polariscopeLoadFonts)`.