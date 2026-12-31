Only the main button and what people make have colour. It suits an app in which people create or manage things, such as an editor or a library of pictures.

## Build an app

`SpectrumApp` takes the place of `MaterialApp`; for a router there is `SpectrumApp.router`. To keep your `MaterialApp`, put a `SpectrumHost` in its `builder:`.

`SpectrumScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a column of icons from 600 logical pixels wide and with their names from 1000. With `SpectrumScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Put a page's content in a `SpectrumSliverPage`. It is at most 1200 wide; give a form or a page of settings `maxWidth: 760`. A `SpectrumForm` lays out fields below each other; to check them, put Flutter's `Form` around it.

## Choose the button

A `SpectrumButton` has round ends and decides something, such as Save or Publish. Give the main one on a page `SpectrumButtonVariant.accent`. A `SpectrumActionButton` is square and is a tool, such as Bold or Filter.

Checkboxes, switches and sliders are black when they are on, so that they don't compete with the work. With `emphasized: true` the ones that matter most take the accent colour.

## Change the colours

The accent is blue. Take one of the eighteen hues, or a colour of your own, for the `theme` and the `darkTheme` of `SpectrumApp`:

```dart
SpectrumThemeData.light(accent: SpectrumHue.indigo)

SpectrumThemeData.light(accentColor: const Color(0xFF7A3FF2))
```

## Two sizes

Everything is a quarter larger on a phone and a tablet than on a desktop. You can set one size for the whole app:

```dart
SpectrumThemeData.light(scale: SpectrumScale.large)
```

Many components also have a `size` from `SpectrumSize.xs` to `SpectrumSize.xl`. Use small ones in a panel and large ones where a page has little else.

## Change the rest

`corners` and `typeface` change the whole app, and a component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
SpectrumThemeData.light(
  corners: const SpectrumCorners.all(4),
  cardStyle: SpectrumStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
SpectrumCard(
  style: SpectrumStyle.from(
    backgroundColor: const Color(0xFFF3F3F3),
  ),
  title: const Text('Harbour film'),
)
```

## Work with an agent

`SpectrumPromptField` is where people write to an agent. Its soft colours move while the agent works, and disappear while somebody types.

```dart
SpectrumPromptField(
  hintText: 'Ask about the film',
  sendLabel: 'Send',
  onSubmitted: ask,
  isGenerating: working,
  stopLabel: 'Stop',
  onStop: stop,
)
```

`SpectrumPixelLoader` shows what an agent is doing with small pictures made of squares.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. `RawWidgetsLocalizations` comes with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give a button that only has an icon a `semanticLabel`.
- A blue ring shows the focus.

In a widget test that draws text, load the fonts first: `setUpAll(spectrumLoadFonts)`.