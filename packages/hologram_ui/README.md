# hologram_ui

Flutter controls drawn as projected light: every surface is a pane of light rising from its own bottom edge, the
emitter, with a thin lit edge, a soft bloom that fades past its shape, faint raster lines and, at full projection, light
pooled under it and a little instability. Words stay crisp on top. Night is the native room; day is a lit studio with the same light.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/desktop_light.webp" width="72.7%" alt="Hologram on a 1024 × 768 desktop by day: Stint's Today with the running timer, the week's hours as columns of light and today's plan.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/phone_light.webp" width="25.2%" alt="Hologram on a 375 × 812 phone by day: the running timer card with its lit Stop key, the week's columns of light and the tab bar below.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Hologram on a 1024 × 768 desktop by night, its native room: the same Today drawn in light, lit edges over faint planes and scan lines.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/phone_dark.webp" width="25.2%" alt="Hologram on a 375 × 812 phone by night: the timer, the week's columns of light and today's plan, lit edges over the dark room.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=hologram) · [API
reference](https://pub.dev/documentation/hologram_ui/latest/)

## Install

```sh
flutter pub add hologram_ui
```

Sora and Lucide's icons come with the package.

## A first app

```dart
import 'package:hologram_ui/hologram_ui.dart';

void main() => runApp(
  HologramApp(
    title: 'Hello',
    theme: HologramThemeData.day(),
    darkTheme: HologramThemeData.night(),
    home: Builder(
      builder: (context) => Center(
        child: HologramButton.primary(
          onPressed: () => showHologramToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Surfaces

A dialog's or a command palette's route materialises the piece of light it opens: `HologramMaterialize.maybeOf(context)`
gives how far it has built, null outside one, and the dialog's panel and the palette's window rise from their emitter
with it. That is a choice, `HologramMerge`: `separate` stands the part built from its first frame. Choose it for a
subtree or one part (`HologramMergeScope`), or by kind in the theme. An app's own route wraps what it shows in a
`HologramMaterialize` of its animation, and a dialog inside builds with it:

```dart
HologramThemeData.night().copyWith(
  merges: const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
);

HologramMaterialize(animation: animation, child: HologramDialog(title: const Text('Saved')))
```

## Effects

`HologramEffects` has five dials, each 1 at the default (Calm): `raster`, `bloom`, `rise`, `instability` and `depth`.
`HologramEffects.fullProjection` turns them up (denser raster bands, a wider bloom, light pooled under raised panels,
a faint ghost of each edge, a jitter on error and a dimmed raster row on press, more parallax); `HologramEffects.plain` turns them down to a flat panel with a
lit edge. Reduce Motion stops every motion, and at rest nothing draws a frame.

```dart
HologramApp(effects: HologramEffects.fullProjection, home: ...)
```

## Your own light

One default palette, cyan by night and by day. A hue and a chroma of your own give a whole palette that still reads:

```dart
HologramThemeData.night(hue: 150, chroma: 0.12)
```

## Tap targets

A finger's tap reaches 32 by 32 at the least, the height of Hologram's menu bar, and a pointer's 24 by 24
(`HologramThemeData.tapTargets`, `HologramThemeData.defaultTapTargets` unless given). A control drawn smaller (a
checkbox's box, a page dot, a field's key) takes a tap over that much round its face; the rest keep their drawn size and
spacing. For a platform's guideline put ui_core's `RawTapTargetScope` round the app, and Hologram keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: HologramApp(theme: HologramThemeData.day(), home: const Today()),
)
```

## On the web

The light is one fragment shader. `HologramApp` compiles it before the first frame, so a first press never waits for
it. Safari runs the WebAssembly build (Skwasm) only when the app's `web/flutter_bootstrap.js` allows WebKit; the
example's does:

```js
_flutter.loader.load({
  config: { wasmAllowList: { blink: true, webkit: true, gecko: false, unknown: false } },
});
```
