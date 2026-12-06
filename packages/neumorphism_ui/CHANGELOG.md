## 4.0.0

Neumorphism on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await neumorphicLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** neumorphism_ui moves to ui_core 3.1, where the scaffold the looks share and the component checklist are packages of their own (`ui_core_host`, `ui_core_inventory`), and depends on `ui_core` alone: an app that takes the look takes nothing of the preview, the shell or the component checklist. Nothing neumorphism_ui draws or does changes. Take `neumorphism_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no neumorphism_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`neumorphism_host.dart` is gone; what an app uses of it is in the main library.** It carried `package:ui_core_host/ui_core_host.dart` and three ui_core names: `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` come from `package:neumorphism_ui/neumorphism_ui.dart`, which carries ui_core. `NeumorphicShellAction`, `NeumorphicChromeScope`, `NeumorphicPage` and `NeumorphicSheetPage` keep their names and come from `package:neumorphism_ui/neumorphism_ui.dart`: drop the host library's import. An app that used the shared shell or preview through it, or imported ui_core's `host.dart` itself, imports `package:ui_core_host/ui_core_host.dart` and adds `ui_core_host` to its own dependencies. `neumorphism_parts.dart` no longer exports the host library or the component checklist: an app that used the checklist (or imported ui_core's `inventory.dart`) imports `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`MediaSlotImage` comes with the look.** The widget neumorphism_ui's pictures draw with, which shows a picture named by a slot id, came from the host layer (ui_core's `host.dart`, `ui_core_host` in ui_core 3); neumorphism_ui carries its own copy now, under the same name and with the same constructor, and `neumorphism_parts.dart` exports it, so a component copied out of the package still draws its pictures. A file that imports `ui_core_host` beside the parts library and names `MediaSlotImage` hides one of the two (`hide MediaSlotImage`).
- **The shell and the preview are the example's.** `NeumorphicTab`, `neumorphicShellAction`, `NeumorphicPresentation` and `NeumorphicPreview` stand on ui_core_host, so they live in the package's example, `example/lib/shell/`, as code to copy: an app that used one copies its file and adds `ui_core_host` to its own dependencies.
- **`NeumorphicShellAction` stands alone.** It extended ui_core_host's `ShellAction`; it carries the same fields itself now (`icon`, `onPressed`, `label`, `accent`, `key`) and is const, and `NeumorphicChromeScope.action` and `NeumorphicNavigationBar.action` take a `NeumorphicShellAction`: a `ShellAction` given there becomes a `NeumorphicShellAction` with the same fields.
- **A `NeumorphicTap` in a group (`inMutuallyExclusiveGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

- **Pictures from an `ImageProvider`.** `NeumorphicMedia(slotId:)` is gone: give `image:` an `AssetImage` or a `NetworkImage`. `NeumorphicPictureCard(slotId:)` is `image:`. With neither, the media draws its `glyph`, or the look's mark.

- **`cssLinear` and `cssRadial` are `neumorphicLinearGradient` and `neumorphicRadialGradient`** (the parts library's gradient helpers), so every public name carries the look's prefix. `dart fix --apply` renames them.

- **`NeumorphicColumnParentData`** is public: `NeumorphicGrow`'s parent data, which the API named while its class was private.

## 2.2.0

- A filled face keeps its words readable; moonstone keeps its blue act.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Neumorphism yours; every part honours its style, as Material's do; Neumorphism's signature as options; a
  theme of your own; words as widgets; nothing is held to a band; colours as given; five presets as code; nested fills
  follow their group's corners; a state keeps its signal under an app's side.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `neumorphism_host.dart` and `neumorphism_parts.dart` follow semantic versioning; pompeii's danger is a crimson,
  apart from the pigment's red.

## 0.9.3

- `NeumorphicAppShell` gives each place's root page its top on a phone or a tablet; a list row's status stays on the
  title's line while it fits; a control in a labelled `NeumorphicFormField` is heard once.

## 0.9.2

- `neumorphicLoadFonts` loads the Lucide icon font the parts draw their glyphs from, as well as Manrope;
  `NeumorphicHost` takes `density` and `shapeScheme`, next to `palette` and `brightness`; `NeumorphicTextFormField`'s
  doc says what a form's `reset()` does with a controller.

## 0.9.1

- Requires ui_core 0.8.7; a bottom sheet stops at the app's tab bar.

## 0.9.0

- Requires ui_core 0.8.6; a theme's corners and relief open within the look's bands; `NeumorphicElevation` and
  `NeumorphicThemeData.elevation` are removed; a part's own corners; `NeumorphicTap.radius` and
  `NeumorphicTapFace.radius` are nullable; a chosen segment is told by its depth and its words together.

## 0.8.0

- Requires ui_core 0.8.2; a field turning wrong, or right again, eases where it changed in one frame; new
  `NeumorphicAppShell`, the app's frame, on ui_core's `RawAdaptiveShell.branches`; new `NeumorphicRadio.suffix`; form
  fields take their column's width at every size, as a text field does.

## 0.7.0

- Requires ui_core 0.7.2; tap targets follow ui_core's floor (`RawTapTargets`); `NeumorphicLocalizations.less` and
  `.more` are no longer deprecated; `NeumorphicBreadcrumb` lays out as ui_core's chip group (`RawChipGroup`);
  `NeumorphicThemeData.from` derives its palette with ui_core's palette maths (`RawPalette`); a sixth palette, capri.

## 0.6.3

- Requires ui_core 0.6.1.

## 0.6.2

- Keyboard focus by night lights a long part with a soft light, as it lights a small one.

## 0.6.1

- The light stands at the top start; `NeumorphicTheme.of` and `maybeOf` place the light by the `Directionality`
  where they are read.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a calendar writes its days in the app's digits (`RawCalendarDayDetails.label`).

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `NeumorphicTextField.lines` and
  `NeumorphicTextArea.lines` are `maxLines`, as `TextField` names it; `NeumorphicCheckbox.error` and
  `NeumorphicCheckRow.error` are `isError`, as `Checkbox` names it.

## 0.4.3

- A `NeumorphicListTile`'s compact `action` stays at the row's end at every width.

## 0.4.2

- Stands on ui_core 0.4.1; `NeumorphicErrorState` stands in a well, as `NeumorphicEmptyState` does, and its dome
  carries a glyph; the bars of `NeumorphicColumnBars`, `NeumorphicTwoWayBars` and `NeumorphicShareBars` are printed in
  one flat ink; charts read in the page's direction; `NeumorphicTextTheme` is a value.

## 0.4.1

- When a `NeumorphicDialog`'s or a `NeumorphicBottomSheet`'s keys don't fit side by side (long labels on a phone, large text), they stack, each as wide as the slab, the main one on top. Before, they stacked at their own widths at the end, a staircase.

## 0.4.0

- `NeumorphicRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each option; `NeumorphicTooltip`
  is built on Flutter's `RawTooltip`; an empty checkbox prints no rim.

## 0.3.5

- A focused checkbox, radio or switch now stays in the wall; a disabled part keeps its moulding; a radio group takes
  its keyboard from ui_core's shared radio group, as every look's does; stands on ui_core 0.3.4; comments and test
  names describe the code rather than how it was reviewed.

## 0.3.4

- A focused slider raises its thumb, as in 0.3.1.

## 0.3.3

- `NeumorphicLocalizations.delegate` now serves every locale.

## 0.3.2

- Tappable list tiles announce their title, subtitle and note together; split menus open at the reading-order start
  of the button in both left-to-right and right-to-left layouts; phone navigation labels use the requested text size
  and wrap into additional rows; `showNeumorphicDatePicker` accepts a `today` date.

## 0.3.1

- Fixed the flat, square-edged rectangle inside text fields, Hearth’s stat tiles and other pressed wells; opening a
  split button now sinks only its chevron in the button’s own colour.

## 0.3.0

- Built on ui_core 0.3.0; `NeumorphicNumberField` is a number field on ui_core's `DesignNumberField`;
  `NeumorphicRating`'s `onChanged` can report 0.

## 0.2.1

- A date range picker's count of nights follows the app's language and its plural forms; the package's tests come in
  three tiers.

## 0.2.0

- A quality release; a press anywhere in a text field's well reaches its words, as a Material field's does; fields,
  sheets and menus no longer crash in apps set to a language other than English; a snack bar's first line and its
  glyph sit level with its act and dismiss keys; shadows are never cut flat.

## 0.1.0

- First release of the Neumorphism design system; five presets in light and dark; theme value APIs, animated
  inherited themes, custom palettes, component themes and state-resolved styles; paired shadows on one surface colour
  and no printed line.
