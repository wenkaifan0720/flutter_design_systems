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

A picture the app takes of a part of itself, with `RenderRepaintBoundary.toImage`, has the glass in it.

## The parts

The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/) has every part live, with its code. Each
works with the keyboard and screen readers, right to left and at large text sizes, and speaks the app's language. On a phone and a tablet
a part answers a finger; on a desktop it takes a Mac's sizes and menus.

## On a desktop

On macOS, Windows and Linux, and in a browser there, the parts have a Mac's sizes: words of 13 points, buttons of 24, 28 and 36, rows of 32.
Menus and the time in a date picker work as a Mac's do. `GlassSizes` chooses for itself:

```dart
// A finger's sizes everywhere, as for a touch screen on a counter.
GlassSizes.touch(child: GlassApp(home: const Home()))
```

`GlassSizes.desktop` gives a Mac's sizes to a part of an app, such as a dense table, and `GlassSizes.isDesktopOf(context)` tells an app's own
widgets which they stand among.

## Platforms

Flutter 3.47 or later. Tested on an iPhone Air and a Pixel 10, on iPhone and iPad simulators and in Chrome. It also builds for macOS, where it
has not been tested on a device yet; Windows and Linux are untested.

## The accent

A chosen row, a slider's line, the chosen tab and the keyboard's ring wear the app's accent, the system's blue unless you give your own:

```dart
GlassApp(accent: GlassAccent.from(const Color(0xFF6155F5)), home: const Home())
```

Words in the accent lie on the page, and white words lie on it, so choose a colour that holds 3:1 against white and, in dark
mode, against black. A `GlassAccent` can also take four tones: for light and for dark mode, each with one for Increase Contrast.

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

With Increase Contrast a tint gets deeper until its words read at 4.5:1.

## A style for the glass

A style sets how all the glass of an app looks and moves. `GlassStyle.standard`, the default, is Apple's glass; three are this package's
own:

- `ice`: frosted the most, with a bright edge; hard, it keeps its place under a finger and answers with light.
- `soapBubble`: a clear film in faint colours that drift as it moves, hardly bending the page.
- `crystal`: clear and nearly sharp, bending the page strongly at its rim, where colours part as in a prism; hard, as ice is.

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

Words on a style's glass read at 4.5:1 or better. With Reduce Transparency or Increase Contrast glass is drawn as Apple draws it for those
settings, and with Reduce Motion every style moves as Apple's does. The
[docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/#styles) shows them side by side, light and dark.

## Settings

The glass follows the system's Reduce Transparency, Increase Contrast and Reduce Motion. `GlassScope.reduceTransparencyOf` and
`GlassScope.highContrastOf` tell an app's own colours on glass what the glass does: clear glass turns dark with either of them, and
the default colour of text and icons on it turns white, so words an app gives a colour of their own should turn light then. In dark mode, words on glass over a light page fall to about 2:1,
on Apple's glass as on this one, so keep dark content under glass in dark mode. On iOS and macOS the transparency setting is read again
when the app comes back to the front. Android has no such setting, and Flutter passes high contrast on only on iOS.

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
opens later, as a menu or a sheet, is compiled in the seconds after that, while nobody presses. A tap before about ten seconds may wait for
it, up to half a second. From then on, and on every later visit, the browser has it all.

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
