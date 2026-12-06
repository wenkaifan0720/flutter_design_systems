## 4.0.0

Lacquer on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await lacquerLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** lacquer_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing lacquer_ui draws or does changes. Take `lacquer_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no lacquer_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`lacquer_host.dart` is gone.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:lacquer_ui/lacquer_ui.dart`, which carries ui_core. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `lacquer_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The inventory is the example's.** `LacquerInventory` stands on ui_core_inventory, so it lives in the package's example, `example/lib/shell/`, as code to copy: an app that used it copies its file and adds `ui_core_inventory` to its own dependencies.

## 2.1.1

- The current page takes a click, as its neighbours do.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.2

- A screen reader hears an icon button that is on (`LacquerIconButton(selected: true)`) and a list's chosen row
  (`LacquerListTile(selected: true)` with `onTap`) as selected buttons, as the other looks' toggled tools and chosen
  rows read. Off, or not chosen, they read as plain buttons, as before.

## 2.0.1

- A plain app rim keeps its requested width. Errors use the danger colour, and disabled
  controls fade the app colour into the page. An explicit state colour still takes precedence.

## 2.0.0

- 2.0: make Lacquer yours; the signature as values; a style for every part; nothing is held to a band or moved to
  meet a ratio; words as widgets; every part honours its style; a dialog's alignment; five presets as code; requires
  ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's; the
  census of choices; breaking, `lacquer_parts.dart` only; a part's look comes from, first to last; four frames;
  `LacquerTextTheme.copyWith` and `merge`.

## 0.2.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps; the main library exports
  Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do; `LacquerCommandPalette`
  lights one row, the keys'; `LacquerDialog`'s actions follow its words from 600 wide.

## 0.1.0

- First release of Lacquer; `LacquerInventory.registry` (`package:lacquer_ui/lacquer_parts.dart`); six lacquers
  (Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis), each by night and by day; a brand's Lacquer;
  `LacquerOrnament` tunes the effects; corners on ui_core's `RawStyle.corners`.
