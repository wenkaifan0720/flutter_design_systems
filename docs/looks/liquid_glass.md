# Liquid Glass

A design system for Flutter in the style of Apple's Liquid Glass: controls of glass that bend and blur the page under them. Only the controls are glass, not the page. It suits an app that should feel at home on a new iPhone.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Apple.

- Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui)
- Source: [packages/liquid_glass_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/liquid_glass_design_ui)
- A whole app in it, a team planner: [site/study/liquid_glass_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/liquid_glass_design_ui)

## Add the package

```sh
flutter pub add liquid_glass_design_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, macOS, Windows, Linux and the web. Windows and Linux are tested without a graphics card only.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill liquid-glass-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

Its [README](https://pub.dev/packages/liquid_glass_design_ui) shows the first app.

## Build an app

`GlassApp` takes the place of `MaterialApp`; for a router there is `GlassApp.router`, with a `GlassPage` for each page. To keep your `MaterialApp`, put a `GlassHost` in its `builder:`. Both load the shaders that draw the glass. An app that has a `GlassScope` alone calls `await loadGlass()` before `runApp`.

Each page has a `GlassNavigationBar` at the top. A `GlassTabBar` over the page switches between the main pages of an app:

```dart
Stack(
  children: [
    pages[tab],
    Positioned(
      left: 21,
      right: 21,
      bottom: 21,
      child: GlassTabBar(
        index: tab,
        onChanged: (index) => setState(() => tab = index),
        tabs: const [
          GlassTab(label: 'Today', icon: Icon(Symbols.home)),
          GlassTab(label: 'Search', icon: Icon(Symbols.search)),
        ],
      ),
    ),
  ],
)
```

A phone has room for five places at most, a search counted. With more, give the bar a `GlassMoreTab` as its `more`: it shows the first four and More, and your app shows the page with the others.

In a wide window use `GlassTabBar.strip` at the top or `GlassTabBar.rail` at the side. `Symbols` in these examples is from the package `material_symbols_icons`; any other icons work too.

## On the web

Build with WebAssembly. Without it glass is a plain colour in a browser, as it would be too slow:

```sh
flutter run -d chrome --wasm
flutter build web --wasm
```

Safari uses that build only if the app allows it, in `web/flutter_bootstrap.js`:

```js
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: { wasmAllowList: { webkit: true, gecko: true } },
});
```

With this line in the `<head>` of `web/index.html` the page doesn't turn grey for a moment at every tap in a phone's browser:

```html
<style>html{-webkit-tap-highlight-color:transparent}</style>
```

The first visit takes up to two seconds longer, while the browser prepares the glass.

In Safari, in every browser on an iPhone, and in Chrome on a computer, the package loads a small script of its own, `programs_ahead.js` among its assets. With it shaders are prepared while the page goes on moving. It takes itself out again when they are ready. Where the page's content security policy refuses it, the app runs without it, and stands still for a moment when something is first shown. To leave it out, set `programsAhead = false` in a script before the app starts.

These headers make Firefox up to twice as fast. Use them with Flutter 3.50.3 or later: with 3.47 an app can stop. The page can then only show pictures from other sites that allow it:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

## Change the colours

The accent colour is for what is chosen, the line of a slider and the focus ring. It is blue at first:

```dart
GlassApp(accent: GlassAccent.from(const Color(0xFF6155F5)), home: const Home())
```

For your own components `GlassScope.accentOf(context)` is its colour, and `GlassScope.accentWordsOf(context)` the one for words: with a Mac's sizes the blue is a Mac's, and words on dark glass take a lighter one.

Choose one that stands out against white and, in dark mode, against black. `tint` colours one component, the most important one on a page. Its text is white, so on a bright colour give it a dark `color`:

```dart
GlassButton(
  tint: const Color(0xFFFFCC00),
  color: const Color(0xFF000000),
  onPressed: () {},
  child: const Text('Add to trip'),
)
```

## Change the glass

`GlassStyle.standard`, the default, looks like Apple's. `GlassStyle.ice` is milky and doesn't move when it is pressed, and `GlassStyle.soapBubble` is thin and clear, with colours along its edge while it is pressed:

```dart
GlassApp(style: GlassStyle.ice, home: const Home())
```

For a style of your own, `GlassOptics` says how the glass blurs and bends the page, and `GlassFeel` how it moves when it is pressed. Every value is 1 at first; `frost` goes from 0 to 2, `thickness` from 0 to 3, and `bounciness` 0 doesn't bounce:

```dart
const lens = GlassStyle(
  optics: GlassOptics(frost: .4, thickness: 2),
  feel: GlassFeel(bounciness: 0),
);
```

`tintAmount`, which has nothing to do with `tint`, makes all glass clearer or milkier, from -1 to 1, as the slider in Apple's settings does. An app can't read that slider, so give people one in your app:

```dart
GlassApp(tintAmount: -.5, home: const Home())
```

`GlassSettings` sets the `style` or the `tintAmount` for a part of the app, or turns its glass off:

```dart
GlassSettings(glass: false, child: GlassTabBar(index: tab, onChanged: choose, tabs: tabs))
```

## A phone's design or a Mac's

On a phone and a tablet controls have the sizes for touch. On macOS, Windows and Linux, and in a browser there, they have a Mac's sizes and menus. `device` chooses for the whole app:

```dart
// The sizes for touch everywhere, such as for a touch screen in a shop.
GlassApp(device: GlassDevice.mobile, home: const Home())
```

`GlassDeviceScope` chooses for a part of it:

```dart
GlassDeviceScope(device: GlassDevice.desktop, child: const Costs())
```

What a mouse marks as it passes stays with the computer the app runs on. To show a whole iPhone there, such as in a preview, give its platform and its size too, and a `GlassHost` with a navigator. The words then have an iPhone's size, and a sheet or a page that opens stays in the preview:

```dart
SizedBox(
  width: 402,
  height: 874,
  child: RawPlatformScope(
    platform: TargetPlatform.iOS,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(size: const Size(402, 874)),
      child: GlassHost(
        device: GlassDevice.mobile,
        child: Navigator(
          onGenerateRoute: (_) => GlassPageRoute<void>(builder: (_) => const OrderPreview()),
        ),
      ),
    ),
  ),
)
```

`GlassDevice.of(context)` tells your own widgets which it is.

## Ask a question

`showGlassSheet`, `showGlassAlert` and `showGlassMenu` open from code. An alert returns the `value` of the action that was pressed, and a sheet what it was closed with:

```dart
final delete = await showGlassAlert(
  context,
  title: 'Delete this walk?',
  actions: [
    GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
    GlassAlertAction(label: 'Delete', isDestructiveAction: true, value: true, onPressed: () {}),
  ],
);
if (delete == true) walks.remove(walk);
```

## Glass for your own widgets

- `Glass` is one piece of glass: regular or clear, a capsule or a rounded rectangle. With `touch: const GlassTouch()` it moves when it is pressed.
- In a `GlassGroup` pieces of glass flow together, like drops, when they come close. Pieces with the same `union` are always one.
- `GlassUnfold` is a button of glass that opens into content of your own. For a list of actions use a `GlassMenu`.
- `DefaultGlassTextTone` sets how strong text on glass is: `GlassTextTone.primary`, `secondary` or `tertiary`.

Glass shows what was painted before it, so there has to be something opaque under it. `GlassApp` paints a page colour; give a page another one with `GlassPageRoute(pageColor:)` or `GlassPage`.

A new piece of glass can grow out of another one. Set its `from` to the key of the first piece; `shown` says which of the two is there:

```dart
GlassGroup(
  child: Stack(
    children: [
      GlassButton.round(
        key: const ValueKey('new list'),
        shown: !composing,
        semanticLabel: 'New list',
        icon: const Icon(Symbols.edit),
        onPressed: () => setState(() => composing = true),
      ),
      Glass(
        from: const ValueKey('new list'),
        shown: composing,
        shape: const GlassShape.rounded(24),
        child: NewList(onDone: () => setState(() => composing = false)),
      ),
    ],
  ),
)
```

Glass is light or dark as the device is, whatever the app's own theme says. If an app is always dark or lets people choose, set `brightness` on `GlassApp` or `GlassHost`.

## Text and drawings of glass

Use `GlassText` for large, bold words over a picture. Small text is easier to read plain. Words of glass on a pane of glass are hard to read.
For a clock, pass the time as a string each second. Tabular figures keep the other digits still when one changes.

```dart
FittedBox(
  fit: BoxFit.scaleDown,
  child: GlassText(
    time, textAlign: TextAlign.center,
    style: const TextStyle(
      fontSize: 120, fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
  ),
)
```

`GlassSilhouette` makes glass of a symbol, a logo or a drawing. Change `value` with the symbol so that play flows into pause.

```dart
GlassButton.plain(
  semanticLabel: playing ? 'Pause' : 'Play',
  onPressed: () => setState(() => playing = !playing),
  child: GlassSilhouette(
    value: playing,
    child: Icon(playing ? Symbols.pause : Symbols.play_arrow, size: 96),
  ),
)
```

With `change: GlassShapeChange.flow` one shape flows into the next. `GlassShapeChange.none` shows the new shape at once, as does Reduce Motion. Set `duration` to choose how long a flow or a fade takes.

```dart
GlassText(word, style: title, change: GlassShapeChange.fade, duration: const Duration(milliseconds: 400))
```

At `legibility: 1`, the default, glass gets lighter or darker to stand out. Set it to `0` to leave the glass as it is. Increase Contrast keeps it at `1`. Put shapes that belong together in one `GlassGroup` so they turn light or dark together.

A thin or a heavy face may want another `stroke`, the width of its lines as a share of the font size: the glass bends by it.

The app draws a picture of the shape once for each new text and again in each frame while it changes. At rest it costs about as much as another piece of glass. A text that gets wider lays out what is round it in each frame, so put the picture beneath it in a `RepaintBoundary`.

## Corners that follow a card

`GlassShape.concentric` gives glass, a button or a card corners that run along those of the card it is in, and `GlassConcentricClip` cuts a picture to them:

```dart
GlassCard(
  padding: const EdgeInsets.all(8),
  child: Column(
    spacing: 8,
    children: [
      GlassConcentricClip(child: Image.asset('assets/ridge.jpg')),
      GlassButton(
        shape: const GlassShape.concentric(minimum: 8),
        onPressed: () {},
        child: const Text('Directions'),
      ),
    ],
  ),
)
```

`GlassContainerShape` lets them follow a box of your own.

## Your own boxes and gradients in a browser

An iPhone's browser pauses for up to a third of a second the first time a page draws a gradient, and a box or a picture with an iPhone's corners makes it scroll less smoothly. Draw your own with these classes, which avoid both:

- `GlassLinearGradient`, `GlassRadialGradient` and `GlassSweepGradient`
- `GlassRoundedSuperellipseBorder`
- `GlassClipRSuperellipse`

Each takes the place of the Flutter class with the same name without `Glass`, and has the same parameters:

```dart
DecoratedBox(
  decoration: const ShapeDecoration(
    shape: GlassRoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(26))),
    gradient: GlassLinearGradient(colors: [Color(0xFF3478F6), Color(0xFFFFB35C)]),
  ),
  child: GlassClipRSuperellipse(
    borderRadius: const BorderRadius.all(Radius.circular(26)),
    child: Image.asset('assets/ridge.jpg'),
  ),
)
```

Outside a browser they are Flutter's own. In a browser:

- `GlassClipRSuperellipse` cuts plain round corners. On a card that is less than half a point off.
- Don't clip to the border, with `ClipPath.shape`, the `clipBehavior` of a `Container` or the `image` of a `ShapeDecoration`. That is as slow as before.
- A gradient with more than 64 colours is Flutter's own.
- `RoundedSuperellipseBorder` draws a gradient in the wrong place, as of Flutter 3.50, and often only one of its colours shows. In a `GlassRoundedSuperellipseBorder` it is right.

## Speed

An iPhone Air draws 119 to 120 frames a second in everything we tried, and a Pixel 10 102 to 117. When the page is painted again, all glass over it blurs again. So:

- Give the colour of your pages to `GlassApp.pageColor`. A filled `GlassTextField` is much cheaper then.
- Take the glass off a search field that scrolls with the page, with `GlassSettings(glass: false)`.
- Put what repaints often, such as a counter, in a `RepaintBoundary`.
- Move things with a `Transform` rather than changing their size.
- Don't put glass on the rows of a list.
- For a list of more than about 200 rows use a `GlassSliverListSection` in place of a `GlassListSection`.

## What it can't do

- Glass doesn't see a map, a web view or another native view, and is opaque over them.
- Glass over a video doesn't see its new frames. Paint the video again in every frame while it plays:

```dart
// _frames is an AnimationController of a second: repeat() it while the video plays, stop() it when the video does.
RepaintBoundary(
  child: CustomPaint(painter: EveryFrame(_frames), child: VideoPlayer(video)),
)

class EveryFrame extends CustomPainter {
  const EveryFrame(Listenable frames) : super(repaint: frames);

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(EveryFrame old) => false;
}
```

- Clear glass doesn't get darker under white text. Over a bright picture put a dark layer between them, black at 35 percent.
- Glass shows the page behind it, but not other glass.
- A `FadeTransition` around text on glass makes it plain grey for as long as it runs. Fade it with `DefaultGlassTextTone.opacity`.

## The round corners of an iPhone's screen

This is optional. While a page moves in or out, it can have the round corners of the screen, as in Apple's apps. On Android that works by itself. On an iPhone, from iOS 26, the app has to ask the system for them; without this code the corners of the page are square. At the end of `didInitializeImplicitFlutterEngine` in `ios/Runner/AppDelegate.swift`:

```swift
FlutterMethodChannel(
  name: "screen", binaryMessenger: engineBridge.applicationRegistrar.messenger()
).setMethodCallHandler { _, result in result(screenCorners()) }
```

Outside the class:

```swift
/// The radius of the screen's corners; 0 before iOS 26.
func screenCorners() -> Double {
  guard #available(iOS 26, *),
    let window = UIApplication.shared.connectedScenes
      .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first
  else { return 0 }
  let view = UIView(frame: window.bounds)
  view.cornerConfiguration = .corners(radius: .containerConcentric())
  window.addSubview(view)
  window.layoutIfNeeded()
  defer { view.removeFromSuperview() }
  return Double(view.effectiveRadius(corner: .topLeft))
}
```

In `main.dart`:

```dart
final corners = ValueNotifier<double>(0);

void main() {
  runApp(
    ValueListenableBuilder(
      valueListenable: corners,
      builder: (context, radius, _) => GlassApp(
        builder: (context, child) => radius == 0
            ? child!
            : MediaQuery(
                data: MediaQuery.of(context).applyDisplayCornerRadii(BorderRadius.circular(radius)),
                child: child!,
              ),
        home: const Home(),
      ),
    ),
  );
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) askForCorners();
}

Future<void> askForCorners() async {
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  corners.value = await const MethodChannel('screen').invokeMethod<double>('corners') ?? 0;
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. `RawWidgetsLocalizations` comes with the package.
- Give every control without text a `semanticLabel`, and set `tabs: true` on a `GlassSegmentedControl` that switches between pages.
- On iOS and macOS the glass follows Reduce Transparency, Increase Contrast and Reduce Motion. Your own widgets can read these settings with `GlassScope.reduceTransparencyOf` and `GlassScope.highContrastOf`. Android has no setting for transparency.
- In dark mode keep what is under the glass dark, or text on it is hard to read.

## Style presets

Default is how the package looks without a preset.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/liquid_glass/default.md)
- [Ice](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/liquid_glass/ice.md): Milky glass: nothing behind it has a sharp edge.
- [Soap bubble](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/liquid_glass/soap.md): Thin, clear glass, with the colours of a soap bubble along its edge while it is pressed.

Ice, as an example:

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    const GlassApp(
      style: GlassStyle.ice,
      home: Center(child: Text('Hello')),
    ),
  );
}
```

## Palettes

Blue, Indigo, Purple, Pink, Brown, Mint. Blue is Liquid Glass’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/code/palettes.dart), to copy into the app.

Indigo, as an example:

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'palettes.dart' as palettes;

final accent = palettes.liquidGlassPalettes
    .firstWhere((p) => p.id == 'indigo')
    .accent;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();
  runApp(
    GlassApp(
      accent: accent,
      home: const Center(
        child: Text('Hello'),
      ),
    ),
  );
}
```

## Components

The text of each, with its code in Liquid Glass, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/liquid_glass.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Liquid Glass

- [Glass](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/Glass-class.html): A pane of glass under its `child`.
- [GlassGroup](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassGroup-class.html): Lets the glass inside it flow together where it comes close, like drops.
- [GlassText](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassText-class.html): Text made of glass, such as a large clock.
- [GlassSilhouette](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSilhouette-class.html): Whatever its `child` shows, made of glass: a symbol, a logo, a drawing.
