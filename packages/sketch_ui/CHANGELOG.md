## 4.0.0

Sketch on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await sketchLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** sketch_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing sketch_ui draws or does changes. Take `sketch_ui: ^4.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself. There is no sketch_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`sketch_host.dart` is gone.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:sketch_ui/sketch_ui.dart`, which carries ui_core. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `sketch_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The inventory is the example's.** `SketchInventory` stands on ui_core_inventory, so it lives in the package's example, `example/lib/shell/`, as code to copy: an app that used it copies its file and adds `ui_core_inventory` to its own dependencies.

## 2.1.1

- The current page takes a click, as its neighbours do.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.2

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.1

- Long tab labels keep their first letters and end with an ellipsis, including beside an icon.

## 2.0.0

- 2.0: make Sketch yours; the look's signature, as options on the theme; measures and motion on the theme; the two
  hands are typefaces; glyphs and tokens on the theme; words as widgets; a style for every part; lines keep their
  state; nothing is held to a band or moved to meet a ratio; five presets as code; helpers for an app's own parts.

## 0.3.0

- Requires ui_core 1.0.0; `SketchApp`: the app, on Flutter's widgets layer, as `CupertinoApp` is; breaking: one
  palette; breaking: a smaller main library; breaking: the labels keep their hand; corners in pairs; drawn by hand all
  the way through; `SketchIcon` and `SketchIcons`; a tree's rows line up at every depth.

## 0.2.0

- Requires ui_core 0.9.0; one import draws an app; `sketch_parts.dart` and `sketch_host.dart` follow semantic
  versioning; `SketchOtpField` with no `semanticLabel` is named by the app's localizations (ui_core's
  `oneTimeCodeLabel`); `SketchSideNavigation`, the scaffold's side column from 1024 wide, takes any footer.

## 0.1.0

- First release of Sketch; `SketchInventory.registry` (`package:sketch_ui/sketch_parts.dart`); the pencil;
  `SketchEffects` tunes the decorative layers; corners on ui_core's `RawStyle.corners`; a date field writes the day in
  the app's locale ("Nov 23, 2026" in English); keyboard focus is drawn in the part, shown under the keyboard alone.
