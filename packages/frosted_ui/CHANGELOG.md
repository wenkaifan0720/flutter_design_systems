## 2.1.0

- **Drive the carousel from your own pager.** `FrostedCarouselView.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.0.2

- **A slider's cursor follows its state.** `FrostedSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. Its thumb showed the click cursor. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Reorderable rows grow with their content.** A `FrostedReorderableListView` row is at least 52 high and grows with its words (a subtitle, large text) instead of running into the next row. Its grip shows ui_core's grab cursor, and grabbing for the whole drag.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.0.1

- **Corners in the README.** Its corners paragraph names continuous corners alone, the moulded corners of a pressed
  pane. Every `RawCornerStyle`, and any `OutlinedBorder` as a style's `shape`, still draws as given.
- **A state keeps its colour on your side, under test.** A wrong field or select keeps the danger's tint, a disabled
  field its fade and a disabled radio its opening on a plain `side` given through the theme, by day and by night; a
  style that names the error state gives it yours (`test/state_colour_test.dart`).

## 2.0.0

- **2.0: make Frosted yours.** Every value Frosted draws is open, and a widget goes wherever words and glyphs did. An
  app that sets nothing draws exactly as on 1.0. It needs ui_core 2.0.0 (and ui_core_test 2.0.0 in tests).
- **The look's signature, as options on the theme.** `FrostedThemeData`'s `copyWith`, `lerp` and equality cover every
  field: the glass (`thickness`, `FrostedGlassThickness.ultraThin` to `.ultraThick`; `grain`, `FrostedGrain`;
  `rim`, `FrostedRim` with its width, strength and the angle the light comes from; `materials` outright;
  `opaqueMaterials`); the `backdrop` (dawn, night, plain, an image, or any `Decoration` through
  `FrostedBackdrop.decoration`); `lights`; `shadows` and the glass tints, as given; `shapeScheme` with any corners in
  any `RawCornerStyle`; `typeface` and `displayTypeface` (`RawTypeface`); `density` at any step; `motion`
  (`FrostedMotion`, or `.still`); `tapTargets` (`RawTapTargets`, 40 unless given); `glyphs` (`RawGlyphs`: the
  glyphs the parts draw themselves, a close, a chevron, a check).
- **The theme's corner style reaches every pane.** `shapeScheme.corners.style` cuts every glass face (cards, fields,
  sheets, menus, lists, the tab bar's slab) in its form; a face round to half its height (a pill, a chip, a switch's
  track, a bead) keeps its round form. 1.x drew the steps' radii and dropped the style.
- **A theme slot and a style for every part.** `FrostedThemeData.components` (`FrostedComponentThemes`) holds a
  `FrostedStyle` for each part, 61 slots more than 1.x, and every public part takes `style:` (the fields, pickers,
  sheets and range slider too); a value resolves per state and falls through to the next layer when null. Each
  part's `style` doc ends with the slots it reads ("Reads only `fill`, `edge` ...").
- **Every part honours its style as Material does.** Each part reads every slot that applies to what it draws (its
  `style:`, then its theme slot, then the look): `fixedSize`, `minimumSize` and `maximumSize` size a checkbox's
  and a radio's bead, a switch's track, a slider's knob, a button's, a chip's, a segment's, a tab's and a field's
  height, an icon button's and an avatar's disc and a day of the date picker; `shape`, `borderRadius` and
  `corners` cut every outline, the pieces inside following it; `side`, `shadows` and `depth` (Frosted's relief: 1
  as designed, 0 flat, past 1 deeper) draw every edge and lift; `padding`, `textStyle` and `iconSize` reach every
  room, word and glyph a part draws. A part drawn on a container of its own (a tag, a banner, a ticket, a surface, a
  table, an action bar, a composer, a field group, an empty state, a list section's tile, a command palette, a file
  upload's well, a form section's tile, the strip of a menu bar or a toggle group) takes its style on that container,
  its items keeping theirs; a composition of beads, rows or marks (a calendar, a chart, a row group) takes it on a
  plate round them. A slot that can't apply is named in the part's docs. Every target keeps the
  floor of 40 however small the box, and a part given nothing draws as before.
- **Nested corners run concentric with their frame.** Under an app's outline (its `shape`, `borderRadius` or
  `corners`, through the theme or `style:`), a fill a part draws inside a frame takes the frame's radius less its
  inset, the frame's side included, never below square: a segmented button's chosen plate, a toggle group's and a
  button group's chosen items, a split button's halves, a menu bar's lit item, a menu's, a palette's and a list
  section's rows, a progress bar's fill, a track's end bands and a composer's buttons. A shape on the fill's own style
  wins. A segmented button's strip takes the style's outline, its segments inside it. Nothing given, nothing moves.
- **Words and glyphs as widgets.** Every title, caption, label, note and message takes a widget: a `Text` is set in
  the slot's type (its capitals centred, its overflow ellipsised) and names its part to a screen reader; any other
  widget is laid out as given in the part's text style and icon colour. A button's words are its `child`. Toasts and
  snack bars take widgets. Every glyph slot takes a widget.
- **Fields take widgets beside their words.** `label:`, `helper:`, `error:` and `hint:` on the text, text-form,
  number, amount, password, select, date, combobox, multi-select, radio-group, file-upload, input-group, one-time-code
  and form fields, beside `labelText:`, `helperText:`, `errorText:` and `hintText:`: the widget is drawn, and the
  words (or a `Text`'s) are what a screen reader hears. `labelText` is optional where a `label` widget names the
  field.
- **Nothing is held to a band.** A corner, a density step and a typeface are drawn as given: 1.x held corners to
  `shapeLimits`' bands, asserted density steps past -4..4, and walked the inks to a contrast floor. The look's laws
  live in its defaults and in the presets. The ink act takes any shape a style gives it.
- **Labels centre their capitals by the faces in scope** (`RawTypefaceScope`, the theme's `typeface` and
  `displayTypeface`), so an app's own face centres by its own cap height.
- **Frost's grain is sized in device pixels.** A speck is `FrostedGrain.scale` device pixels across, a coarse grain
  smoothed into a soft speckle: on a 2x screen 1.x drew it in logical pixels, as blocks.
- **Five presets as code**, each a style over any palette and a palette of its own: Studio, Wallpaper, Porcelain,
  Thick glass and Clear, in the README's Make it yours and in the example's `lib/presets/frosted_presets.dart`.
- A date picker opens on the month of its value, held between its first and last months: a range that ended before
  today opened on a month with no day to pick.
- A chosen chip stands on Frosted's chosen plate, as the chosen tab and segment do: brighter glass raised off its
  neighbours, its light along the top. In 1.x only its check and a faint wash marked it, and by day it read greyer than
  the chips beside it.
- Over the night sky (`FrostedBackdrop.night()`), a chosen plate on the page (a tab bar's) blurs the stars behind it
  as sheer glass does, so none shows through it as a mark beside its words; glass already blurs them.
- Words that stand straight on the page take the ink of the backdrop behind them: over the night sky, a dark picture
  or a dark decoration by day, the night's light ink; over a light one by night, the day's dark ink. A tab bar's other
  tabs, a field's label, helper and error, a heading, a calendar's days, a chart's axes: 1.x drew the day's dark ink on
  the night sky by day. Words on glass and on a chosen plate keep the glass's ink. `FrostedBackdrop.image` and
  `.decoration` take `brightness:` to say how light the picture is; left null it is measured.
  `FrostedTheme.pageOf(context)` is the theme an app's own words on the page read; `FrostedTheme.of` is the theme as
  given. `FrostedScaffold` inks its page so; an app that paints a `FrostedBackdropView` of its own puts
  `FrostedPageInk` round what stands on it.

### Moving from 1.x

Most of these change a type, so the analyzer names every line to change. `dart fix --apply` moves a button's label
to its child (`FrostedButton('Save', onPressed: ...)` becomes `FrostedButton(onPressed: ..., child: Text('Save'))`);
the analyzer names `FrostedButton.glass` and `.destructive` calls. As ui_core 2.0's, Frosted's `dart fix` carries
2.0's changes only: the renames of 0.5.0, 0.8.0 and 1.0.0 are gone, so an app on an older release moves to 1.0 first.

- **Strings to widgets.** Wrap the words in `Text` (a nullable string `s == null ? null : Text(s)`):
  - `FrostedListTile` (`title`, `meta`); `FrostedAppBar` (`title`, `caption`, `subtitle`);
    `FrostedSectionHeader` (`title`, `aside`); `FrostedListSection` (`title`, `aside`);
    `FrostedDisclosure` (`title`, `meta`); `FrostedBanner` (`title`, `body`);
    `FrostedNote` (`title`, `body`, `when`); `FrostedNudge` (`text`);
    `FrostedEmptyState` (`title`, `body`, `actionLabel`); `FrostedStatusView` (`title`, `message`);
    `FrostedErrorState` (`title`, `message`); `FrostedLoadingState` (`message`);
    `FrostedKeyValue` (`label`, `value`, `subtitle`); `FrostedFormRow` (`label`, `detail`, `value`);
    `FrostedSwitchRow` (`label`, `note`); `FrostedValueRow` (`title`, `subtitle`, `value`);
    `FrostedSettingsGroup` (`title`); `FrostedFormSection` (`title`); `FrostedCardHeader` (`title`);
    `FrostedSnackBar` (`message`, `title`, `actionLabel`);
    `FrostedDialog` (`title`, `message`, `confirmLabel`, `cancelLabel`); `FrostedSwipeAction` (`label`);
    `FrostedActionBar` (`label`, `summary`, `detail`); `FrostedSelectOption` (`label`, `note`);
    `FrostedRadio` (`label`, `note`); `FrostedChip` (`label`); `FrostedCheckRow` (`label`, `note`);
    `FrostedNavItem` (`label`, `actionLabel`); `FrostedNavAction` (`label`); `FrostedBreadcrumbItem` (`label`);
    `FrostedStepProgress` (`name`, `phase`); `FrostedSplitButton` (`label`); `FrostedSplitAction` (`label`);
    `FrostedButtonGroupItem` (`label`); `FrostedFieldLabel` (`text`); `FrostedFieldHint` (`text`);
    `FrostedFilterOption` (`label`); `FrostedButtonSegment` (`label`); `FrostedQuickAction` (`label`);
    `FrostedIconChoice` (`icon`); `FrostedSidebarAction` (`label`); `FrostedOption` (`label`);
    `FrostedMenuItem` (`label`); `FrostedMenu` (`title`); `FrostedActionSheetAction` (`label`);
    `FrostedActionSheet` (`title`, `message`, `cancelLabel`); `FrostedTimelineEntry` (`title`, `meta`, `time`);
    `FrostedTableColumn` (`label`); `FrostedPickerRow` (`label`, `title`, `subtitle`); `FrostedNumberField` (`note`);
    `FrostedUploadFile` (`name`, `error`); `FrostedPanelRow` (`label`); `FrostedAccount` (`name`, `meta`);
    `FrostedMonthDivider` (`label`); `FrostedTag` (`label`); `FrostedSheetHead` (`title`);
    `FrostedSheetShell` (`title`); `FrostedBottomSheet` (`title`); `FrostedSheet` (`title`);
    `FrostedPane` (`name`, `meta`, `alert`, `paid`, `nextDue`); `FrostedProfileHero` (`name`, `meta`);
    `FrostedFigure` (`caption`, `note`); `FrostedSuggestion` (`title`, `subtitle`);
    `FrostedNoteHero` (`when`, `title`, `body`, `action`); `FrostedRowEnd` (`note`); `FrostedDueLine` (`start`,
    `end`); `FrostedTabBar` (`tabs`, a `List<Widget>`); `FrostedToast.show` (`message`, `title`, `actionLabel`);
    `showFrostedSnackBar` (`message`, `title`, `actionLabel`).
- **Typeface.** `FrostedTypeface` is gone: `typeface:` and `displayTypeface:` take a `RawTypeface` each
  (`FrostedTypeface(display: 'X', text: 'Y')` is `displayTypeface: RawTypeface(family: 'X')`, `typeface:
  RawTypeface(family: 'Y')`, with each face's cap height where it differs from DM Sans').
- **Tap targets.** `FrostedBreakpoints.targets` is `FrostedThemeData.defaultTapTargets`; the theme's `tapTargets`
  sets them for the app.
- **Shape laws.** `FrostedThemeData.shapeLimits` is gone, and `copyWith(shapeScheme:)` draws the corners as given.
  `FrostedMaterials.bodyContrast` and `quietContrast` are gone with the walks they held.
- **Field slots.** On the fields named above, `label:`, `helper:`, `error:` and `hint:` take widgets: an app
  still on 0.5.0's string names moves them to `labelText:`, `helperText:`, `errorText:` and `hintText:` (or wraps
  them in `Text`).
- **Optional field labels.** `labelText` is a `String?` on `FrostedTextField`, `FrostedPasswordField`,
  `FrostedTextArea`, `FrostedAmountField`, `FrostedDateField`, `FrostedCombobox`, `FrostedMultiSelect`,
  `FrostedRadioGroup`, `FrostedFileUpload`, `FrostedInputGroup` and `FrostedNumberField`: a field given a `label:` widget needs none. Code
  that reads a field's `labelText` handles null.
- **Contrast walks.** 1.x walked inks and rings to a contrast ratio; 2.0 draws the theme's inks as given, so the
  walk's plumbing in `frosted_parts` is gone: `frostedRestRing(t)` is `t.controlEdge`; `frostedEasedInk`,
  `frostedDangerInk`, `frostedPaneGrounds` and `frostedRestRingOn` have no replacement (use the colour scheme's
  inks); `frostedPaneQuiet(t, hue, ink, opacity)` is `frostedPaneQuiet(hue, ink: ink)`, the share the hue's own. `FrostedHue.turned` takes no `ground`, `toward` or `also`, and `FrostedHue.lit` and `onDark` and
  `FrostedHues.lit` and `onDark` take no `ground` (nor `also`): delete those arguments.

## 1.0.0

- **1.0.** Frosted's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. It needs
  ui_core 1.0.0 (and ui_core_test 1.0.0 in tests), the first stable ui_core, whose API is 0.9.0's. With it a
  field's label shows its control's cursor: the text cursor over a text field's label, the click cursor over a select's
  or a date's.
- **A palette swatch.** `FrostedPaletteSwatch(palette)` draws an app's `RawNamedPalette` beside its name in a settings choice: one disc split between the palette's act and its canvas,
  the act on top, as they show by day or by night, ringed in the quieter ink (`textSecondary`, the ink of the words
  beside it) so it keeps its edge on every ground (3:1 or more on the canvas, a glass tile's face and the wash inside
  it, in each palette by day and by night). It takes an icon's size where it stands (24 by default), goes in a
  `FrostedRadio`'s `suffix`, and a screen reader hears the name beside it. The example's settings, which drew a
  disc of their own, and the gallery's Foundations page use it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do: a field's `textInputAction` no longer needs a services import. A file that
  imported services for these alone may drop that import (`dart fix --apply` does: `unnecessary_import`).
- **A one-choice set reads as one.** The segments of a `FrostedSegmentedButton`, the chips of a
  `FrostedFilterChipGroup` and of `FrostedChoices`, the wells of a `FrostedIconPicker`
  are read as radios, the chosen one checked, in a mutually exclusive group, as ui_core's `RawSegmentedButton` and a
  one-at-a-time `FrostedToggleGroup` read a one-choice set. They were buttons, selected or not, which a browser reads
  as the current item. A lone `FrostedChip`, a `FrostedPerson` and a toggle group of any number read as before.
- **The parts' own words come from the app's language.** Words Frosted's parts set round their figures and states,
  which were English in the parts, are `FrostedLocalizations`' now, so an app that installs its words hears them: a
  meter's "Over budget", a part of a whole read aloud, a week day's state and a back button's "Back to Home". New
  members: `backTo`, `overBudget`, `partOf`, and a week day's `dayComplete`, `dayMissed`, `dayCurrent` and
  `dayUpcoming`. Their dates and shares come from ui_core (`formatShortMonthDay`, `formatMonth`, `formatPercent`):
  English reads as before, save a week day, which now says its whole date ("Monday, October 26, 2026, kept").
- **A search field may leave its hint out.** `FrostedSearchField.hintText` and `FrostedSearchLink.hintText` are
  optional: null says the platform's word, ui_core's `searchFieldLabel` (Search).
- **A shortcut's modifiers are read in the app's language,** through ui_core's key words (`keyboardKeyMetaMacOs`,
  `keyboardKeyShift`, `keyboardKeyOption`, `keyboardKeyControl`): English hears "Ctrl" for ⌃ where it heard
  "Control".
- **Breaking:** `FrostedLocalizations` gains the members above. A subclass of `FrostedLocalizationsEn` inherits the
  English; a class that implements `FrostedLocalizations` adds them. In the parts library `frostedKeysSpoken(keys)`
  takes the words it names the modifiers in: `frostedKeysSpoken(keys, RawWidgetsLocalizations.of(context))`.
- **Breaking:** `FrostedFormat` leaves the main library: its formats (`money`, `date`, `day`, `month`, `weekday`,
  `time`, `inDays`, `greeting`, `count`, `plural` and the rest) write English words and Western digits only, which a
  1.0 that reads in 30 languages cannot offer an app. The parts library carries it for a copied part that prints
  through it, as Frosted's own parts do. The
  example writes its dates through `formatMediumDate`, and the gallery's Foundations page no longer lists the formats.
- **Breaking:** `frostedTouchEditing`, which tells whether a platform edits by touch (handles and a menu over the
  selection), moves to the parts library with the rest of the editing plumbing. Frosted's fields choose for themselves.

- **The app.** `FrostedApp` (and `FrostedApp.router`) is a Frosted app, as `CupertinoApp` is Cupertino's: a
  `WidgetsApp` with `FrostedHost` over its navigator, its routes pushed on the new public `FrostedPageRoute`
  (Frosted's pane laid over the page, iOS's swipe back), a hero controller, ui_core's words and Frosted's after the
  app's, and the words a text field's copy and paste menu reads in any language. It takes `CupertinoApp`'s parameters
  and the host's: `theme`, `darkTheme`, `brightness` and `density`. The README, the example, the vendored template
  and the gallery run on it and import no Material; an app on `MaterialApp` keeps working with `FrostedHost` in its
  `builder:`.
- **One scroll bar.** A `FrostedScrollArea` shows its own bar alone: the app's scroll behaviour, Frosted's or
  Material's, draws none over it. A scroll view the app builds itself shows Frosted's thin bar on a desktop, under
  `FrostedApp` or a `MaterialApp`.
- **A long menu scrolls.** A `FrostedMenu` (and a `FrostedSelect`'s list) taller than the screen scrolls within it
  under one bar, and the row the keys reach comes into view; it ran off the screen.
- **A dialog's words scroll.** A `FrostedDialog` whose message and content outgrow the screen (long words, large text)
  scrolls them under one bar while its title and acts stay; they ran off the screen, and an app's own scroll view in
  `content:` had no height to scroll in.
- **A toast stays long enough to read:** 4 seconds (Material's snack bar's), 10 with an action. They stayed 3.2 and
  5.6 seconds. Its time still stops while a pointer rests on it or focus is in it.
- **Navigation from the main library.** `FrostedNavigationBar`, `FrostedNavigationRail`, `FrostedNavigationDrawer`,
  `FrostedNavItem`, `FrostedNavAction` and `FrostedSidebarAction` come with `frosted_ui.dart`; only
  `frosted_host.dart` carried them.
- **Breaking: glyphs are widgets.** Every part that shows an app's glyph takes a `Widget` (an `Icon`, an SVG, a
  painted mark), sized and inked through `IconTheme`, where it took `IconData`: `FrostedButton.icon`,
  `FrostedIconButton`'s glyph, `FrostedChip.icon`, `FrostedTag.icon`, `FrostedIconMark`'s glyph,
  `FrostedFormRow.leading`, `FrostedSwipeAction.icon`, `FrostedButtonGroupItem.icon`, `FrostedEmptyState.actionIcon`,
  the `icon` of `FrostedToast.show`, `showFrostedSnackBar` and `FrostedSnackBar`, `FrostedWordmark.glyph`,
  `FrostedMark.glyph`, `FrostedQuickAction.icon`, `FrostedDoneMark.glyph`, `FrostedRowEnd.noteIcon`,
  `FrostedSuggestion.icon`, `FrostedNudge.icon`, `FrostedBanner.icon`, `FrostedNavItem.icon` and `selectedIcon`,
  `FrostedNavAction.icon`, `FrostedSidebarAction.icon`, and in the parts library `frostedIconButtonFace`. An icon
  picker's choices (`FrostedIconChoice`) stay `IconData`: the glyph is the value chosen.
- **Breaking:** `FrostedAppShell.destinations` is a list of `FrostedNavItem`, Frosted's one destination type, where it
  took ui_core's `RawNavigationDestination`: `FrostedNavItem(Icon(FrostedGlyphs.house), 'Home', selectedIcon: ...)`.
  `FrostedNavItem`'s key is named (`key:`) and it takes a `selectedIcon`.
- **Breaking: one palette.** The package carries Opal and the builder: `FrostedThemeData.palettes`,
  `FrostedThemeData.preset` and `.quartz()` to `.copper()` leave, and so does `FrostedHost(palette:)`.
  `FrostedThemeData.from(accent:)` builds any of them again (the docs site lists the five as code to copy), and
  `FrostedApp(theme:, darkTheme:)` takes them.
- **Breaking: the finance parts leave the package.** Frosted's parts for a banking app (`FrostedTransactionRow`,
  `FrostedAccountCard`, `FrostedCreditCard`, `FrostedDebitCard`, `FrostedBudgetBar`, `FrostedGoalCard`,
  `FrostedStatementTimeline`, `FrostedMonthSwitch`, `FrostedQuickAmounts`, `FrostedActionTiles`, the cash flow,
  spending, trail and step charts with their `FrostedChartKey` and `FrostedAxisMark`, the sign-in panel, and the
  rest of that family) were one kind of app's, not a design system's; an app of that kind builds them on the parts
  library. Their words leave `FrostedLocalizations` with them (`budgetOf`, `amountOver`, `overBy`, `shareOfBudget`,
  `spendingShare`, `targetOf`, `ofTotal`, `ofLimit`, `byWhen`, `paidOn`, `closedOn`, `dueOn`, `statementSummary`,
  `cardSummary`, `visitsIn`, `balanceChange`, `trailRun`, `goalOnTrack`, `goalBehind` and the card and transfer
  words), and the gallery's banking app leaves the example. The generic charts (`FrostedLineChart`,
  `FrostedAreaChart`, `FrostedBarChart`, `FrostedPieChart`, `FrostedSparkline`), `FrostedAmount`, `FrostedMoney`
  and `FrostedAmountField` stay.
- **Breaking:** `FrostedGap` leaves: a spacer is Flutter's `SizedBox.square(dimension:)`, or a `Column`'s or `Row`'s
  `spacing:`.
- **Breaking:** `FrostedChromeMetrics.footerFade`, deprecated since 0.8.1 and drawn by nothing, leaves the host library;
  `FrostedLightPainter`, the canvas's painter, leaves the main library for the parts library, beside the other faces.
- **Breaking:** the generator's plumbing leaves: `FrostedNavItem.fromTab` and `ground`, the `action` (a
  `ShellAction`) of `FrostedNavigationBar` and `FrostedNavigationDrawer`, and `FrostedPreview.action` in the host
  library. A main act is a `FrostedNavItem.action` among the items.

### Moving from 0.9

1. Raise the constraint to `frosted_ui: ^1.0.0` (and `ui_core: ^1.0.0` where the app names ui_core itself) and run
   `dart fix --apply`, which drops imports the main library already covers (`unnecessary_import`). 1.0 renames
   nothing, so the moves below are type changes and removals that `dart analyze` names one by one.
2. Wrap each glyph handed to a part in an `Icon`: `FrostedButton('Save', icon: const Icon(FrostedGlyphs.check))`,
   `FrostedIconButton(const Icon(FrostedGlyphs.bell), semanticLabel: 'Notifications', onPressed: open)`. `dart analyze`
   names each place ("The argument type 'IconData' can't be assigned to the parameter type 'Widget'").
3. A `FrostedAppShell`'s `RawNavigationDestination(label: 'Home', icon: FrostedGlyphs.house)` is
   `FrostedNavItem(Icon(FrostedGlyphs.house), 'Home')` (`selectedIcon:` takes the chosen glyph). A `FrostedNavItem`
   given a key names it: `FrostedNavItem(Icon(FrostedGlyphs.house), 'Home', key: ValueKey('home'))`.
4. An app on one of the five palettes copies its `FrostedThemeData.from` call from the docs site
   (wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/) and gives the two themes to
   `FrostedApp(theme:, darkTheme:)` or `FrostedHost(theme:, darkTheme:)` where it gave `palette:`.
   `FrostedThemeData.preset('opal', brightness)` is `FrostedThemeData.opal(brightness)`, and a palette picker keeps its
   own list of `RawNamedPalette`s, as the example's settings do.
5. An app that used the finance parts keeps 0.9's in its own code, built on `package:frosted_ui/frosted_parts.dart`
   (Frosted's faces, glass, figures and focus), with words of its own in place of the members that left
   `FrostedLocalizations`.
6. `FrostedGap(size)` is `SizedBox.square(dimension: size)`; code that paints with `FrostedLightPainter` imports
   `frosted_parts.dart`; code that read `FrostedChromeMetrics.footerFade` drops it (nothing drew it).
7. Code that called `frostedTouchEditing(platform)` imports the parts library. Code that called `FrostedFormat` formats
   through `RawWidgetsLocalizations.of(context)`: `formatMediumDate(day)` for "Nov 9, 2026", `formatShortMonthDay`,
   `formatMonthYear`, `formatShortWeekday`, `formatTimeOfDay`, `formatDecimal(amount, fractionDigits: 2)` for an
   amount's figure and `formatPercent`; a copied part that printed through it imports `frosted_parts.dart`.
8. A class that implements `FrostedLocalizations` (rather than extending `FrostedLocalizationsEn`) adds the new
   members and drops the finance ones.
9. To drop Material, replace `MaterialApp(builder: (context, child) => FrostedHost(child: child!), ...)` with
   `FrostedApp(...)` and `MaterialPageRoute` with `FrostedPageRoute`. Nothing forces the move: `FrostedHost` under a
   `MaterialApp` keeps working.

## 0.9.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0.
- **One import draws an app.** The main library re-exports `package:flutter/widgets.dart`, as material_ui and
  cupertino_ui do: `Widget`, `StatelessWidget`, `SizedBox` and the rest of Flutter's widgets layer come with
  `package:frosted_ui/frosted_ui.dart`. A file that imports both may drop its widgets import (`dart fix --apply`
  does: `unnecessary_import`).
- **The host and parts libraries follow semver** with the main library, as ui_core's `host.dart` and
  `inventory.dart` do from 0.9.0: `frosted_host.dart` and `frosted_parts.dart` no longer say they may change in any
  version. Until 1.0.0 a minor release may break any of the three, and says how to move.
- **Breaking:** the parts library no longer exports `FrostedPixelSnap`, the render plumbing that lays a filter chip's
  and a segment's words on the device-pixel grid: `frostedCapCentredSnapped` still applies it.
- **Breaking:** the behaviours Frosted passes on from ui_core take their 0.9.0 names: `RawRadioGroupTraversal` (was
  `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (`RawTooltipFocusFix`), `RawTapTargetPadding`
  (`TapTargetPadding`), and in the host library `RawRoutePresentation` and `RawRoutePresentationScope`
  (`RoutePresentation`, `RoutePresentationScope`), which the main library now carries too. `RawForm.onSubmit` is
  `onSubmitted` and `RawFocusShown.focused` is `onFocusChange`. ui_core 0.9.0's CHANGELOG lists its other changes.
- A tag's words say which tone it is by their colour in every palette: the info ink stands apart from the quiet one as a
  reader sees them, where by day in Jade (ΔE 10.3) and Opal (13.9), and by night in Jade (14.3), the two blues stood a
  step apart. Jade's info by day is a deeper violet-blue, Opal's and Jade's by night a little more blue. The status inks
  of every other palette are unchanged.

### Moving from 0.8

1. Raise the constraint to `frosted_ui: ^0.9.0` and run `dart fix --apply`. It renames the five classes,
   `onSubmit` and `focused` above in every file that imports Frosted's main, parts or host library, and drops an
   import the main library now covers. It leaves a name in a `show` or `hide` list, in a `const` creation or an
   `is` test, in Markdown and in comments: rename those by hand, where `dart analyze` names each.
2. A copied component that wrapped its words in `FrostedPixelSnap` calls `frostedCapCentredSnapped(label)` instead.
3. Code that builds on ui_core's own parts takes ui_core 0.9.0's hand edits (its CHANGELOG, "Moving from 0.8"): a
   split button's `buttonBuilder` and a scroll area's `frameBuilder` read their details and states, a tree
   controller's `setExpanded` is `expand` and `collapse`, a chart table names its `xHeader`.

## 0.8.3

- Requires ui_core 0.8.7.
- `frostedLoadFonts` loads the Lucide icon font Frosted's parts draw their glyphs from (`FrostedGlyphs`), as well as
  the faces. On the web a glyph had come up as an empty box until the font arrived.
- A `FrostedTooltip` whose words say its control's label again leaves the semantics, so the label is heard once, as
  Material's `IconButton` says its tooltip once: a back key named "Back" under the tooltip "Back" is "Back", where it
  was "Back, Back". A tooltip with words of its own stays the control's tooltip.
- `FrostedTextFormField`'s doc says how a form resets a field with a controller: the field's initial value is the
  controller's text when it was last built, and `reset()` restores it. To empty a form, call `reset()` and then clear
  the controllers. The behaviour is Material's and is unchanged.
- The README gives one list of localization delegates: `RawWidgetsLocalizations.delegate`,
  `FrostedLocalizations.delegate` and `GlobalMaterialLocalizations.delegates` from material_ui, with
  `RawWidgetsLocalizations.supportedLocales`, and says an app on material_ui needs no `flutter_localizations`. The
  example lists the same delegates. Under Mount the host it says how `theme`, `darkTheme`, `palette` and
  `density` combine, and that the window's width changes none of them.
- The README's Forms section shows how to clear a form after a save and how a form checks fields as they are put right
  (`autovalidateMode`). The requirements name ui_core ^0.8.7.
- A style's `corners` example (the gallery's own-corners tile, the README and `FrostedThemeData.shapeLimits`' doc)
  rounds a part's top corners one step and its bottom corners another, where it squared two diagonal corners.
- Every property of `FrostedChromeMetrics`, `FrostedSheens`, `FrostedPearlColors`, `FrostedToastColors`,
  `FrostedColorScheme`, `FrostedGlassColors`, `FrostedChartInks` and `FrostedLocalizations` has a sentence of
  its own in its doc, where 584 of them said only "See [another]".

## 0.8.2

- Requires ui_core 0.8.5.
- A part's own corners: every Frosted part with a shape takes its style's `corners` (ui_core 0.8.5's
  `RawStyle.corners`), each corner on a step of its own (`FrostedThemeData.shapeLimits.cornerFreedom` is
  `perCorner`). `FrostedCard(style: FrostedStyle(corners: WidgetStatePropertyAll(RawCorners(topStart:
  RawCorner.none, bottomEnd: RawCorner.none))))` squares a card's top start and bottom end corners;
  `RawCorners.only(topStart: RawCorner.large)` rounds only the top start one. A corner left out keeps the part's own;
  each step is drawn in the theme's scale, and start and end mirror right to left. A style's `shape` wins as given,
  as Material's does. The ink act (`FrostedButton`, and its destructive form) keeps its pill: own corners or a shape
  on it fail an assert. A bead stays round: a switch's, a slider's thumb, a radio's, a calendar's day. A checkbox
  takes them, as Material's does.
- A part of several pieces takes them on its outer corners and keeps its joins: a segmented control's ends (its chosen
  plate eases into them as it slides) and a menu's first and last rows, concentric inside the menu. The frost, the
  rim, the press's light and the hit follow the outline, and a change of corners from one state to another eases,
  with no snap.
- New `FrostedThemeData.shapeScheme`: the theme's corner scale (6, 10, 12, 18 and 22 from small to extra large), held
  to Frosted's bands at both ends (4 to 8, 6 to 14, 8 to 16, 12 to 24, 16 to 28). `FrostedThemeData.corner` reads a
  step for a part of an app's own. A theme switched from one scale to another eases.
- New `FrostedHost.density`: one density for both appearances. A list's rows, a setting's and a form's rows and a
  menu's options move 4 a step with it, as Material's do, where they stood still; the touch floor (40) holds. A theme
  that sets no density follows the platform (`FrostedDensity.adaptivePlatformDensity`), so a desktop app that sets
  none now gets compact rows (a one-line row 44 where it stood 52), as Material's list tile does on a desktop.
- A footer where its page doesn't own the window's foot floats on a slab of the tab bar's glass: 8 over
  `FrostedAppShell`'s tab bar on a root page, where it stood as a second bar on it, and at desktop width the column's
  width, 12 over the window's foot, where it spanned the window. A phone's pushed page keeps its band along the foot.
- By day an empty opening (an unchosen radio, an unchecked box, a switch turned off) stands a grey step of glass
  deeper, the ink at 16% over its well (`FrostedChromeMetrics.openingStepDay`): 1.25:1 to 1.37:1 against the canvas,
  where it stood at 1.00:1 to 1.09:1. No ring is added; the chosen stays the brighter glass. One that takes no input
  stands on paint by day, the ink at 8% (`FrostedChromeMetrics.openingStepOffDay`), then at the disabled share, so it
  stands back toward the canvas, fainter than a live one (1.07:1), where the dimmed well stood darker than the live
  opening; chosen, its mark shows on the same faint paint. By night the dimmed well already stood back.
- New glyphs: `FrostedGlyphs.book`, `settings`, `heart`, `star` and `edit`.

## 0.8.1

- Requires ui_core 0.8.3.
- A screen's footer stands on the bar's glass, edged on top by the lit hairline, as a phone's bar is at its foot: the
  page passes under it, blurred, and rests a margin over it, where an opaque band of the canvas cut it off under a
  fade. A docked `FrostedActionBar` stands on the same glass.
- From 600 wide a footer's acts stand at the column's end, as the action bar's one act does, where a `FrostedButtonRow`
  in a footer stood at the line's start. A row in a page's body keeps the line's start; on a phone the acts span it.
- `FrostedChromeMetrics.footerFade` is deprecated: nothing draws a fade over the page any more.

## 0.8.0

- Requires ui_core 0.8.2.
- New `FrostedAppShell`, the app's frame in the main library, on ui_core's `RawAdaptiveShell.branches`: its places in
  the glass tab bar on a phone and a tablet and in the sidebar from 1024 wide, each place keeping its own stack of pages.
  A page pushed in a place keeps the sidebar beside it while the tab bar steps away (`hideBarOnPush`); back pops it.
  Toasts keep clear of the tab bar. The sidebar has a width of its own (`sidebarWidth`).
- `FrostedNavigationBar`, `FrostedNavItem`, `FrostedNavAction`, `FrostedNavigationRail`, `FrostedNavigationDrawer`
  and `FrostedSidebarAction` move to `package:frosted_ui/frosted_host.dart`, for an app that builds a frame of its
  own: import it beside `frosted_ui.dart` (`dart fix --apply` adds the import). `FrostedHost` and `FrostedPage` are in the main library.
- Palettes: `FrostedThemeData.palettes` is the six as ui_core's `RawNamedPalette` (an `id` to store, a `label` to
  show, swatches by day and by night), for an app's palette picker. `FrostedHost(palette:)` and
  `FrostedThemeData(palette:)` take one; the host eases a change of palette. `FrostedThemeData.presets` is removed:
  read `FrostedThemeData.palettes.map((p) => p.id)`. `FrostedThemeData.preset` takes an id it doesn't know (a stored
  `'cobalt'`) as the first palette, opal, where it threw.
- New `FrostedRadio.suffix`: a part that follows the words, right beside them at any width (a palette's swatches in a
  palette picker). It is drawn, not read; the label names the choice.
- A wrong `FrostedTextField` (and the fields on it) and a wrong `FrostedDateField` show the danger's mark at the
  field's end, in the danger's ink, beside the glass's tint: the field itself reads as wrong, not only its label and
  message.
- A field turning wrong, or right again, eases where it changed in one frame: its message fades in as the room under
  the field opens, so what stands below slides rather than jumps, and the label's ink and the mark at the field's end
  ease to the danger's; a date field's calendar crosses to the mark. A radio group's and a code entry's message ease
  the same way. Under Reduce Motion each cuts. `FrostedHintSlot` and `FrostedLabelInk` (in `frosted_parts.dart`)
  draw it for a field of an app's own.
- By day a part the keyboard focuses rises a little, on a close, faint shadow (the raised shade at its own strength,
  3 px below), where it cast a broad, dark one. The frost clearing and the rim's light are unchanged.
- Removed `FrostedThemeData.cobalt`, deprecated in 0.7.0: use `FrostedThemeData.from(accent: Color(0xFF0668DE))`.
- A name only a screen reader hears is `semanticLabel`; `label` is kept for words a part draws. Renamed on
  `FrostedIconButton`, `FrostedSwitch`, `FrostedCheckbox`, `FrostedSlider`, `FrostedRating`, `FrostedChoices`,
  `FrostedToggleGroup`, `FrostedButtonGroup`, `FrostedPressable`, `FrostedTabBar`, `FrostedBreadcrumb`,
  `FrostedPagination`, `FrostedPageDots`, `FrostedScrollArea`, `FrostedCarouselView`, `FrostedFilterChipGroup`,
  `FrostedMonthSwitch`, `FrostedQuickActions`, `FrostedActionTiles`, `FrostedQuickAmounts`, `FrostedSwapButton`,
  `FrostedPopover`, `FrostedHoverCard`, `FrostedMenuBar`, `FrostedContextMenu`, `FrostedMenu` (and
  `FrostedMenu.show`), `FrostedWheelPicker`, `FrostedDataTable`, `FrostedTreeView`, `FrostedCard` (each
  constructor), `FrostedFacedCard`, `FrostedInsight` and `FrostedNavigationRail`. `dart fix --apply` makes the
  renames.
- A control inside `FrostedFormField` (a slider, a switch, a rating) is heard once, by the field's label. A row's name
  leaves out a monogram that repeats its title and keeps its status tag; a control at the row's end (its `action`)
  stays a stop of its own.
- `FrostedListTile`'s trailing part keeps to two thirds of the line, at the row's end in either direction; a long tag
  gives way with an ellipsis where it overflowed the row.
- New `FrostedScaffold.maxWidth`: the bar's title and actions, the body and the footer's acts hold to one column on
  the start edge of a wide window.
- `FrostedWordmark` sets the app's name as written (it lower-cased it), and takes the app's own `logo` in place of
  the ink mark.
- An on `FrostedSwitch` tints its glass with the palette's act inside the track's lit rim, so on and off read apart
  at a glance and the rim is the same; the knob's side still says which.
- An on toggle of `FrostedToggleGroup` stands on the chosen plate, the brightest glass on the strip, as a
  `FrostedSegmentedButton`'s choice does (it stood on a solid plate, by night as dark as the strip).
- Form fields take their column's width at every size, as a text field does; one alone in a row keeps to its content.
  New `FrostedDateField` (a nullable day, shown with its year: "Nov 9, 2026") and `FrostedTextFormField` (a
  `FormField` with `validator`, `onSaved` and reset). A wrong field's glass takes the danger's tint, its rim the
  glass's; its label takes the danger's ink and its message leads with the danger mark.
- A filled `FrostedSegmentedButton` shares its field's width equally among its segments while each label fits its
  share, as Material's segmented button does (each took its label's width and an equal share of the rest).
- The status inks (information, success, warning, danger) stand apart from each other and from the quiet ink in every
  palette, by day and by night, each with as much colour as its tone holds (ui_core_test's `DesignToneCheck`): a tag,
  a banner or an amount says which it is by its colour. By night the washes dim until the page's words read 9:1 on
  every peak, so the inks keep their colour there; a warning stands 40 degrees of hue from the danger.
- By night the quiet inks (a note, a figure's cents, a caption) read 4.5:1 on a pane tinted by any hue of the spectrum.
  By day and by night a hue's ink reads 4.5:1 on its small solid (a monogram's letters, a glyph token) as well as on
  its tint, so by day most hue inks are a step deeper.
- A switch, a slider, a rating and a navigation tab show their focus after a key and not after a press of a pointer,
  as ui_core's parts do (`RawFocusShown`).
- `FrostedWordmark` stands at the start of a slot wider than it, in either direction (a right-to-left sidebar's).
- `FrostedRowEnd`'s note gives way with an ellipsis in a narrow row.
- Tags, monograms, glyph tokens and date blocks grow with the reader's text, as large as the row's words at 130% and
  200%.
- The docs say what each part is in plain words, without the design notes they were written from.
- `example/lib/main.dart` is Shelf, one app to copy: the host, the shell with three places, a list with a pushed page, a
  form, a dialog and settings with the six palettes. The gallery is `example/lib/gallery.dart`.
- The README: the install line every snippet compiles after, the host, building an app (the shell, a list and its page,
  forms, dialogs, the palette picker), the building blocks and which row to use.

## 0.7.0

- Requires ui_core 0.7.1. Every target's floor is 40 by 40 (WCAG 2.2's minimum) under a finger and a pointer; it was 48 and 44.
- Removed `FrostedBreakpoints.touchHitTarget` and `FrostedBreakpoints.minHitTarget`; read `FrostedBreakpoints.hitTargetOf`, or the new `touchTargetOf`. `FrostedBreakpoints.targets` is `final`.
- `FrostedChoices`, `FrostedBreadcrumb` and `FrostedRecordHero`'s chips stand their spacing apart, targets reaching into the room between (ui_core's `RawChipGroup`). A breadcrumb's page stands as tall as its links' targets, so a wrapped trail's lines step evenly.
- New `FrostedThemeData.fontFamilyFallback` (constructor, `from`, `copyWith`): the fonts every text style falls back to.
- Colours are walked with ui_core's `RawPalette`; presets move by at most 31/255 on a channel, most by under 8. Opal's quiet ink by night reads on the lit wash too (#C6C3D4 to #D1CFDE).
- Six palettes: opal (the default), quartz, garnet, glacier, jade and copper. `FrostedThemeData.cobalt` is deprecated and leaves `presets`; use `FrostedThemeData.from(accent: Color(0xFF0668DE))`. The example's Foundations page shows the six.
- The time and date pickers show no English title in another language; a screen reader names the card a dialog.
- 12-hour time wheels stand together at the middle; the 24-hour clock is unchanged.
- The date picker's card holds its month's weeks with its head fixed; new `FrostedDatePicker.onDisplayedMonthChanged`.
- Today's figure takes the days' ink; its ring marks it.
- At 200% text a pill and a wrapped button keep their words 4 or more from their edges.
- A dimmed `FrostedAvatar` or `FrostedPerson` reads 4.5:1 (it was 3.7:1); a disabled `FrostedSwitchRow` says it is off to a screen reader.
- A chosen tab's words by night, and a pane's share, note and due days, read 4.5:1 (they were 3.5-4.4:1).
- `FrostedIconPicker`'s wells are each their own target, 8 apart.
- The README opens with a whole app in 12 lines, and its pictures show this release.

## 0.6.3

- Requires ui_core 0.6.1. `FrostedTimePicker`'s wheels, and `FrostedTime.format`, write a time in the app's digits through ui_core's `formatHour` and `formatMinute`: Arabic's ٩ (٢١ on the 24-hour clock) and ٠٥, not 9 and 05, also when the app gives Frosted words of its own. English is unchanged. The hour wheel stays left of the minutes in a right-to-left app. `FrostedFormat.time` says it is English and points to `formatTimeOfDay`.
- A chosen day in a grid casts no drop shadow: `FrostedCalendar`, `FrostedDatePicker` (and so `showFrostedDatePicker`) and a range's ends in `FrostedDateRangePicker` ink the day in place. By day the shadow smudged the band beside a range's ends. Buttons keep their shadow.
- By night a range's band is the accent's wash laid twice, 1.34:1 on the night canvas, where it was 1.13:1 and a range's run barely showed. By day it is unchanged.
- By night `FrostedDialog` and the cards `showFrostedDatePicker` and `showFrostedTimePicker` raise wear their rim lit from above: bright along the top, fading down the sides, gone at the foot. It was an even stroke all round, as if lit from every side.
- By night the ink `FrostedButton`'s word, and a chosen day's figure, set one weight heavier (700, from 600), where they are dark on a light pill: at the same weight they read lighter than the light word on the glass beside them. The act keeps the room it takes by day: the heavier word is centred on its day width, so a pill is as wide by night and nothing beside it moves when the theme turns.
- `FrostedThemeData.from` changes colour only: every word keeps Opal's type, the look's own (its faces, sizes, weights, lines and tracking), in the seeded theme's inks. It took the base colour set's tracking (0.1 on 13 px), so every label set wider than the default's (about 1.2 px on "Switch task") and a phone's pair of wide acts could stack under a seeded theme where the default kept them side by side.
- `showFrostedDatePicker`'s and `showFrostedTimePicker`'s cards stand on `FrostedDialog`'s inset (24) and end in its acts: Cancel and OK are the dialog's pair, the same pills and words, 10 apart (16 wide) and stacked when they don't fit side by side. They stood on a 16 inset, 8 apart, as wide acts a size larger than the dialog's. A month's inset gives way, down to 16, only where its seven columns would lose the touch target (a phone under a finger).

## 0.6.2

- `FrostedDateRangePicker`'s and `FrostedCalendar`'s months side by side each title their month over the centre of its own grid. A month with one arrow kept no room for the other, so its title leaned half an arrow (24 under a finger) toward the gutter.
- A range's band runs on at a row break, square to the row's edge, as Material's range band does, and an end day at its row's edge keeps its half there: one range reads as one across the break. The ink discs at its ends, and a preview's end, are its only round ends. The band was round at every row break (20–21 | 22–24 read as two ranges), and an end at its row's edge had no half (in Arabic, a range from a Friday).
- `FrostedDatePicker`'s arrows, and so `showFrostedDatePicker`'s, stand on the centres of the last two columns, over the days they step from, where a column holds an arrow's touch target (a desk's card under a pointer); in a narrower card they stand side by side at the end as before, each target whole. At 1440 they sat up to 3.5 off Fr and Sa.

## 0.6.1

- Today is one mark in every view: `FrostedCalendar`, `FrostedDateRangePicker` and `FrostedDatePicker` (and so `showFrostedDatePicker`) ring today in a hairline of the quiet ink, by day and by night. By day it was a white bead in the calendar and a disc darker than the dialog in the date picker. When today is the day chosen, the ring stands just inside the ink disc in the disc's words at half strength, so today still reads and stays a quiet mark.
- By day `FrostedDialog` and the card `showFrostedDatePicker` raises wear the glass's lit rim: the lit hairline round the card, the sheen under it along the top, and no dark ring inside it.
- By day a glass `FrostedButton` standing on another glass (a dialog's or a sheet's Cancel) catches the light from above, as glass does: brighter along its top under its sheen, where it was a flat step of grey. It keeps its size and stays quieter than the ink act beside it.

## 0.6.0

- Requires ui_core 0.6.0, whose parts that still began with `Design` take `Raw` names (`DesignStyleOf` is `RawStyleOf`, `DesignDialogRoute` is `RawModalDialogRoute`). Frosted's code and docs say the new names. The old names stay through ui_core 0.6 as deprecated aliases, and `dart fix --apply` moves an app's code.
- A calendar's and a date picker's head writes its year in the app's digits also when the app gives Frosted words of its own: Arabic's "نوفمبر ٢٠٢٦", not "نوفمبر 2026". `FrostedCalendar` paints its days with ui_core's `RawCalendarDayDetails.label`, in the same digits as before.
- `FrostedDatePicker`, and so `showFrostedDatePicker`, numbers its days in the app's digits (Arabic's ٢٠, not 20), as `FrostedCalendar` already did.

## 0.5.0

- Needs ui_core 0.5.1.
- Parameters take the names Flutter gives the same thing. A field's words are named as `InputDecoration` names them: `labelText`, `hintText`, `helperText` and `errorText`. Each parameter's field takes the new name too. `dart fix --apply` makes every rename below; `frosted_ui`'s `lib/fix_data.yaml` holds them.
  - `label` → `labelText`: `FrostedTextField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedInputGroup`, `FrostedInputOtp`, `FrostedFormField`, `FrostedAmountField`, `FrostedSearchField`, `FrostedSearchLink`, `FrostedNumberField`, `FrostedSelect`, `FrostedCombobox`, `FrostedMultiSelect`, `FrostedFileUpload`, `FrostedRadioGroup`, `FrostedBareField`, `FrostedCommand`
  - `hint` → `hintText`: `FrostedTextField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedInputGroup`, `FrostedAmountField`, `FrostedSearchField`, `FrostedSearchLink`, `FrostedCombobox`, `FrostedMultiSelect`, `FrostedFileUpload`, `FrostedBareField`, `FrostedCommand`, `FrostedCommand.show`, `FrostedComposer`
  - `helper` → `helperText`: `FrostedTextField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedInputGroup`, `FrostedInputOtp`, `FrostedFormField`, `FrostedAmountField`, `FrostedSelect`, `FrostedCombobox`, `FrostedMultiSelect`
  - `error` → `errorText`: `FrostedTextField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedInputGroup`, `FrostedInputOtp`, `FrostedFormField`, `FrostedSelect`, `FrostedCombobox`, `FrostedMultiSelect`, `FrostedFileUpload`, `FrostedRadioGroup`
  - `obscure` → `obscureText`: `FrostedInputOtp`
  - `prompt` → `hintText`: `FrostedSelect`
  - `displayString` → `displayStringForOption`: `FrostedCombobox`, `FrostedMultiSelect`
  - `light` → `theme`: `FrostedHost`, `FrostedPreview`
  - `dark` → `darkTheme`: `FrostedHost`, `FrostedPreview`
  - `activeIndex` → `selectedIndex`: `FrostedPreview`
  - `multiple` → `multiSelectionEnabled`: `FrostedToggleGroup`
  - `allowEmpty` → `emptySelectionAllowed`: `FrostedToggleGroup`
  - `onChanged` → `onSelectionChanged`: `FrostedToggleGroup`
  - `first` → `firstDate`: `FrostedDatePicker`
  - `last` → `lastDate`: `FrostedDatePicker`
  - `count` → `pageCount`: `FrostedPageDots`
  - `destructive` → `isDestructiveAction`: `FrostedMenuItem`, `FrostedActionSheetAction`, `FrostedPanelRow`, `FrostedDialog`, `FrostedDialog.show`
- Removes the members deprecated since 0.2.0 and 0.3.4, which nothing in the package read or drew. No `dart fix` moves them; each deprecation named its replacement.
  - `FrostedLocalizations.cut`, `copy`, `paste`, `lookUp`, `searchWeb`, `share` and `scanText`: the text menu says `MaterialLocalizations`' words.
  - `FrostedThemeData.copyWith`'s `shadows`, `glass`, `pearl` and `sheens`: a preset keeps them, and `opaqueMaterials` is the solid form for high contrast.
  - `FrostedFocusRing.layers`, `FrostedFocusLight`, `frostedFocusLight`, `frostedFocusInk`, `frostedFocusWash`, `frostedFocusGlow` and `frostedErrorEdge`: focus clears the frost (`FrostedFocusRing`), and an invalid field keeps its neutral rim.
- A field's help and error are read on the field. `FrostedTextField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedInputGroup`, `FrostedAmountField`, `FrostedSelect`, `FrostedCombobox` and `FrostedMultiSelect` lay out their label, help and error through ui_core's `RawInputDecorator`. A screen reader hears them on the field's node, and the drawn words stay out of the tree. A text field's entry is that node, also beside a key (a password's reveal). An amount field's node reads its label, its sign and the figure; a multi-select's entry is the field's node, alone or beside its tags, and that node spans the entry's lane, a touch target tall (beside its tags it stood at its line's height and said the field's name twice). The parts' `frostedFieldColumn` lays a field out, and `FrostedFieldTarget.ownNode` and `FrostedBareField.ownNode` leave the node to the field round them.
- A dialog's and a sheet's acts stand on ui_core's `RawActionBar` (the parts' `FrostedActBar`). They share the row while each fits its share, else they stack at full width with the confirming one (the last given) on top. A dialog's own `actions` of three or more used to stack with the first on top.
- A combobox's and a multi-select's entry says whether its list stands open (expanded or collapsed), and the combobox's and the select's chevrons turn while it does. The parts' `FrostedEntryOpen` carries it to the entry.
- A menu opened from the keys focuses its chosen row as the row mounts, with no post-frame focus.
- Toasts stand 12 over what ui_core's `RawToasterKeepClear` keeps clear: the tab bar, a screen's footer and a floating action bar. They follow the bar as it moves, and stand 12 over the safe inset where nothing is kept clear (16 before, on a screen with no inset). Toasts are no longer padded by a measured bar height. These go with it, and no `dart fix` moves them:
  - `FrostedToastLook.bottom`: the toaster places the toast.
  - `FrostedBottomStand.reachOf`: a stand keeps the toasts clear itself.
  - `FrostedChromeMetrics.toastBottom`: `toastOverBar` is the gap.
- Diagnostics name `displayStringForOption` and `onSelectionChanged` as the parameters are named.
- `FrostedLastInput.keys` is a `ValueListenable<int>`. An app reads the count and listens to it; only Frosted counts. Code that set or disposed it no longer compiles, and no `dart fix` changes it.

## 0.4.1

- Needs ui_core 0.4.1.
- A menu bar's or a context menu's entry with `isDestructiveAction` sets its words in the over tone, as a destructive `FrostedMenuItem` does.
- `FrostedCombobox` opens its list where ui_core's combobox opens it: under the field, or above it when the room below can't hold the list and there is more room above.
- An app's leak-tracked test that opens a Frosted menu stays leak free. Before, the menus' app-wide key count, a `ValueNotifier` that is never disposed, was reported as a leak by the first such test.
- A combobox's open list is its own glass: it frosts the card, and the words on it, under it, by day and by night. Before, a list dropping over a card showed the card through it.
- `showFrostedDialog` dims and softens the page under its dialog, as `FrostedDialog.show` does.
- `FrostedMenuItem` takes `destructive`: its words are set in the over ink, as the action sheet sets a loss.
- `FrostedErrorState` stands on the empty state's glass tile, with a band of the over hue along its top edge where the empty state has the spectrum, and its warning on an over disc.
- Pages standing side by side under a `FrostedHost` (a list beside its detail) stand on one light, with no seam where they meet.
- `FrostedListTile` takes `action`, a control after the row's end (its menu button). It stands on the chosen row's plate and stays its own target, apart from the row's press and its words.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47. `frosted_ui` re-exports ui_core, whose types now take `Raw` names (`DesignPressable` is `RawButton`). The old names stay through ui_core 0.4 as deprecated typedefs, and `dart fix --apply` renames them.
- `FrostedRadioGroup` and a one-at-a-time `FrostedToggleGroup` are Flutter's `RadioGroup`, each option a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside. They answer Tab and the arrows as before, and a toggle strip with `allowEmpty` still clears on a press of its chosen toggle. A radio shows its focus and its press as Flutter's `Radio` does, and on iOS and macOS an option also reads as selected.
- `FrostedTooltip` is Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`. It fades on Flutter's tooltip timing, and each tooltip along a toolbar waits its half second.
- A `FrostedIconButton` with `selected` reads as a button, selected while on, as `IconButton(isSelected:)` does, and so does a `FrostedWeekStrip` day, selected while kept. Before, they read as switches.

## 0.3.4

- Chosen glass stays glass. A chosen chip prints a check before its word, an on switch a check beside its knob, a checkbox its check, a radio its dot and a menu's chosen option its tick, inside the glass, and the chosen glass is a little clearer. A chosen quick amount or icon well prints a dot in its corner, and a toggled icon button a dot under its glyph. Each mark stands at 3:1 or more against the unchosen part. The calendar's chosen days stay ink.
- Rims are thin and neutral. The credit card's rim is white to grey, not pink to blue. The switch and slider knobs take the glass rim, not a dark edge, also while dragged.
- Glass has no dark edge. An empty checkbox, round or square, an unchosen radio, an empty star, a menu option's empty check, an off switch's track and a segmented strip are each a small bead of glass in a field's language: the lit white rim by day, a faint inner shade, the night glass's rim by night. By day the calendar's and the date picker's today is a bead too; by night it keeps its light ring. They no longer draw a dark 3:1 ring: by day they stand about 1.2:1 off the glass, no darker than a field's edge. A knob's day shade is broad and faint, with no line round it, and the chosen segment's plate lifts on a broader, fainter shadow. By day no line of a preset built from tokens is darker than Opal's: where its palette's hairline or its menu, sheet or track edge is an opaque grey darker than Opal's line, it takes the preset's ink at Opal's strength instead. A banner's day edge is the lit hairline.
- An invalid field keeps its neutral rim; its message says what is wrong. An invalid checkbox keeps its neutral rim and prints `!` (or its check) in the error ink.
- By day, keyboard focus also lifts the part: its soft shadow deepens a little, as a pane rising off the glass. At night the rim light alone shows focus.
- A pointer over the credit card clears it a little: its pearl thins and a reflection crosses its face. Focus clears it more, on the tilted face.
- `frosted_parts` adds `frostedLift`, the day lift's shadows for a part built outside the package.
- A radio group and a one-at-a-time toggle strip answer the keyboard as a radio group (ui_core's `DesignRadioGroup`). Tab lands on the chosen option, or the first that can be chosen, and a second Tab leaves the group. The four arrows choose as they move, wrapping and passing over an option out of use; Left moves forward right to left. A strip of toggles that are each on or off keeps its arrows between them.
- A table row that can be chosen is heard as a checkbox, checked or not, not as a button (ui_core 0.3.4).
- Deprecated, to be removed in 0.4.0: `frostedErrorEdge`.
- Stands on ui_core 0.3.4 and ui_core_test 0.1.4.

## 0.3.3

- Keyboard focus clears the frost and lights the part's rim instead of drawing a coloured halo round the part. The focused part's frost wipes partway clear: more of the colour behind it comes through, with less milk under the part and less blur on its own glass. Its own thin rim brightens to white: the rim it already has, no wider, or a hairline just inside its outline where it has none (a filled button, a chosen check or radio, a row in a list or a menu). A rim that is the part's dark outline (an empty check, an off switch's track) stays, and the light comes in just inside it. The slider lights its knob, not its tracks, and the credit card clears and lights on its own tilted face. There is no accent colour and nothing outside the part. Words on a cleared part read as they do at rest over any backdrop, because the clearing never takes the glass below the ground its words are held on. A pointer over a part only clears it a little, with no rim light; a press still sinks it. A focused field no longer turns white, and a lit row in a menu or a list clears instead of showing the wash, which now shows only while it is pressed; the row the keys hold also lights its rim.
- `FrostedFocusRing` takes `hovered`, the lighter clearing under a pointer. For parts built outside the package, `frosted_parts` adds `FrostedCleared`, `FrostedClearing` (with `litOf`, for a part that draws its own rim), `FrostedClearPatch`, `FrostedClearingHeld`, `frostedRimLight` and `frostedRimIsBoundary`.
- Deprecated, drawn by nothing and to be removed in 0.4.0: `FrostedFocusRing.layers`, `FrostedFocusLight`, `frostedFocusLight`, `frostedFocusInk`, `frostedFocusWash` and `frostedFocusGlow`.
- The card glow makes its two blurs once instead of on every build, and the flow chart repaints only when its layout or source hue changes. The example builds Harbor's Settings when it is first shown.
- Stands on ui_core 0.3.3 and ui_core_test 0.1.3.

## 0.3.2

- `FrostedLocalizations.delegate` now serves every locale. It served English alone, so an app in another language that installed it was warned at startup that its locale had no Frosted delegate. With it installed, a reader of another language hears ui_core's `DesignLocalizations` words wherever a part says a word every design system shares: the month and day names of the calendar and the date picker, a picked time (`FrostedTime.format`), the error state's Try again, the done mark's Done, and the time wheel's columns. An app's own Frosted words still win, and English readers keep Frosted's own ("Monday, March 9, 2026").

## 0.3.1

- The time wheel names its hour, minute and day-period columns, and says AM and PM, in the reader's language: Frosted's own words when an app gives them, else ui_core's `DesignLocalizations` (it said Hour and Minute in English in every locale).
- Keyboard focus now lights the glass instead of ringing it: the rim goes bright, the frost brightens and a soft glow of light stands round the part. By day the glow is a clear tone of the theme's focus hue, never a dark slate line; by night a pale one. It meets 3:1 against the unfocused part on every preset, day and night, at 1x and 2x text. Rows in a list, a menu, a settings group (`FrostedValueRow`) and a form (`FrostedFormRow`) light from inside their edge, their plate reaching a little past the row into the group's inset, so the light never covers a row's words, its chevron or trailing button, its neighbours or its panel's edge. Focused fields and the search field light the same way.
- `FrostedFormField` keeps each control of a group in its own semantics node, under the field's label. Groups are a segmented button, radios, choices, a toggle or button group, filter chips, a number field, a colour or icon picker, or controls in a row, column or wrap. Previously a group was merged into one node, so with semantics on (a screen reader, or a web app with semantics enabled) every tap went to its first control. `mergeSemantics` is now `bool?`; null, the default, decides by the child. A group that names itself in the field's words, such as a segmented button labelled as its field, is announced once instead of twice.
- `FrostedNumberField` shows a plain number by default, with an optional `unit` after it (`unit: (n) => n == 1 ? 'person' : 'people'`), read with the figure. Set `money: true` for an amount with its currency sign. Each round goes out of use at its bound. `FrostedAmountField` takes a `sign` (null for none) and a `suffix`.
- `FrostedNumberField`'s minus and plus rounds are now as tall as the figure's well between them (64 at 100%, growing with the text), so the row stands at one height. They were 48 beside a 64 well. Where the row is too narrow for that (200% text on a phone), the rounds give way only as far as the well's three figures need, centred on it, never below 48, so the figure is never cut.
- Menus widen with the text size, up to the window's margins, and a long entry name wraps to a second line. At 200% on a phone, month names no longer truncate beside their amounts.
- A full-width button whose words wrap at large text keeps a line's room above and below them, so its first and last lines stay off the face's edge and its round ends.
- `FrostedButton.destructive` is glass tinted with the theme's danger hue. Its word holds 4.5:1 on the tint, day and night.
- A filled button out of use is now faint glass (the dimmed pane a glass button out of use shows) with its word over it in the quiet ink at full strength, not a dimmed ink pill whose word fell under 3:1.
- The calendar, the week strip and date marks show their days in the reader's digits (Arabic's ١٨), matching how they are read.
- Harbor Activity now searches merchants, categories, accounts, transaction status and amounts. The detail pane follows the selected filter and clears when there are no matches.
- Split a transaction into equal shares, with any leftover cents allocated exactly. Save or cancel a split and reopen it from the transaction. Get help opens assistance for the selected transaction. The monthly spending limit opens an editor and retains the saved amount.
- Tables keep file types and sizes legible at larger text sizes and inset their selection controls. At the reader's own text size a table keeps to its width (on a phone its checks give up their inset first); it scrolls sideways only once larger text would break its words. Weekday labels and dates scale together. Segmented choices stack when they outgrow a row, sign-in labels wrap, and swipe actions allow space for their full labels.
- Sliders and range sliders use a contrasting active track and thumb outline.
- The month menu keeps the chosen month in Arabic, and the gallery heading stays on one line at the phone’s 2× text setting.

## 0.3.0

Frosted 0.3.0 stands on ui_core 0.3.0: its dialog, sheets, tooltip, tab bar, wheels, number field and rating keep
their paint and take their behaviour from ui_core's parts, and it gains a context menu.

**Breaking**

- `FrostedNumberField` hands back a typed figure at each key only while it stands between `min` and `max`; one
  outside waits until it is taken (Return, or the focus leaving) and is clamped then: with a floor of 5, typing 12 no
  longer snaps to 5 at the 1. A round moves the value to the next multiple of `step` from `min`, so a round at 5 of a
  step of 10 lowers it to 0. A screen reader hears one field that steps up and down, not two buttons beside it.
- `FrostedRating` can be cleared: Home or 0 sets none, where the arrows stopped at one step.
- `FrostedTooltip` is a `StatelessWidget` and `FrostedTabBar` a `StatefulWidget`.
- In `package:frosted_ui/frosted_parts.dart`: `FrostedSoftDialogRoute` is a ui_core `DesignDialogRoute` (its page is
  `builder: WidgetBuilder`, not `pageBuilder`, and it has no `transitionDuration`); `FrostedSoftSideSheetRoute` has no
  `transitionDuration` (ui_core's side sheet moves on a spring); `FrostedSoftensBelow` is gone, the routes softening
  the page below through `frostedSoftBarrier`, their `barrierBuilder`.
- The checks Frosted's own tests ran from `ui_core` are in `ui_core_test` (a dev dependency).

**Moves**

- The dialog and the sheets open and close on a spring (ui_core's sheet spring, which settles in about a quarter of a
  second), from wherever they are when they turn; a sheet let go mid-drag carries the finger's speed. Under Reduce
  Motion the panel cuts in while the page below dims, rather than fading: glass under a fade reads clear.
- `showFrostedDialog` grows its card in over the page as `FrostedDialog.show` does, rather than fading it.

**Added**

- `FrostedContextMenu`: a menu of `DesignMenuEntry`s opened where the user asks for it, by a right click, a long
  press, Shift+F10 or the Menu key, its rows the menu bar's.
- `frostedShortcutLabel(context, activator)`: a shortcut written as Frosted's menus write it, "⇧⌘Z" on a Mac (each
  symbol its glyph) and "Ctrl+Shift+Z" elsewhere. The gallery's menus and palette write theirs with it.
- `FrostedCombobox` and `FrostedMultiSelect` say a `search` is loading, and say when it failed with a Try again row
  that Down reaches and Return runs; `debounceDuration` waits for typing to rest.
- `FrostedAmountField` takes `onEditingComplete`, `inputFormatters` and `keyboardType`; `FrostedSheet.raise` takes a
  `semanticLabel`, and `FrostedSheet.show` names its sheet by its title.
- In `package:frosted_ui/frosted_parts.dart`: `theme.dart` copied out of the package analyzes on its own. The baked
  token records (`FrostedTokens` and its parts) are a library of their own, and the theme's glass and control edge
  are drawn from its colours (`frostedMaterialsOf`, `frostedRestRingOn`), not from a theme of the package's.
  `frostedFocusInk` gives the ink focus is drawn in.

**Flutter 3.50**

- The example and the tests stand on `material_ui` and `cupertino_ui`, which Flutter 3.50 asks for in place of
  `package:flutter/material.dart` and `cupertino.dart`. The README's set-up starts an app on `material_ui`'s
  `MaterialApp`, whose page routes take Frosted's motion from `FrostedTheme` with no `ThemeData` of their own.
- `FrostedPreview`'s app stands in a semantics container of its own. The route under a nested app stands a modal
  barrier, which hides from a screen reader whatever painted before it in its container, and `material_ui`'s
  `MaterialApp` holds none of its own as Flutter's did: a heading above a preview left the page's semantics. The
  gallery's demo apps and Harbor's navigator stand in containers of their own too.
- `FrostedNavigationBar` stands on its fade into the canvas again, 104 up from the screen's foot, as the source's
  tab bar does: a card scrolling on under the glass dissolves into the canvas there, so its rim no longer runs beside
  the slab's sides on the same gutter and its rounded foot no longer frames the slab from under it. The inventory
  stands the bar on a stage of the canvas the fade's height, so the fade meets the canvas rather than drawing a box
  on the card.
- Keyboard focus shows as light, never a dark line round glass. By day a theme whose accent is its words' ink (opal)
  draws focus in its cool blue, not near black: the focus ring's line and a focused field's edge (still under its
  white glow). Themes with a coloured accent draw focus as before, and by night focus is as it was.

**From ui_core 0.3.0**

- The tooltip stays while the pointer moves onto it, one shows at a time, and along a toolbar the next shows at once.
- The tab bar is one Tab stop; the arrows move along it (mirrored right to left), Home and End to its ends, and a
  screen reader hears a tab bar, each tab with its place ("Income, tab 2 of 3").
- The wheels take Page Up and Page Down, Home and End, and a row's first letters; Left and Right move between the time
  picker's wheels; a row crossing the band ticks.
- The rating shows where a press would set it while a pointer rests over it, and takes End and the digits.
- The dialog tells a screen reader it is a dialog, `FrostedDialog.show`'s an alert; the dialog and the sheets keep
  focus inside them and give it back as they close, and a sheet, a side sheet or a page dragged and let go where it
  was holds the focus again. Escape closes a dialog or a sheet whose barrier a tap does not dismiss, however the focus
  sits (a `PopScope` still refuses it).
- A tab whose words grow where it stands (larger text, the chosen tab's words turning bold) lays the tab bar out
  again rather than cutting its words.

## 0.2.1

Frosted 0.2.1 stands on ui_core 0.2.1. Nothing is renamed or removed.

- iOS's Reduce Motion now calms Frosted. Flutter reports it in `AccessibilityFeatures.reduceMotion`, not
  `MediaQuery.disableAnimationsOf`, which was all `FrostedMotion.of` read, so on an iPhone set to Reduce Motion every
  switch, toast, menu and sheet still eased. `FrostedMotion.of` reads ui_core's `designReduceMotionOf` (Android's Remove
  animations, the web's `prefers-reduced-motion` and iOS's Reduce Motion), and the progress indicators, the skeleton
  and the loading state stop and start their loops as the setting changes.
- An insight's visit dots no longer say "1 visits": `FrostedLocalizations.visits(count)` speaks them in the app's
  plural forms, "1 visit" and "13 visits" in English by default. It has a body, so localizations written for 0.2.0
  still build.
- From ui_core 0.2.1: a menu or popover gives focus back to the control that opened it as it closes, a combobox's list
  no longer opens again on that returned focus (so Android's back pops the page), and Home and End keep the item they
  focus in view.

## 0.2.0

Frosted 0.2.0 stands on ui_core 0.2.0.

- Fields, sheets and menus no longer crash in apps set to a language other than English; their built-in labels now
  follow the app's language. The theme brings the Material and Cupertino words its parts need when the app gives none
  (in every language Flutter translates, English for the rest), and a field's text menu says Cut, Copy and Paste in
  the app's language.
- The words every look shares (Cancel, Close, Today, ...) come from ui_core in 30 languages; `DesignLocalizations` is
  exported beside `FrostedLocalizations`. A pending transaction's note is a word of `FrostedLocalizations`
  (`pending`), so it is translated with the rest.
- Every control is a finger's target: 48 px under a finger and 44 px under a pointer, through ui_core's
  `DesignTapTarget`, so what a tap reaches, what a screen reader outlines and the layout agree. A field answers a tap
  anywhere on its well; a removable tag answers in its lane; the filter chips and a phone's tab strip run on under
  the screen's gutters and take taps there.
- Shadows are whole: a strip, a sheet or a swipe row no longer cuts the shadow of a chosen plate, a lifted card or an
  action; a swipe row clips only along its swipe.
- Large text: filter chips and segmented buttons grow with the reader's text size; a shared strip ends a word too
  long for its share in an ellipsis; a form row's control moves under its words when they have no room beside it.
- Spacing on a 2-point grid: the gaps and insets that sat at 3, 5, 11 or 13 now sit at 2, 4 or 12; the segmented
  control is 28 tall in a 32 strip, as iOS's.
- The tab bar stands on the page's margin with its chosen plate set in evenly; a list group's hairline is a rule over
  the row, not a box round it; the command palette dims and softens the page behind it as every raised slab does.
- Pages move in Frosted's own way on every platform, rather than the platform's: a page pushed over another clears in
  as it settles 24 px toward the end (300 ms), the page under it standing still, and goes back the way it came. A
  `FrostedPage` takes it, and so does every page route of an app on `material_ui`, the Material Frosted is built on;
  an app on Flutter's own `MaterialApp` puts `frostedPageTransitions` in its theme's `PageTransitionsTheme` (the
  README's set-up does), and its `MaterialPageRoute`s and go_router's pages match. A full-screen dialog rises 24 px
  instead, iOS keeps its drag from the edge to go back (ui_core's `DesignSwipeBackPageTransitionsBuilder` round
  Frosted's motion, in the map's iOS entry), and Reduce Motion makes it a cut. Switching tabs or sidebar
  destinations changes the page in place.
- By night a switch that is on shows a dark knob on its light track (it read as off or disabled), and a field, a code
  box or a well in error is edged in red rather than in a pale pink that read as focus; by day the error edge is a
  clearer red too. The empty state's light no longer stands in a pale box.
- Open lists show the chosen option at a glance. In a select's or a menu's list, and in the lists a combobox, a
  multi-select or a menu bar opens, the chosen row stands on the brighter chosen glass, as a chosen chip or tab does
  (it was a checkmark on the same quiet tint a hover used). A pointer over another row, or the keyboard holding one,
  lights it with the quieter tint, never the chosen glass, so neither reads as a second choice; a menu's rows now
  light under a pointer too. A multi-select's tags, typed words and hint start where every other field's words do
  (they stood 4 px further out).
- Every menu lights one row at a time: a select's or a menu's, a menu bar's and a split button's. A pointer moving
  over a row moves the lit row there and the keys go on from it (Return takes the pointer's row in a menu); a pointer
  resting on a row the keys left lights nothing. Opened by a pointer, a menu lights no row until the pointer or a key
  moves (a menu bar's or a split button's lit its first row); the first Down then lights the first row. The keyboard's
  ring stands inside its row, the menu's inset clear all round it and its corners concentric with the menu's (it stood
  4 px outside the row, about 2 px from the menu's edge).
- A select's and a menu's open list take the keyboard: opened by a key (Enter or Space, or an arrow on a select) the
  chosen option takes the focus, or the first when none is chosen; the arrows move at once (right after a pointer
  opened it too) and go round the ends, Home and End go to them, a typed letter jumps to the next option it starts,
  Enter or Space chooses and closes, and Escape closes and gives the field the focus back. A select tells a screen
  reader whether its list is open.
- A combobox's and a multi-select's lists take ui_core 0.2.0's keys: the arrows go round the ends, and on a closed
  list they open it without moving. A combobox opened before its words are edited lists every option with the chosen
  one held (it listed only that one); edited words narrow it. `isOptionEnabled` on `FrostedCombobox` and
  `FrostedMultiSelect` dims an option the arrows then pass over and neither a press nor Return takes, nor typing in a
  multi-select. Their pointer and keys hold one row: a pointer moving over a row lights it and the arrows go on from
  there, so the list never shows two lit rows. A long list opens with its chosen row in view and keeps the row the
  keys light in view; a combobox at the foot of the screen opens its list above it when there is more room there (it
  opened below with room for a row). In a menu bar's menu a typed letter goes to the next item it starts.
- In a browser, typing goes on after Return in a combobox, a multi-select and a command palette's search: Return
  takes the option, adds the tag or runs the command, and the field keeps the focus and takes the next letters (a
  multi-select's next tag needed a click, and the letters after Return went nowhere). `FrostedTextField` takes
  `onEditingComplete` for a field of your own that keeps the focus after Return, such as an "add another" field; use
  it in place of `onSubmitted`, never with it.
- Android's back closes what is open over a page before the page: a sheet, a dialog, a menu or a select's list, and
  now a popover, a split button's or a menu bar's menu (the focus back on its control) and a combobox's or a
  multi-select's list (the focus staying in the field).
- A tablet is no longer a stretched phone. From 600 wide (`FrostedBreakpoints.medium`, where Material's medium window
  class starts; `FrostedBreakpoints.isCompact` says a phone's) a sheet stands as the centred card it is on the
  desktop, and the tab bar hugs its tabs in the middle of the foot rather than spanning the window. A menu, a popover
  or a split button's menu opened by a key gives its first row the focus as it opens (its panel built nothing on its
  first frame).
- `FrostedTheme.of` gives the default theme when no `FrostedTheme` is above (as `Theme.of` does), so text selected on
  iOS under a host placed below `home:` no longer throws; `FrostedTheme.maybeOf` still gives null.
- Every public widget describes its fields in the inspector and in a failing test's tree, its defaults hidden; the
  parts that take a value in a range (sliders, a rating, page dots, pagination, a number field, a resizable split, a
  meter, a badge, a code field) assert it in debug builds.
- `FrostedStyle` is ui_core's `DesignStyle`, shared by every look; code that builds one changes nothing.
- Deprecated: `FrostedLocalizations`' `cut`, `copy`, `paste`, `lookUp`, `searchWeb`, `share` and `scanText`, which
  the text menu no longer reads; use `MaterialLocalizations`' button labels.
- Deprecated: `FrostedThemeData.copyWith`'s `shadows`, `glass`, `pearl` and `sheens`. A free shadow could make
  Frosted's soft lift a hard one, and an opaque or dark tint turned its glass into paint. Take them from a preset
  (`FrostedThemeData.preset`), or set `opaqueMaterials: true`, the solid form for high contrast. They still work until
  they are removed; no `dart fix` moves them, since no value stands in for them one for one.
- **Breaking** in debug builds: the ink act keeps its pill. A `FrostedButton` whose own `style:` gives it a shape that
  squares its ends fails an assert naming law 6 (the ink pill); a release build draws the pill. The theme's button
  shape (`FrostedComponentThemes.button`) still shapes every glass button and now passes the ink act by, so a theme
  of square buttons squares the glass ones only. To shape a button, shape a `FrostedButton.glass`.

## 0.1.1

- Filter chips (`FrostedFilterChipGroup`) no longer slide a chosen plate across the gaps between them: each chip
  carries its own chosen glass, which fades in where the chip stands while the chip left fades back. The segmented
  control, whose segments share one capsule, still slides.
- `FrostedSlider` shows the click cursor under a mouse, over its whole track and its thumb; while it is off, the
  cursor of what is under it.
- More parts show their cursor under a mouse: the click cursor on `FrostedNavigationBar`'s tabs, `FrostedNavAction`,
  `FrostedRangeSlider`'s track and `FrostedColorPicker`'s hue and opacity tracks (their thumbs keep the resize
  cursor); the open hand on `FrostedReorderableListView`'s grip, a `FrostedSwipeActions` row and a phone sheet's
  grabber.

## 0.1.0

- First release of Frosted as a package: light through frosted glass, by the names Material gives its components
  (`FrostedButton`, `FrostedTextField`, `FrostedSelect`, `FrostedAppBar`, `FrostedNavigationBar`,
  `FrostedNavigationDrawer`, `FrostedListTile`, `FrostedCheckbox`, `FrostedSwitch`, `FrostedSlider`,
  `FrostedSegmentedButton`, `FrostedTabBar`, `FrostedDialog`, `FrostedSnackBar`, ...), with `onPressed`,
  `value`/`onChanged` and `selectedIndex` throughout, from a phone to a desktop (menu bar, command palette, data
  table, tree view, resizable panes, hover card).
- `FrostedThemeData` shaped like Material's: `colorScheme`, `textTheme` (`displayLarge` to `labelSmall`, and the look's
  figures), `shadows`, and the look's own `glass`, `pearl`, `toast` and `hues`, each with `copyWith`; the theme has
  `copyWith`, `lerp` and value equality.
- `FrostedTheme` as an `InheritedTheme` and the whole install, in any app's `builder:` (Material, Cupertino or
  Widgets), with `darkData:` for the dark appearance; `AnimatedFrostedTheme`.
- Seven presets (opal, quartz, garnet, glacier, cobalt, jade, copper), each designed in light and dark, and
  `FrostedThemeData.from(accent:)` for a palette of your own that keeps 4.5:1 for words.
- `FrostedDensity` (standard, comfortable, compact), following the platform until set (compact on macOS, Windows and
  Linux); `FrostedTypeface` for your own faces; `components` for every part's theme; `style:` on the parts, a
  `FrostedStyle` with `ButtonStyle`'s slots.
- Tokens for your own parts: `FrostedCorners` (radii and the look's outlines), `FrostedSpacing`, `FrostedStrokes`,
  `FrostedMotion`.
- `FrostedGlyphs` (the glyphs the components draw, by meaning) and `FrostedLocalizations` (every word they say).
- Frosted's own text selection handles and context menu on every field; nothing of Material shows.
- Every control's target is 48 px under a finger and 44 px under a pointer; faces keep their size.
- `frostedLoadFonts`, to set the first frame in the bundled faces.
- No router: the package takes none.
- Bricolage Grotesque and DM Sans bundled (SIL OFL 1.1); icons from Lucide (ISC).
