## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `RetroDesktopColors`: `controlFace` and `highlightFaceTop`, `highlightFaceMiddle` and `highlightFaceBottom` are
    `controlSurface` and `highlightSurfaceTop`, `highlightSurfaceMiddle` and `highlightSurfaceBottom`, in `copyWith`
    too.
  - `RetroDesktopTitleBar.lit` is `highlighted`; `RetroDesktopPattern.ink` is `color`, in `RetroDesktopPattern.bitmap`
    too; `RetroDesktopHatchBars.spanWords` is `spanLabel`; `RetroDesktopBarNote.words` is `text`;
    `RetroDesktopTypeface.faces` is `typefaces`.
  - `retroDesktopWidgetsWords` is `retroDesktopWidgetsLocalizationsDelegate`.
  - In `retro_desktop_parts.dart`: `RetroDesktopTooltipFace`, `RetroDesktopWords` and `RetroDesktopFaceScale` are
    `RetroDesktopTooltipSurface`, `RetroDesktopSlotText` and `RetroDesktopSurfaceScale`; `retroDesktopCheckFace`,
    `retroDesktopFace`, `retroDesktopFaceRim`, `retroDesktopButtonFaceHeight`, `retroDesktopSmallButtonFaceHeight`,
    `retroDesktopMenuRowLit`, `retroDesktopLitRow` (its `lit` is `highlighted`), `retroDesktopHeldGround` and
    `retroDesktopWordsOr` are `retroDesktopCheckSurface`, `retroDesktopSurface`, `retroDesktopEdgeWidth`,
    `retroDesktopButtonSurfaceHeight`, `retroDesktopSmallButtonSurfaceHeight`, `retroDesktopMenuRowHighlighted`,
    `retroDesktopHighlightRow`, `retroDesktopHeldWell` and `retroDesktopTextOr`; `RetroDesktopReach.floor` is
    `minimumSize`; `RetroDesktopBeside.minWords` is `minTextWidth`; `RetroDesktopArtPainter.inks` is `colors`;
    `retroDesktopBareEditor(hintWords:)` is `hintWidget`; `retroDesktopJoinedRing(rim:)` is `outlineWidth`.
- **Deprecated, going in 5.0:** `retroDesktopMaterialWords` and `retroDesktopCupertinoWords`. `RetroDesktopApp` and
  `RetroDesktopTheme` install what Retro Desktop's parts need; your own Material or Cupertino widgets take
  flutter_localizations' delegates.
- No `intl`: `RetroDesktopLocalizations` formats dates, numbers and percentages with ui_core's
  `RawWidgetsLocalizations`, with no `initializeDateFormatting`. A calendar day's accessible name is ui_core's full
  date, with its weekday ("Friday, November 6, 2026"); a range calendar's readout shows its days as the look's date
  field does ("Nov 6, 2026").
- A chart shows its focus ring only when the keyboard moved the focus there, as every other part does.
- The parts hear of a window resize when the window class changes, not at every pixel: `RetroDesktopTheme` sets the
  theme for the window once, where it stands.
- `RetroDesktopWell` is a face to ui_core's keyline checks in its own right, with no marker around it.
- The API docs use plain Flutter words: text colour, surface, typeface, background, edge, light and dark mode.

## 4.0.0

Retro Desktop on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await retroDesktopLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** retro_desktop_ui depends on `ui_core` alone. Take `retro_desktop_ui: ^4.0.0`. Nothing retro_desktop_ui draws or does changes.
- **A typeface without its `capHeight` centres on the reading face's (Atkinson Hyperlegible Next) capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`retro_desktop_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:retro_desktop_ui/retro_desktop_parts.dart`. `RetroDesktopChromeMetrics`, `RetroDesktopChromeScope`, `RetroDesktopPage` and `RetroDesktopSheetPage` keep their names and come from `package:retro_desktop_ui/retro_desktop_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `retro_desktop_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`retroDesktopInventoryHeights`, `retroDesktopInventory`, `RetroDesktopInventoryGallery`, `RetroDesktopTab`, `RetroDesktopShellAction`, `retroDesktopAppAction`, `RetroDesktopPresentation` and `RetroDesktopPreview` are gone.** An app's navigation is `RetroDesktopAppShell`; the preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `RetroDesktopHost(platform:)` and `RetroDesktopApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the device's. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `RetroDesktopPressable` in a group (`inGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

- **Pictures from an `ImageProvider`.** `RetroDesktopMedia(slotId:)` is `image:` (an `AssetImage` or a `NetworkImage`, say), with `placeholder:` standing in while it loads, when it fails or when it is null. `RetroDesktopPictureCard(slotId:)` is `image:`; a card with neither `image` nor `art` shows the system's mark. `MediaSlotImage` is gone too.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.1.1

- A slider's cursor follows its state; the reorderable list grabs; drags hold their cursor (ui_core 2.0.3).

## 2.1.0

- 2.1: every style slot, and presets with range; every part reads every slot that applies; the tap target is a
  floor; button strips are buttons; states keep their signal under a plain side; a held segment reads in a one-bit
  palette; for parts of your own; presets with range; make it yours.

## 2.0.0

- Retro Desktop goes from 0.9 to 2.0; everything the look draws is a setting; colours as given; words are widgets; a
  theme and a style for every part; every style says what it reads; an app's drawn glyph keeps its size; text styles
  by role; signature options; presets as code; glyphs by role; faces as ui_core's `RawTypeface`; tokens of your own.

## 0.9.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `retro_desktop_host.dart` and `retro_desktop_parts.dart` follow semantic versioning; a labelled `RetroDesktopSelect`
  is heard once.

## 0.8.2

- A page's own bar under `RetroDesktopAppShell` on a desk of windows keeps to its windows too;
  `RetroDesktopTextField`'s doc says what a `RawForm`'s `reset()` does to it.

## 0.8.1

- Requires ui_core 0.8.7; fields keep to a line that reads.

## 0.8.0

- Requires ui_core 0.8.4; `RetroDesktopAppShell` and `RetroDesktopAppShell.branches`; `RetroDesktopAppAction` (icon,
  label, onPressed, accent), in the main library; a text field checks itself in a `RawForm`; in one column every field
  takes the column's width, as Material's fields do; a list row's name reads its status tag.

## 0.7.1

- The light stands at the top start; `RetroDesktopPixelGrid` draws by the reading direction of its box (`direction`,
  `litFromRight`); the README's floor line names ui_core's touch floor, 40.

## 0.7.0

- Requires ui_core 0.7.2; tap targets follow ui_core's floor (`RawTapTargets`); `RetroDesktopBreadcrumb` and
  `RetroDesktopToolbar` lay out as ui_core's chip groups (`RawChipGroup`); `RetroDesktopThemeData.from` derives its
  palette with ui_core's palette maths (`RawPalette`); a sixth palette, lime.

## 0.6.1

- A `RetroDesktopSegmentedButton`'s segments and a `RetroDesktopRadioGroup`'s options measure their words again
  when the font they are drawn in arrives.

## 0.6.0

- Requires ui_core 0.6.0; `RetroDesktopDialog` takes `constraints`, as Material's `Dialog` does; the day numbers in
  `RetroDesktopCalendar` (ui_core's calendar, `RawCalendarDayDetails.label`) and in `RetroDesktopDatePicker` are in
  the app's digits.

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `RetroDesktopInputOtp.obscure` is `obscureText`,
  as `TextField` names it; `RetroDesktopCheckRow.error` and `RetroDesktopPressable.error` are `isError`, as `Checkbox`
  names it; `RetroDesktopPartHead.open` and `RetroDesktopTreeRow.open` are `isExpanded`, as `ExpansionPanel` names it.

## 0.4.1

- `RetroDesktopDialogAction` takes `isDestructiveAction`; `RetroDesktopGlyphs.signOut` turns with the text;
  `RetroDesktopDatePicker` and `showRetroDesktopDatePicker` take a `today`, as Material's `currentDate` does; a
  `RetroDesktopChart` whose values are all zero stands on a scale from 0 to 1.

## 0.4.0

- `RetroDesktopRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each option;
  `RetroDesktopTooltip` is built on Flutter's `RawTooltip`.

## 0.3.3

- A radio group takes its keyboard from ui_core's shared radio group, as every look's does; stands on ui_core 0.3.4.

## 0.3.2

- A chart's axes are measured again when a face arrives after the first frame, in the reader's locale. An Arabic
reader's values (on the web their digits come from a fallback face fetched after the first frame) read whole instead
of ending in "…٤", and the day letters under the chart are no longer clipped.

## 0.3.1

- Keyboard focus follows the rounded ends of Platinum button groups, toggles and split buttons;
  `RetroDesktopFormField` takes `mergeSemantics`, as ui_core's field does; moving the pointer away from an open menu
  clears its title and row highlight immediately.

## 0.3.0

- Needs ui_core 0.3.0; `RetroDesktopWindowSizeClass` is gone; `RetroDesktopTabBar` calls `onChanged` only when the
  tab changes; `RetroDesktopNumberField` is a field you type in (ui_core's `DesignNumberField`); `RetroDesktopTooltip`
  is a `StatelessWidget` (ui_core's `DesignTooltip` holds the state).

## 0.2.1

- Retro Desktop on ui_core 0.2.1; reduce Motion on iOS; focus goes back to what opened a popover; tests in two
  tiers.

## 0.2.0

- Retro Desktop on ui_core 0.2.0; selecting text with the theme under your home page; a tap lands where the control
  is; calendars fit a phone; night lighting; only the front window is active; alerts and side sheets stand below the
  menu bar; pages change in place; menus come and go at once; an open list shows its choice; list and menu keys.

## 0.1.0

- The first release of Retro Desktop; the era's pictures; built by the look's laws; the desktop's own; input and
  accessibility.
