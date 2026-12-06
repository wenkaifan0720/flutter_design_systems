## 0.2.0

Carbon on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await carbonLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 0.1.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** carbon_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing carbon_ui draws or does changes. Take `carbon_ui: ^0.2.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **`carbon_host.dart` is gone.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:carbon_ui/carbon_ui.dart`, which carries ui_core. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `carbon_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The inventory is the example's.** `CarbonInventory` stands on ui_core_inventory, so it lives in the package's example, `example/lib/shell/`, as code to copy: an app that used it copies its file and adds `ui_core_inventory` to its own dependencies.

- **IBM Plex Sans JP is no longer bundled**, nor `carbonJapaneseFamily`: Japanese, like Chinese and Korean, is set in
  the platform's font. An app that wants Plex in Japanese bundles IBM Plex Sans JP and names it in
  `RawTypeface(fallback:)`.

## 0.1.2

- The current page takes a click, as its neighbours do.

## 0.1.1

- Drive the carousel from your own pager; a date field's calendar keeps inside its sheet; the example names Carbon's
  own ink Blue; three doc links reach their pages.

## 0.1.0

- First release; Carbon's icons (@carbon/icons) as `CarbonIcons`, drawn by `CarbonIcon` at Carbon's sizes; Carbon's
  spacing scale (`CarbonSpacing`), component sizes, focus border (keyboard only, text fields always) and productive
  motion; no tap floor beyond Carbon's own sizes.
