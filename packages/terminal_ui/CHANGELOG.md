## 4.0.0

Terminal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await termLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** terminal_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing terminal_ui draws or does changes. Take `terminal_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no terminal_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`terminal_host.dart` is gone.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:terminal_ui/terminal_ui.dart`, which carries ui_core. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `terminal_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`MediaSlotImage` comes with the look.** The widget terminal_ui's pictures draw with, which shows a picture named by a slot id, came from the host layer (ui_core's `host.dart`, `ui_core_host` in ui_core 3); terminal_ui carries its own copy now, under the same name and with the same constructor, and `terminal_parts.dart` exports it, so a component copied out of the package still draws its pictures. A file that imports `ui_core_host` beside the parts library and names `MediaSlotImage` hides one of the two (`hide MediaSlotImage`).
- **The inventory is the example's.** `termInventory` and `TermInventoryGallery` stand on ui_core_inventory, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_inventory` to its own dependencies.

- **Pictures from an `ImageProvider` only.** `TermMedia(slotId:)` is gone: give `image:` an `AssetImage` or a `NetworkImage`; with none, the shade shows the `alt` words.

## 2.0.5

- The current page is a key, not a key turned off.

## 2.0.4

- A slider's cursor follows its state; the split view's divider holds one cursor; reorderable rows grow with their
  content; drags hold their cursor (ui_core 2.0.3).

## 2.0.3

- Long tab labels end with an ellipsis before the scroll chevrons and keep their number in view.

## 2.0.2

- ASCII and custom glyph frames keep their bottom border and its labels below wrapped content when the height falls
  between grid lines.

## 2.0.1

- A screen reader hears which of `TermPageDots`' dots (with `onChanged`) is the page shown: that dot reads selected
  and the others not, as `TermPagination`'s pages do.

## 2.0.0

- 2.0: make it yours; every part reads every slot that applies; checks, radios and switches, any size; the part
  themes in one place; nested corners stay concentric; content is widgets; signature options on the theme; colours as
  given; presets as code; the pointer's cursor is a slot like the rest; a fill stands clear inside its brackets.

## 1.0.1

- Requires ui_core 1.0.1 (ui_core_test 1.0.1 for the checks).

## 1.0.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's;
  `TermApp` and `TermApp.router`; a press, an open list's reveal and a frame's move settle within 150 ms (to 1%);
  `TermChip` reads as a toggle button, selected or not, as `RawSegmentedButton`'s many and Material's `FilterChip` do.

## 0.8.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps; README on the family's
  template; the main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and
  cupertino_ui do.

## 0.7.3

- The README's Languages and Forms sections.

## 0.7.2

- Requires ui_core 0.8.7 (ui_core_test 0.6.3 for the checks).

## 0.7.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks); a destructive action carries the danger's `✗` before
  its words; a part's corners stay fixed (ui_core's `cornerFreedom: fixed`).

## 0.7.0

- Requires ui_core 0.8.1 (ui_core_test 0.6.1 for the checks); `TermHost`, the one mount, in the main library; list
  rows; `TermTextField`'s doc gives a form's check (`TextFormField`'s validator, the Terminal way); the example is one
  app to copy, Shelf, a reading list (`example/lib/main.dart`); the README.

## 0.6.1

- The README opens with a first app of twelve lines (`example/lib/minimal.dart`, which the example's analysis
  compiles); the fuller setup, which loads the fonts before the first frame, follows under Theme setup.
- Needs ui_core_test 0.5.3 for the checks.

## 0.6.0

- Needs ui_core 0.7.2 (ui_core_test 0.5.2 for the checks); six palettes, each by day and by night; a tag input's
  tags, a `TermButtonGroup` and a `TermBreadcrumb` wrap as ui_core's `RawChipGroup`; the README links the docs site,
  Stint and the API reference.

## 0.5.2

- On a phone a toast stands a line clear of `TermScaffold`'s status line.

## 0.5.1

- After a meter's, a progress bar's or a bar chart's blocks, the first dot stands one dot gap from their end.

## 0.5.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a `TermTooltip` shows nothing over the `TermMenu` or `TermPopover` its control
  opened; a meter's and a progress bar's blocks stand on whole pixels.

## 0.4.0

- Needs ui_core 0.5.1; renames `termStroke` to `termStrokeWidth`; renames `TermCombobox.errorText` and
  `TermTagInput.errorText`, the words a failed search shows, to `searchFailedText`; `TermDialog`, `TermSheet` and
  `TermConfirmDialog` lay their keys out with ui_core's `RawActionBar`.

## 0.3.1

- Needs ui_core 0.4.1; `TermMenuBar` and `TermContextMenu` draw an entry marked `isDestructiveAction` in the danger
  ink; an open select or combobox keeps its field's frame or brackets on the list's ground; `TermConfirmDialog`
  focuses its no as the default.

## 0.3.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; a one-choice `TermToggleGroup` that can't be emptied
  (a segmented control) stands on `RadioGroup` too; a radio is Flutter's `RawRadio` underneath, drawn as before;
  `TermTooltip` stands on Flutter's `RawTooltip`, drawn and moving as before.

## 0.2.5

- Radios of one choice are one Tab stop; a one-choice `TermToggleGroup` that can't be emptied (a segmented control)
  is a group of radios too; stands on ui_core 0.3.4.

## 0.2.4

- `TermGrid.widthOf` counts Arabic's letter mark (U+061C) as no cell, as it counts the other direction marks.

## 0.2.3

- Terminal speaks Arabic and German as well as English.

## 0.2.2

- The number field is one keyboard stop, as a spin button is; keyboard focus is now the cursor.

## 0.2.1

- Navigation destinations keep their names at large text sizes; phone confirmation sheets start with the warning
  visible; slipway opens the run selected in the overview; deployment commands open the requested environment;
  progress bars leave room for the percentage, and toggle groups wrap their choices on narrow screens.

## 0.2.0

- Built on `ui_core` 0.3.0; `showTermDialog`, `showTermSheet`, `showTermConfirmDialog` and `showTermActionSheet`
  push `ui_core`'s `DesignDialogRoute`, no longer Flutter's `RawDialogRoute`; `TermTabBar` is a `StatefulWidget` (it
  owns a `DesignTabController`), no longer a `StatelessWidget`; `TermTabBar` is one stop for Tab, on the current tab.

## 0.1.1

- The package's tests come in three tiers.

## 0.1.0

- First release; `TermThemeData.from(palette, accentSlot:, accent:)` holds the accent to 4.5:1 (`termReadable` pulls
  a colour until it does); `TermThemeData` with night, paper and monochrome presets, `copyWith`, `lerp` and value
  equality; tap floors on the lattice; open lists by the keys.
