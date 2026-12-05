# ui_core_host

The data a design system's app shell is drawn from, and a frame that previews a screen as a phone shows it: for tools
that build whole apps in a design system on [ui_core](https://pub.dev/packages/ui_core), and for a design
system's own chrome. It depends on Flutter alone.

```yaml
dependencies:
  ui_core_host: ^1.0.0
```

```dart
import 'package:ui_core_host/ui_core_host.dart';
```

An app built on a design system's widgets does not need it: a design system's packages re-export it from their host
library (`<look>_host.dart`), beside their main library.

## The shell's data

A shell draws its bar from data the app hands it:

- `NavTab`: one destination, its glyph (and `selectedIcon`), its label, its location, a `key` for a test to tap it,
  and the `ChromeGround` its page stands on.
- `ShellAction`: the app's main act beside the tabs, its glyph, its `label` for a screen reader, whether it is the
  `accent`, and `onPressed`, run with a context under the app's navigator.
- `ChromeGround`: whether a page stands on the system's surface or on media (a reel, a camera). A page publishes its
  ground with `ChromeGroundScope`, and `ChromeGround.of(context)` reads it: on media a bar draws an opaque dark
  surface with light glyphs.

```dart
const tabs = [
  NavTab(icon: Icons.today, label: 'Today', location: '/today'),
  NavTab(
    icon: Icons.play_circle,
    label: 'Reels',
    location: '/reels',
    ground: ChromeGround.media,
  ),
];
```

The bottom inset a bar asks its pages to keep clear is ui_core's `RawShellInsets`, and how a route is presented
(a root, a pushed page, a sheet) its `RawRoutePresentation`.

## Previewing a screen

`PreviewFrame` shows what it holds as a phone of a `PreviewPlatform` shows it, by day or by night:

```dart
const PreviewFrame(
  platform: PreviewPlatform.ios,
  brightness: Brightness.dark,
  device: true,
  child: MyApp(),
)
```

- The platform is scoped to the frame: `PreviewFrame.targetPlatformOf(context)` reads it inside (and the device's own
  platform outside), and the frame's scroll behaviour follows it. A host passes it to its theme's platform, so scroll
  physics, back gestures and text handling follow the frame; nothing outside the frame changes.
- The brightness is published as the platform's, so `MediaQuery.platformBrightnessOf(context)` follows the frame.
  `PreviewFrame.maybeOf(context)` gives both (`PreviewFrameData`), or null outside a frame.
- With `device: true` the child is laid out at the platform's `PreviewDevice` size (a 411 × 914 dp Android phone, a
  390 × 844 pt iPhone) and scaled to fit; otherwise the frame's own box is the phone.

`PreviewStage` previews a page that is pushed or raised as a sheet on its own. Mounted as the home of the preview's
navigator, it raises the page over itself on the `route` you give (the system's push or sheet route) and keeps it
raised, so the page reads its presentation and its exit renders as in the app. `under` is what the page rises from
(the root a sheet covers, say); without it the page stands over a blank stage.

`MediaSlotImage` shows the picture an app bundles for a named slot (`assets/media/<slot>.jpg`, or the address
`assets/media/remote.json` gives it), and `fallback` until it loads or when there is none.

## Versions

ui_core_host follows semantic versioning: from 1.0.0 a breaking change waits for the next major release, a minor release
adds, and a patch never changes the API. It needs Flutter 3.47 or later (Dart 3.13). Its names moved here from
`package:ui_core/host.dart` in ui_core 3.0.0, unchanged.
