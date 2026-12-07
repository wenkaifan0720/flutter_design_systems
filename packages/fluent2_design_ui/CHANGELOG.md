## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `Fluent2ThemeData.tintedGround` is `tintedBackground`,
  `Fluent2ToneColors.ink` is `foreground`, `Fluent2BadgeFace.ink` is `foreground`, `Fluent2ButtonFace.ink` is
  `foreground`, `Fluent2TagFace.ink` is `foreground`, `Fluent2BadgeFace` is `Fluent2BadgeColors`, `Fluent2ButtonFace`
  is `Fluent2ButtonColors`, `Fluent2TagFace` is `Fluent2TagColors`, `Fluent2ButtonMetrics.sideRoom` is `sidePadding`,
  `Fluent2ButtonMetrics.glyphRoom` is `iconOnlyPadding`, `Fluent2ButtonBox.face` is `colors`, `Fluent2ButtonBox.rim`
  is `elevationBorder`, `Fluent2ButtonLook.face` is `colors`, `Fluent2ButtonLook.box(face:)` is `colors:`,
  `Fluent2ButtonLook.touchFloor` is `minTapTargetSize`, `Fluent2ButtonLook.sideRoom` is `sidePadding`,
  `Fluent2Pressable.faceAlignment` is `childAlignment`, `Fluent2PressFace.faceAlignment` is `childAlignment`,
  `Fluent2PressFace` is `Fluent2PressTarget`, `Fluent2OptionFace` is `Fluent2OptionSurface`, `Fluent2MenuRowFace` is
  `Fluent2MenuRowSurface`, `Fluent2TabFace` is `Fluent2TabSurface`, `Fluent2PaneItemFace` is `Fluent2PaneItemSurface`,
  `Fluent2ChoiceFace` is `Fluent2ChoiceFocusRing`, `Fluent2HangRoom` is `Fluent2HangingIndent`, `Fluent2WinRimPainter`
  is `Fluent2WinElevationBorderPainter`, `Fluent2WinRim` is `Fluent2WinElevationBorder`, `Fluent2PartInk` is
  `Fluent2PartContentStyle`, `Fluent2PartInk.words` is `textStyle`, `Fluent2MediaGround` is `Fluent2MediaBackground`,
  `Fluent2Layer.groundOf` is `backgroundOf`, `Fluent2Layout.touchFace` is `controlExtent`, `Fluent2Layout.tapFloorOf`
  is `minTapTargetOf`, `Fluent2ChromeMetrics.menuItemWordsInset` is `menuItemTextInset`, `Fluent2Sparkline.ground` is
  `background`, `Fluent2LineChart.ground` is `background`, `Fluent2AreaChart.ground` is `background`,
  `Fluent2PieChart.ground` is `background`, `fluent2TouchWordsLine` is `fluent2TouchTextLine`, `fluent2PlaceholderInk`
  is `fluent2PlaceholderColor`, `fluent2FieldFace` is `fluent2FieldColors`, `fluent2FlyoutFace` is
  `fluent2FlyoutColors`, `fluent2ChosenInk` is `fluent2ChosenColor`, `fluent2WordsWidth` is `fluent2TextWidth`,
  `fluent2OwnWord` is `fluent2LocalizedString`, `fluent2KeepsRim` is `fluent2KeepsBorder`, `fluent2StateRim` is
  `fluent2StateBorder`, `fluent2Rim` is `fluent2Border`, `fluent2FaceSize` is `fluent2IndicatorSize`,
  `fluent2OnTintedGround` is `fluent2OnTintedBackground`, `fluent2WellWash` is `fluent2WellOverlay`,
  `fluent2SolidGround` is `fluent2SolidBackground`, `fluent2Words` is `fluent2Text`, `fluent2OwnWords` is
  `fluent2OwnTextStyle`, `fluent2EasedInks` is `fluent2EasedColors`, `fluent2ChosenRow(ink:)` is `color:` and
  `Fluent2FieldFace` is `Fluent2FieldColors`.
- **Deprecated, going in 5.0:** `fluent2MaterialWords` and `fluent2CupertinoWords`. `Fluent2App` and `Fluent2Theme`
  install what Fluent 2's parts need; your own Material or Cupertino widgets take flutter_localizations' delegates.
- A full-screen `Fluent2SheetPage` pushes a `Fluent2PageRoute`, the route `Fluent2App` pushes for every page, in place
  of a `MaterialPageRoute`.
- The keyboard focus ring follows ui_core's `RawFocusShown`, as the other parts' rings do.
- The API docs use plain Flutter words: background, foreground, text colour, padding, border, overlay.

## 4.0.0

Fluent 2 on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await fluent2LoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** fluent2_design_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing fluent2_design_ui draws or does changes. Take `fluent2_design_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no fluent2_design_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`fluent2_design_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:fluent2_design_ui/fluent2_design_parts.dart`. `Fluent2ChromeMetrics`, `Fluent2Account`, `Fluent2AccountScope`, `Fluent2Bell`, `Fluent2Page`, `Fluent2SheetPage` and `Fluent2ShellInsets` keep their names and come from `package:fluent2_design_ui/fluent2_design_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `fluent2_design_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`fluent2InventoryHeights`, `fluent2Inventory`, `Fluent2InventoryGallery`, `Fluent2Presentation`, `Fluent2Preview`, `fluent2ActionOf`, `Fluent2ShellTab` and `fluent2OnMedia` are gone.** An app's navigation is `Fluent2AppShell`; the preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `Fluent2Host(platform:)` and `Fluent2App(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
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
