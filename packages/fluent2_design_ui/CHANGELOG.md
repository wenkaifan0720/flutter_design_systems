## 4.0.0

Fluent 2 on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await fluent2LoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** fluent2_design_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing fluent2_design_ui draws or does changes. Take `fluent2_design_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no fluent2_design_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`fluent2_design_host.dart` is gone; what an app uses of it is in the main library.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:fluent2_design_ui/fluent2_design_ui.dart`, which carries ui_core. `Fluent2ChromeMetrics`, `Fluent2Account`, `Fluent2AccountScope`, `Fluent2Bell`, `Fluent2Page`, `Fluent2SheetPage` and `Fluent2ShellInsets` keep their names and come from `package:fluent2_design_ui/fluent2_design_ui.dart`: drop the host library's import. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `fluent2_design_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **The shell, the preview and the inventory are the example's.** `fluent2InventoryHeights`, `fluent2Inventory`, `Fluent2InventoryGallery`, `Fluent2Presentation`, `Fluent2Preview`, `fluent2ActionOf`, `Fluent2ShellTab` and `fluent2OnMedia` stand on ui_core_host and ui_core_inventory, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_host` (and `ui_core_inventory` for the inventory) to its own dependencies.
- **A preview tells the host its platform.** `Fluent2Host(platform:)` and `Fluent2App(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. The host read it from a ui_core_host `PreviewFrame` round it before: a preview that draws one platform's phone on another device passes it now.
- **A `Fluent2Pressable` in a group (`inGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.2.0

- Drive the carousel from your own pager; a swiped row opens as Fluent's does.

## 2.1.0

- Fluent's own ground by default; Fluent's danger ink by night; a check box, a radio and a switch lay out as Fluent
  React's; a row of tabs keeps its first tab's inset; a chosen option and a checked menu item wear Fluent's check
  alone; Fluent's sizes under a finger; the floor is yours; an accordion's header is Fluent's 44 tall.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Fluent 2 yours; the look's signature, as options on the theme; a theme slot and a style for every part;
  words and glyphs as widgets; nothing is held to a band; every part reads its style's sizes, shapes and edge; a state
  keeps its colour on your side; five presets as code.

## 1.0.0

- The app; one scroll bar, Fluent's; a palette swatch; the text input types come with the main library; a one-choice
  set reads as one; at `Fluent2Density.compact` a text field's words start where a select's and a date field's do;
  breaking: one palette in the package; breaking (parts library).

## 0.11.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a select or a date picker in a labelled `Fluent2FormField`
  is heard once.

## 0.10.0

- A Windows 11 flavour.

## 0.9.1

- A part's own corners; the host; a page's acts on a desk; a control's name heard once.

## 0.9.0

- Requires ui_core 0.8.4; corners on the theme; `Fluent2Pressable.radius`, `Fluent2PressFace.radius`,
  `Fluent2FocusRing.radius` and `Fluent2Flyout.radius` are nullable; deprecated `Fluent2Radius.small`, `.medium`,
  `.large`, `.xLarge` and `.x2Large`, `Fluent2ChromeMetrics.layerRadius` and `.sheetRadius`.

## 0.8.0

- Requires ui_core 0.8.3; the host; list rows; text size; the example; the README; radio groups; messages under
  fields.

## 0.7.0

- Requires ui_core 0.7.2; removed `Fluent2Layout.touchHitTarget`, `Fluent2Layout.minHitTarget` and
  `Fluent2ChromeMetrics.menuItemTouch`; new `Fluent2ThemeData.fontFamilyFallback` (`from`, `copyWith`);
  `showFluent2DateRangePicker` lets go of its calendar controller when its dialog closes; six palettes.

## 0.6.2

- Requires ui_core 0.6.1.

## 0.6.1

- `Fluent2DateBlock` and `Fluent2WeekStrip` say their weekdays and months in the app's words and digits.

## 0.6.0

- Requires ui_core 0.6.0.

## 0.5.0

- Needs ui_core 0.5.1; a field's words take Flutter's names; a dialog from 480 wide and a sheet's foot lay their
  buttons out with ui_core's `RawActionBar`; `Fluent2Combobox` and `Fluent2MultiSelect` say on their input whether
  their list is expanded.

## 0.4.1

- Needs ui_core 0.4.1; adds `Fluent2ListItem.action`, a control after the row's end; `Fluent2Combobox` and
  `Fluent2MultiSelect` ring an option only after a key, as `Fluent2Select` does; adds `Fluent2Button.danger`, for an
  act that loses something (Delete, Discard), and `danger` on `Fluent2Dialog.confirm`.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; an on/off `Fluent2IconButton` (`selected` set) and a
  `Fluent2ToggleButton` read as Flutter's `IconButton(isSelected:)` does.

## 0.3.4

- Stands on ui_core 0.3.4; labelled switches, checkboxes, and radio buttons draw their keyboard focus ring around
  the label and indicator; tab enters radio and single-choice toolbar groups once; checkboxes, switches, and
  selectable table rows each announce a single control role.

## 0.3.3

- `Fluent2FormField` builds on ui_core 0.3.2's `DesignField` (this release needs ui_core 0.3.2); a form field's info
  label no longer reads the label a second time.

## 0.3.2

- The password visibility button now responds to Tab, Space and Enter; line and area chart callouts size to their
  series names and values; data grid cells wrap long values; the disabled composer wraps its placeholder and uses a
  higher-contrast text color.

## 0.3.1

- Touch menu and list rows fill their 48 px targets. Selected rows have a
  consistent 4 px inset on all sides.
- Actions in a single-line message bar have 12 px of padding on touch devices.

## 0.3.0

- Requires ui_core 0.3.0 for keyboard navigation, screen reader support, focus handling, and route transitions;
  `showFluent2Sheet` no longer takes `transitionDuration`; `Fluent2WindowClass` is gone; `Fluent2Tooltip` and
  `Fluent2Rating` are now `StatelessWidget`s (each builds ui_core's part); dialogs and sheets.

## 0.2.1

- Reduce Motion on iPhone and iPad; counts in any language; from ui_core 0.2.1.

## 0.2.0

- Breaking: tap targets take room; any language; `Fluent2Theme.of` falls back; a `style:` on the themed parts; the
  menu theme reaches every menu; page motion of its own; heard once, with their state; deprecated: a free acrylic and
  free elevations; `Fluent2Colors.fromMap` is an expert's escape; thirty languages; toolbar groups; hover cards.

## 0.1.0

- First release; seven presets; navigation and pages; fonts and glyphs.
