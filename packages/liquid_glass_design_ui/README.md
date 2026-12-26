# liquid_glass_design_ui

A glass material for Flutter that bends, scatters and lights the page behind it, and answers a finger, with the parts of a whole app made of
it: controls, bars, navigation, dialogs and menus, fields, pickers, lists and charts.

This is an independent package, not affiliated with or endorsed by Apple. Liquid Glass is Apple's name for the material of its own
platforms.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/desktop_light.webp" width="72.7%" alt="Liquid Glass on a 1024 × 768 desktop in light mode: the glass sidebar, a list of projects, and one open with its stage, budget and chart.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/phone_light.webp" width="25.2%" alt="Liquid Glass on a 375 × 812 phone in light mode: a list of tasks running under the glass tab bar, with glass buttons and a search field.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Liquid Glass on a 1024 × 768 desktop in dark mode: the same project open beside the list and the glass sidebar.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/phone_dark.webp" width="25.2%" alt="Liquid Glass on a 375 × 812 phone in dark mode: the same tasks under the glass tab bar.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass) · [API
reference](https://pub.dev/documentation/liquid_glass_design_ui/latest/)

## Install

```sh
flutter pub add liquid_glass_design_ui
```

The package has no icons of its own. The samples take theirs (`Symbols.share`) from
[material_symbols_icons](https://pub.dev/packages/material_symbols_icons); any icon widget will do.

## A first app

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() => runApp(const GlassApp(home: Home()));

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF3478F6), Color(0xFFFFB35C)]),
    ),
    child: Center(
      child: GlassButton(onPressed: () {}, child: const Text('Save')),
    ),
  );
}
```

In a browser, run it with WebAssembly (see [On the web](#on-the-web)):

```sh
flutter run -d chrome --wasm
```

`GlassApp` is a `WidgetsApp` that loads the glass's shaders before the first frame and puts an opaque page colour under every page. Glass shows
what was painted before it, so there always has to be something opaque there. An app with its own `WidgetsApp` puts a `GlassHost` in its
`builder`, round the navigator. A router's pages are `GlassPage`s.

Glass is light or dark as the phone is, whatever the app's own theme says. An app that is always dark, or lets people choose, passes that on as
the `brightness` of its `GlassApp` or `GlassHost`. In a `MaterialApp`'s `builder` that is `Theme.of(context).brightness`.

## The material

- `Glass` is one pane: regular or clear, a capsule or a rounded rectangle, light or dark, tinted. With a `GlassTouch` it answers a finger.
- `GlassGroup` lets the panes inside it flow into one another when they come close.
- `GlassUnfold` is glass that opens out of a button. `GlassMenu` is built on it.
- `DefaultGlassTextTone` sets words on glass in primary, secondary or tertiary ink that keeps its contrast over any page.

Glass that comes into a `GlassGroup` comes out of the nearest glass within reach. Where there is none it comes where it stands, as Apple's
does: the page behind it blurs first and its light follows, while what lies on it comes blurred and is sharp last; going, the other way
round. With `from` it names the glass it comes out of and goes back into, by its key: a `Glass`, a `GlassButton` or a `GlassButtonGroup` of
the group, however far away. Reaching across the page is this package's own; Apple's glass has no such setting. Where the glass it names goes
as it comes, the one turns into the other, as two views of one glass effect ID do in Apple's containers:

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

Glass of one `union` in a `GlassGroup` is drawn as one glass, as with Apple's `glassEffectUnion`: a `Glass`, a `GlassButton` or a
`GlassButtonGroup` with the same value. The first of them gives its shape, its tint and its kind of glass, and the one glass covers the box
around all of them; round buttons become one capsule. What lies on each stays where it is, with its own touch, focus and name, and a finger
on any of them is answered by the one glass. As one joins, its own glass goes at once and the one glass springs over to it; as it parts, the
one glass springs back and its own grows again in its place. Alone in its union, or outside a group, glass is drawn as without one.

A picture the app takes of a part of itself, with `RenderRepaintBoundary.toImage`, has the glass in it.

### Corners that follow their container

What lies near the corner of a card looks right with corners that run along the card's. `GlassShape.concentric` gives them to glass, a button
or a card, and `GlassConcentricClip` cuts a picture to them. Each corner is as round as the container's less the distance to its sides, as with
Apple's `ConcentricRectangle`:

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

Cards, the rows of a list, sheets, popovers and the page itself are containers. `GlassContainerShape` makes one of a box of your own.

## The parts

The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/) has every part live, with its code. Each
works with the keyboard and screen readers, right to left and at large text sizes, and speaks the app's language. On a phone and a tablet
a part answers a finger; on a desktop it takes a Mac's sizes and menus.

Tab goes through the bar, then the page from top to bottom, then what is at its foot, also where the page has scrolled under its bars. That needs
no code; only a `FocusTraversalGroup` of your own round a whole page takes a `GlassTraversalPolicy`.

Give a `GlassSegmentedControl` that changes what the page shows, such as its sections, `tabs: true`, so that a screen reader hears tabs.

## On a desktop

On macOS, Windows and Linux, and in a browser there, the parts have a Mac's sizes: words of 13 points, buttons of 24, 28 and 36, rows of 32.
Menus and the time in a date picker work as a Mac's do, and a switch and a slider are drawn as a Mac's. `GlassSizes` chooses for itself:

```dart
// A finger's sizes everywhere, as for a touch screen on a counter.
GlassSizes.touch(child: GlassApp(home: const Home()))
```

`GlassSizes.desktop` gives a Mac's sizes to a part of an app, such as a dense table, and `GlassSizes.isDesktopOf(context)` tells an app's own
widgets which they stand among.

## Platforms

Flutter 3.47 or later. Tested on an iPhone Air and a Pixel 10, on iPhone and iPad simulators and in Chrome. It also builds for macOS, where it
has not been tested on a device yet; Windows and Linux are untested.

### The round corners of an iPhone's screen

A page has the screen's round corners while it moves in or out. Flutter tells their radius on Android 12 and later, so there it works by itself.
On an iPhone it doesn't, and the page moves with square corners until the app gives the radius. From iOS 26 on UIKit tells it. In
`ios/Runner/AppDelegate.swift`, at the end of `didInitializeImplicitFlutterEngine`:

```swift
FlutterMethodChannel(
  name: "screen", binaryMessenger: engineBridge.applicationRegistrar.messenger()
).setMethodCallHandler { _, result in result(screenCorners()) }
```

and outside the class:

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

## The accent

A chosen row, a slider's line, the chosen tab and the keyboard's ring wear the app's accent, the system's blue unless you give your own:

```dart
GlassApp(accent: GlassAccent.from(const Color(0xFF6155F5)), home: const Home())
```

Words in the accent lie on the page, and white words lie on it, so choose a colour that stands out against white and, in
dark mode, against black. A `GlassAccent` can also take four tones: for light and for dark mode, each with one for Increase Contrast.

`tint` dyes one part, for the one thing that matters most on a screen. The words on a tinted button are white on every colour, as Apple's are.
On yellow, mint and cyan white is hard to read, so give them a dark `color`:

```dart
GlassButton(
  tint: const Color(0xFFFFCC00),
  color: const Color(0xFF000000),
  onPressed: () {},
  child: const Text('Add to trip'),
)
```

With Increase Contrast a tint gets deeper, so that its words are easier to read.

## A style for the glass

A style sets how all the glass of an app looks and moves. `GlassStyle.standard`, the default, is Apple's glass; two are this package's
own:

- `ice`: milky and matt, in an even tone of its own, light in light mode and grey in dark mode, so that nothing behind it keeps an edge;
  its rim is a soft glow. Hard, it keeps its place and size under a finger and answers with light.
- `soapBubble`: thin and clear, hardly bending the page, and calm under its words. While it is pressed a thin film's colours show along its
  rim. Light, it swings a breath past its place, once.

```dart
GlassApp(style: GlassStyle.ice, home: const Home())
```

A style of your own sets how the glass lets the page through, frosts and bends it (`GlassOptics`) and how it moves under a finger
(`GlassFeel`). A style has no colour of its own: in every style glass takes the app's accent, and a part its own tint.

```dart
const lens = GlassStyle(
  optics: GlassOptics(frost: .4, thickness: 2),
  feel: GlassFeel(bounciness: 0),
);
```

Words stay easy to read on every style's glass. With Reduce Transparency or Increase Contrast glass is drawn as Apple draws it for those
settings, and with Reduce Motion every style moves as Apple's does. The
[docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/#styles) shows them side by side, light and dark.

## How tinted the glass is

`tintAmount` sets how tinted all glass is, as the Tint Amount slider in Apple's settings (Appearance, Liquid Glass) does: from -1, its clear
end, where glass lets more of the page through and frosts it less, through 0, its default, to 1, its tinted end, where glass is more opaque
and frosted more. It goes on `GlassApp`, `GlassHost`, or a `GlassScope` for part of a page, and works in every style.

```dart
GlassApp(tintAmount: -.5, home: const Home())
```

No platform tells an app where its user has set Apple's slider, so an app that wants to follow it offers a setting of its own. A new amount
draws only the glass again, so a slider can be bound to it. With Reduce Transparency the amount changes nothing, and with Increase Contrast
only the frost follows it, as on Apple's.

## One part's own glass

`GlassSettings` sets the style, the tint amount, or no glass at all, for whatever it goes round: one button, a bar, a screen. Each that it
leaves null is as around it, and an inner one goes first. It starts no page, so the glass in it still sees all of the page.

```dart
GlassSettings(glass: false, child: GlassTabBar(index: tab, onChanged: choose, tabs: tabs))
```

Off glass, a part has the colours of glass with Reduce Transparency, opaque, with its chosen place and its press. A button in a bar or in
a sidebar's head has no background, as Apple's `hidesSharedBackground` leaves it, and one in a colour of its own keeps that, flat. Such a
part takes no picture of the page, so it costs less to draw than glass. In a `GlassGroup` glass of other settings stands apart, and the
glass of a union takes the first one's settings. The system's settings go first.

## Settings

The glass follows the system's Reduce Transparency, Increase Contrast and Reduce Motion. `GlassScope.reduceTransparencyOf` and
`GlassScope.highContrastOf` tell an app's own colours on glass what the glass does: clear glass turns dark with either of them, and
the default colour of text and icons on it turns white, so words an app gives a colour of their own should turn light then. In dark mode,
words on glass over a light page are hard to read, on Apple's glass as on this one, so keep dark content under glass in dark mode. On iOS and
macOS the transparency setting is read again when the app comes back to the front. Android has no such setting, and Flutter passes high
contrast on only on iOS.

## Speed

Glass blurs the page under it once and keeps that while the page stays the same. A page at rest draws nothing, and a press on one piece
leaves the others alone. In Chrome on a MacBook Pro with M4 Pro, a phone-size page with a navigation bar and a tab bar scrolls at 120 frames a
second, and a slider or the tab bar follows a finger at the same rate.

Glass was measured on two phones with 120 Hz screens, in a profile build with Flutter 3.50.3. An iPhone Air draws 119 to 120 frames a second in
everything we tried: scrolling under bars, long lists, tabs, menus, sheets, dialogs and page changes. A Pixel 10 draws 116 to 120 while a page
scrolls under the bars, about 100 in a whole app with a long list, and 97 to 111 while tabs, menus, sheets, dialogs and pages open or change.

The first start after installing takes longer than later ones, as the phone prepares the shaders once: 0.7 s to the first picture on the iPhone
Air and 0.6 s on the Pixel 10. Later starts take 0.1 and 0.2 s.

When the page itself is painted again, all the glass over it blurs again. So:

- Put what repaints often, such as a counter, in a `RepaintBoundary`. Then only the glass near it blurs again.
- Keep the size of what moves, and move what is inside it with a `Transform` or in a `Stack` of fixed size: a change of size paints the
  page again.
- In a long list use plain rows, and keep glass for the bars and controls.
- A `GlassListSection` builds all of its rows at once. From about 200 rows on use a `GlassSliverListSection` in a `CustomScrollView`: it builds
  only those on the screen.

## On the web

Run and build the app with WebAssembly. Flutter then draws with its Skwasm renderer, which this glass is made for.

```sh
flutter run -d chrome --wasm
flutter build web --wasm
```

Chrome runs that build by itself. Safari, on a Mac and on an iPhone, gets it only when the app asks for it. Copy this into the app as
`web/flutter_bootstrap.js` (the example has it):

```js
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: { wasmAllowList: { webkit: true, gecko: true } },
});
```

On a phone the browser may lay a grey of its own over the whole page on a tap. This line in the `<head>` of `web/index.html` keeps it off:

```html
<style>html{-webkit-tap-highlight-color:transparent}</style>
```

The first time somebody opens the app, the browser compiles the shaders, and the launch screen stays up to two seconds longer for that. What
opens later, as a menu or a sheet, is compiled in the seconds after that, while nobody presses. A tap in the first thirteen seconds or so may
wait for it, up to half a second. From then on, and on every later visit, the browser has it all.

These two headers let Skwasm draw on a thread of its own. Chrome and Safari's engine draw the glass as fast without them. Firefox draws up to
twice as many frames with them. Use them with Flutter 3.50 or later: on 3.47 the web engine can fail with a memory error.

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

With the second one the page can only show pictures from other sites that allow it.

A build without `--wasm`, and a browser that can't run WebAssembly, draw with CanvasKit, which is too slow for glass: 1 to 40 frames a second on a
fast Mac. Glass is a plain fill there, as with Reduce Transparency. `GlassApp(glassWithoutWasm: true)` draws it all the same.

## Known limits

- Glass doesn't see native views, such as a map, a web view or a video in one. Over them it is a solid plate.
- Glass sees a video or a camera's picture in a Flutter `Texture`, but isn't told of its new frames: at rest it keeps the one it saw last. Paint
  the texture again every frame while it plays, and the glass goes with it. That costs what glass over a scrolling page does.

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
- Glass below a `CompositedTransformFollower` that itself lies inside a `GlassGroup` follows a frame late while it moves: a follower's
  new place is known only once it is drawn. Glass on its own comes out right.
- Menus, popovers and sheets lie on regular glass even where the page uses clear glass, so that what is on them can be read.
- On a wide screen, a sheet card of one height that a keyboard leaves too little room turns opaque on the sheet's own spring once it fills
  that room, some 0.3 s after Apple's, which fades along with the keyboard: Flutter tells how high the keyboard is now, not where it will stop.
- Secondary and tertiary words take their step from the glass right under them, so in a layer of their own (an `Opacity`, a
  `FadeTransition`) they show as a flat grey while it lasts: fade them with `DefaultGlassTextTone.opacity`. On light clear glass over a page
  darker than the step, a darkening step turns back up where it would go below black.
