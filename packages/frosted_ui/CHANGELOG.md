## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `FrostedHue.ink` is `foreground`, `FrostedHue.inkDeep` is
  `foregroundDeep`, `FrostedHue.inkQuiet` is `foregroundQuiet`, `FrostedHue.inkNote` is `foregroundNote`,
  `FrostedGlassColors.wash` is `tint`, `FrostedSheens.frostWash` is `frostTint`, `FrostedFacedCard.face` is `variant`,
  `FrostedFace.wash` is `overlayColor`, `FrostedFieldWords.labelWords` is `labelPlainText`,
  `FrostedFieldWords.helperWords` is `helperPlainText`, `FrostedFieldWords.errorWords` is `errorPlainText`,
  `FrostedPartInk.words` is `textStyle`, `FrostedPageInkScope.ground` is `background`, `FrostedDaysAxis.words` is
  `labels`, `FrostedSegmentLabel.ink` is `color`, `FrostedDueLine.ink` is `color`, `FrostedMoney.ink` is `color`,
  `FrostedAmount.ink` is `color`, `FrostedPercent.ink` is `color`, `FrostedStyled.face` is `isSurface`,
  `FrostedThemeData.face` is `displayFontFamily`, `FrostedThemeData.textFace` is `textFontFamily`,
  `FrostedChromeMetrics.movePillRoom` is `movePillPadding`, `FrostedChromeMetrics.buttonSmallWord` is
  `buttonSmallFontSize`, `FrostedChromeMetrics.buttonWideWord` is `buttonWideFontSize`,
  `FrostedChromeMetrics.paneFloorGap` is `paneFooterGap`, `FrostedChromeMetrics.actionWordGap` is `actionLabelGap`,
  `FrostedChromeMetrics.emptyWordsWidth` is `emptyTextWidth`, `FrostedChromeMetrics.emptyWordsWidthWide` is
  `emptyTextWidthWide`, `FrostedChromeMetrics.emptyWordsGap` is `emptyTextGap`, `FrostedChromeMetrics.dialogWordsGap`
  is `dialogContentGap`, `FrostedChromeMetrics.heroHeaderRoom` is `heroHeaderClearance`,
  `FrostedMaterialRecipe.groundOver` is `backgroundOver`, `FrostedThemeData.flowInk` is `flowColor`,
  `FrostedThemeData.toneInk` is `toneTextColor`, `FrostedChosenPlate.inkOf` is `foregroundOf`, `FrostedEase.words` is
  `textStyle`, `FrostedEase.inkAndWords` is `colorAndTextStyle`, `FrostedStyleLayers.words` is `resolveTextStyle`,
  `FrostedStyleLayers.roomOr` is `constraintsOr`, `FrostedPartInk.wordsOf` is `textStyleOf`,
  `FrostedSheens.on(ground:)` is `background:`, `FrostedSheens.on(ink:)` is `text:`, `frostedPaintEndDot(ink:)` is
  `color:`, `frostedPaneQuiet(ink:)` is `color:`, `FrostedPageInk` is `FrostedPageForeground`, `FrostedPageInkScope`
  is `FrostedPageForegroundScope`, `FrostedLightWash` is `FrostedLightGlow`, `FrostedFacedCard` is
  `FrostedVariantCard`, `FrostedChartInks` is `FrostedChartColors`, `FrostedBleedRoom` is `FrostedBleedArea`,
  `FrostedAxisWord` is `FrostedAxisLabel`, `FrostedChartAxisRoom` is `FrostedChartAxisSpace`, `FrostedFace` is
  `FrostedGlass`, `FrostedFieldWords` is `FrostedFieldLabels`, `FrostedFieldRoom` is `FrostedFieldLineBox`,
  `FrostedPressedFace` is `FrostedPressedSurface`, `FrostedSharedWords` is `FrostedSharedLocalizations`,
  `FrostedPartInk` is `FrostedPartContentStyle`, `FrostedPartFace` is `FrostedPartSurface`, `FrostedErrorWords` is
  `FrostedErrorText`, `FrostedLabelInk` is `FrostedLabelText`, `FrostedMediaGround` is `FrostedMediaBackground`,
  `FrostedCardFace` is `FrostedCardVariant`, `frostedIconButtonFace` is `frostedIconButtonSurface`,
  `frostedPressableFace` is `frostedPressableSurface`, `frostedInkOn` is `frostedForegroundOn`, `frostedWords` is
  `frostedText`, `frostedPlainWords` is `frostedPlainText`, `FrostedPageInkScope.pageOf(ground:)` is `background:` and
  `FrostedPageInkScope.carries(wash:)` is `tint:`.
- `FrostedStyled.face` is `FrostedStyled.surface` (the old constructor is deprecated).
- **Deprecated, going in 5.0:** `frostedMaterialWords` and `frostedCupertinoWords`. `FrostedApp` and `FrostedTheme`
  install what Frosted's parts need; your own Material or Cupertino widgets take flutter_localizations' delegates.
- A full-screen `FrostedSheetPage` pushes a `FrostedPageRoute`, the route `FrostedApp` pushes for every page, in place
  of a `MaterialPageRoute`.
- The API docs use plain Flutter words: background, foreground, text colour, tint, overlay, padding. The glass keeps
  its own: a rim of light, lit, the ink act.

## 4.0.0

Frosted on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await frostedLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** frosted_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing frosted_ui draws or does changes. Take `frosted_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no frosted_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`frosted_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:frosted_ui/frosted_parts.dart`. `FrostedChromeMetrics`, `FrostedAccount`, `FrostedAccountScope`, `FrostedAccountMarks`, `FrostedBell` and `FrostedSheetPage` keep their names and come from `package:frosted_ui/frosted_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `frosted_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`frostedInventory`, `FrostedInventoryGallery`, `FrostedPresentation` and `FrostedPreview` are gone.** The preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `FrostedHost(platform:)` and `FrostedApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `FrostedPressable` in a group (`inMutuallyExclusiveGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.2

- A slider's cursor follows its state; reorderable rows grow with their content; drags hold their cursor (ui_core
  2.0.3).

## 2.0.1

- Corners in the README; a state keeps its colour on your side, under test.

## 2.0.0

- 2.0: make Frosted yours; the look's signature, as options on the theme; the theme's corner style reaches every
  pane; a theme slot and a style for every part; every part honours its style as Material does; nested corners run
  concentric with their frame; words and glyphs as widgets; fields take widgets beside their words.

## 1.0.0

- A palette swatch; the text input types come with the main library; a one-choice set reads as one; the parts' own
  words come from the app's language; a search field may leave its hint out; a shortcut's modifiers are read in the
  app's language; the app; one scroll bar; a long menu scrolls; a dialog's words scroll.

## 0.9.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a tag's words say which tone it is by their colour in
  every palette.

## 0.8.3

- Requires ui_core 0.8.7; `FrostedTextFormField`'s doc says how a form resets a field with a controller; the README
  gives one list of localization delegates.

## 0.8.2

- Requires ui_core 0.8.5; a part's own corners; a part of several pieces takes them on its outer corners and keeps
  its joins; new `FrostedThemeData.shapeScheme`; new `FrostedHost.density`; new glyphs.

## 0.8.1

- Requires ui_core 0.8.3; `FrostedChromeMetrics.footerFade` is deprecated.

## 0.8.0

- Requires ui_core 0.8.2; new `FrostedAppShell`, the app's frame in the main library, on ui_core's
  `RawAdaptiveShell.branches`; new `FrostedRadio.suffix`; a field turning wrong, or right again, eases where it
  changed in one frame; removed `FrostedThemeData.cobalt`, deprecated in 0.7.0.

## 0.7.0

- Requires ui_core 0.7.1; removed `FrostedBreakpoints.touchHitTarget` and `FrostedBreakpoints.minHitTarget`; new
  `FrostedThemeData.fontFamilyFallback` (constructor, `from`, `copyWith`); colours are walked with ui_core's
  `RawPalette`; six palettes; the time and date pickers show no English title in another language.

## 0.6.3

- Requires ui_core 0.6.1; a chosen day in a grid casts no drop shadow; by night `FrostedDialog` and the cards
  `showFrostedDatePicker` and `showFrostedTimePicker` raise wear their rim lit from above; `FrostedThemeData.from`
  changes colour only.

## 0.6.2

- Months side by side each title their month over its own grid; a range's band runs on at a row break.

## 0.6.1

- Today is one mark in every view; by day `FrostedDialog` and the card `showFrostedDatePicker` raises wear the
  glass's lit rim.

## 0.6.0

- Requires ui_core 0.6.0 and says its `Raw` names (`RawStyleOf`, `RawModalDialogRoute`); a calendar's year in the
  app's digits.

## 0.5.0

- Needs ui_core 0.5.1; parameters take the names Flutter gives the same thing; removes the members deprecated since
  0.2.0 and 0.3.4, which nothing in the package read or drew; a field's help and error are read on the field; a
  dialog's and a sheet's acts stand on ui_core's `RawActionBar` (the parts' `FrostedActBar`).

## 0.4.1

- Needs ui_core 0.4.1; `FrostedCombobox` opens its list where ui_core's combobox opens it; an app's leak-tracked
  test that opens a Frosted menu stays leak free; a combobox's open list is its own glass; `showFrostedDialog` dims
  and softens the page under its dialog, as `FrostedDialog.show` does; `FrostedMenuItem` takes `destructive`.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47; `FrostedRadioGroup` and a one-at-a-time `FrostedToggleGroup` are Flutter's
  `RadioGroup`, each option a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `FrostedTooltip` is Flutter's
  `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.3.4

- Chosen glass stays glass; rims are thin and neutral; glass has no dark edge; an invalid field keeps its neutral
  rim; by day, keyboard focus also lifts the part; a pointer over the credit card clears it a little; `frosted_parts`
  adds `frostedLift`, the day lift's shadows for a part built outside the package; deprecated, to be removed in 0.4.0.

## 0.3.3

- `FrostedFocusRing` takes `hovered`, the lighter clearing under a pointer; deprecated, drawn by nothing and to be
  removed in 0.4.0; stands on ui_core 0.3.3 and ui_core_test 0.1.3.

## 0.3.2

- `FrostedLocalizations.delegate` now serves every locale.

## 0.3.1

- Keyboard focus now lights the glass instead of ringing it; `FrostedFormField` keeps each control of a group in its
  own semantics node, under the field's label; `FrostedButton.destructive` is glass tinted with the theme's danger
  hue; harbor Activity now searches merchants, categories, accounts, transaction status and amounts.

## 0.3.0

- Frosted 0.3.0 stands on ui_core 0.3.0; `FrostedRating` can be cleared; `FrostedTooltip` is a `StatelessWidget` and
  `FrostedTabBar` a `StatefulWidget`; in `package:frosted_ui/frosted_parts.dart`; the checks Frosted's own tests ran
  from `ui_core` are in `ui_core_test` (a dev dependency).

## 0.2.1

- Frosted 0.2.1 stands on ui_core 0.2.1; iOS's Reduce Motion now calms Frosted; an insight's visit dots no longer
  say "1 visits"; from ui_core 0.2.1.

## 0.2.0

- Frosted 0.2.0 stands on ui_core 0.2.0; fields, sheets and menus no longer crash in apps set to a language other
  than English; the words every look shares (Cancel, Close, Today, ...) come from ui_core in 30 languages; every
  control is a finger's target; shadows are whole; large text; spacing on a 2-point grid.

## 0.1.1

- Filter chips (`FrostedFilterChipGroup`) no longer slide a chosen plate across the gaps between them;
  `FrostedSlider` shows the click cursor under a mouse, over its whole track and its thumb; more parts show their
  cursor under a mouse.

## 0.1.0

- First release of Frosted as a package; `FrostedThemeData` shaped like Material's; `FrostedDensity` (standard,
  comfortable, compact), following the platform until set (compact on macOS, Windows and Linux); tokens for your own
  parts.
