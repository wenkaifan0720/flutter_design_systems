## 4.0.0

Cyberdeck on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await cyberdeckLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** cyberdeck_ui depends on `ui_core`, no longer on `ui_core_host` or `ui_core_inventory`: an app that takes the look takes nothing of the preview, the shell or the component checklist. Take `cyberdeck_ui: ^4.0.0`. Nothing cyberdeck_ui draws or does changes.
- **`cyberdeck_host.dart` is gone.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:cyberdeck_ui/cyberdeck_ui.dart`, which carries ui_core. An app that used the shared shell or preview through it imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `cyberdeck_parts.dart` no longer exports the host library or `ui_core_inventory`: an app that used the checklist imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package.
- **The inventory is the example's.** `cyberdeckInventory` and `CyberdeckInventoryGallery` stand on ui_core_inventory, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_inventory` to its own dependencies.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- Scrolling tabs keep their labels clear of the edge chevrons and show an ellipsis when a label exceeds the remaining width.

## 2.1.1

- A plain app side keeps the error colour and fades the app ink on disabled controls at the requested width. A state-specific side or edge can supply its own colour.

## 2.1.0

- Every part honours its style; choices and controls at an app's size; nested fills run concentric; helpers for an
  app's own parts; presets with range.

## 2.0.0

- 2.0: make Cyberdeck yours; the look's signature, as options on the theme; the look's edge as a border; words as
  widgets; a style for every part; nothing is held to a band or moved to meet a ratio; five presets as code; painters
  for a part of your own; smaller changes; requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's;
  `CyberdeckApp` and `CyberdeckApp.router`; `CyberdeckHost`, and so `CyberdeckApp`, paints the theme's ground under
  the app.

## 0.2.0

- Requires ui_core 0.9.0, the API ui_core 1.0 keeps; the main library exports Flutter's widgets
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do; the README is on the family's template.

## 0.1.1

- The bar chart mirrors in RTL; a dialog's diamond stays on its title's first line when the title wraps; nothing of
  the phone bar shows on a pushed page once the bar has stepped away; a control in a labelled `CyberdeckFormField` is
  heard once.

## 0.1.0

- Initial release of `cyberdeck_ui` on `ui_core` `^0.8.8`; six night-first palettes, each with a designed day
  edition.
