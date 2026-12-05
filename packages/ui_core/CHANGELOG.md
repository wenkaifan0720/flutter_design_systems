## 3.1.0-dev.1

A pre-release of 3.1.0. Nothing breaks: old names keep working, deprecated, until 4.0.0, and `dart fix --apply`
moves your code to the new ones (`lib/fix_data.yaml`).

### Added

- `RawTapTargets.material` (48 × 48 for a finger, Android's guideline) and `RawTapTargets.cupertino` (44 × 44,
  Apple's). The default stays 40 × 40.

- `RawButtonRole` and `RawButton.role`: what a screen reader hears a pressable as, one of button, link, tab,
  checkbox, radio, toggleSwitch, menuItem and none. A checkbox, a radio and a switch say on or off with `checked`.

- `motion`, a `RawMotion`, on every part that ran on a `dampingRatio` and `stiffness` pair: `RawToaster`,
  `RawPopover`, `RawContextMenu`, `RawSelectPopover` (and `RawSelectPresentation.popover`), `RawPicker`,
  `RawSwipeActions`, `RawChart`, `RawPieChart`, `RawTabController`, `RawModalRoute`, `RawModalDialogRoute`,
  `RawBottomSheetRoute`, `RawBottomSheetPage`, `RawSideSheetRoute` and `RawSheetRoute`, and
  `navigationMotion` on `RawAdaptiveShell`. The routes take `closeMotion` too. A spring token runs as before;
  a timed token runs as the critically damped spring that settles in its duration, and `RawMotion.none` lands at
  once (`RawMotionPolicy.springOf`, new, says how). A token given wins over the pair.

### Deprecated

- `RawButton`'s `button`, `link`, `tab`, `toggled` and `inMutuallyExclusiveGroup`: give `role` instead
  (`toggled: x` is `role: RawButtonRole.toggleSwitch, checked: x`; `inMutuallyExclusiveGroup: true` is
  `role: RawButtonRole.radio`; `button: false` is `role: RawButtonRole.none`). Left at the default role, the old
  flags still decide. `dart fix` cannot read a flag's value, so this one is by hand.

- The `dampingRatio` and `stiffness` pairs on those parts, and the routes' `closeDampingRatio` and
  `closeStiffness`: give `motion: RawMotion.spring(dampingRatio: x, stiffness: y)` (`navigationMotion` on the
  shell) and `closeMotion` (dart fix; a call that gives one of a pair gets the part's default for the other).
- `RawTapTargets.floorFor` and `floorOn`: use `sizeFor` and `sizeOn` (dart fix).
- `RawSelectOpenPlace.unlitChosen`: use `chosenNotHighlighted` (dart fix).
- `RenderTapTargetPadding.faceRectOf` and `faceRect`: use `visibleRectOf` and `visibleRect` (dart fix). A
  subclass that overrides `faceRect` is still read.
- `RawAccentFill.ink`, and `RawPalette.accentFill`'s `lightInk` and `darkInk`: use `foreground`,
  `lightForeground` and `darkForeground` (dart fix).
- `RawStyle`'s colour slots take `ButtonStyle`'s names: `fill`, `foreground`, `edge` and `overlay` are
  `backgroundColor`, `foregroundColor`, `sideColor` and `overlayColor` (constructor, `copyWith`, getters, and
  `RawStyleOf`'s getters); `RawStyle.from`'s `disabledFill` and `disabledForeground` are
  `disabledBackgroundColor` and `disabledForegroundColor` (dart fix).
- `RawKeylineRegion`: it has no effect at run time; a keyline review names the widgets that hold regions by type.
- `RawKeylineFace`: pass the widget types that draw such faces to ui_core_test's checks (`faces:`, ui_core_test
  2.2.0); the checks read the marker until 4.0.0.
- `RawCapCenter.knownCapHeights`: declare a face's cap height with a `RawTypeface` in a `RawTypefaceScope`.
  ui_core still centres the families it lists.

### Changed

- `lib/fix_data.yaml` lists only `package:ui_core/ui_core.dart`. A design system that re-exports ui_core lists
  its own libraries in its own fix data, as `dart fix` follows no re-export.

## 3.0.0

ui_core 3.0 is one library, `package:ui_core/ui_core.dart`, under semantic versioning. The scaffold contract the
looks share and the component checklist leave for packages of their own, `ui_core_host` and `ui_core_inventory`, each
on Flutter alone, so ui_core carries only what a design system and an app build on. Nothing a part draws or does
changes.

### Moving from 2.x

Each break, and what to write instead. `dart fix --apply` makes the one marked "dart fix" (`lib/fix_data.yaml`;
`test_fixes/` holds it, before and after).

- **`package:ui_core/host.dart` is the `ui_core_host` package.** Add `ui_core_host: ^1.0.0` and import
  `package:ui_core_host/ui_core_host.dart`: `NavTab`, `ShellAction`, `ChromeGround`, `ChromeGroundScope`,
  `PreviewPlatform`, `PreviewDevice`, `PreviewFrameData`, `PreviewFrame`, `PreviewStage`, `PreviewPlatformDevice`
  and `MediaSlotImage` keep their names and behaviour. A look's host library (`<look>_host.dart`) re-exports it, as
  it re-exported `host.dart`.
- **`package:ui_core/inventory.dart` is the `ui_core_inventory` package.** Add `ui_core_inventory: ^1.0.0` and import
  `package:ui_core_inventory/ui_core_inventory.dart`: `RawInventory`, `RawInventoryRow`, `RawInventoryEntry`,
  `RawInventoryError`, `RawInventoryGallery`, `RawInventoryRowBuilder` and `RawInventoryGroupBuilder` keep their names
  and behaviour. A look's parts library re-exports it.
- **`ShellInsets` is `RawShellInsets`, in `package:ui_core/ui_core.dart`.** The bottom inset a shell's bar asks its
  pages to keep clear is ui_core's own, beside `RawAdaptiveShell`: a design system's shell publishes it over its pages,
  and its screens and toasts spend it. `RawShellInsets(bottomInset: 80, child: page)` and
  `RawShellInsets.of(context)` read as before. `dart fix` renames the class where it is used; an import that names it
  (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators (the analyzer flags it).
- **`RawRoutePresentation` and `RawRoutePresentationScope` come from `package:ui_core/ui_core.dart` alone.**
  `host.dart` re-exported them; import the main library.
- **2.0's `dart fix` changes are gone** (`RawShapeLimits` and the others "Moving from 1.x" marks). Move a 1.x app to
  2.x first.

## 2.2.0

- **`RawSlider`: one value along a track**, the single-thumb sibling of `RawRangeSlider`. A press sends the thumb
  under the pointer and a drag moves it, as Material's `Slider` (`interaction` takes `RawSliderInteraction`'s
  other ways: taps only, slides only, or the thumb alone); values snap to `divisions`, and the arrows (`step`), Page
  Up and Page Down (`pageStep`), Home and End move it, mirrored in right to left, on a vertical track that grows up or
  down (`growsToward`). A press focuses it without showing focus. One slider node carries `semanticLabel`, the value
  as a percentage (or `semanticFormatterCallback`'s words) and the values Increase and Decrease reach. It paints
  nothing of its own: `trackBuilder`, `thumbBuilder`, `markBuilder` (each division, or `marks`) and
  `valueIndicatorBuilder` (a bubble in the overlay while `showValueIndicator` says) get `RawSliderDetails`: the
  value, its fraction from the track's start, the `inset` the thumb stops at, and the states, the thumb's own hover
  in `thumbStates`. The cursor is click over the track, grab over the thumb and grabbing for the whole drag.
  `RawRangeSlider` now shares its track math; nothing about it moves.
- **`RawProgress`: how far a task has got, or that it is under way.** A value from `min` to `max`, or none while it
  can't say. `delay` keeps a quick task from flashing a bar, `minimumShow` keeps one that showed up long enough to
  read, and `maintainSize` holds its room while it is hidden; `active: false` hides it, after `minimumShow`. A screen
  reader hears it as Material's progress indicators: a progress bar with its percentage, or a loading spinner while
  the value is unknown, named by `semanticLabel` (`semanticValue` gives words of your own). `builder` paints it from
  `RawProgressDetails`: the value, its fraction, and whether it is indeterminate.
- **`RawMeter`: a known amount out of a whole**, as HTML's `meter`: a value held between `min` and `max`, with
  `low`, `high` and `optimum` putting it in a `RawMeterZone` (optimum, suboptimal, critical) as browsers do. A
  screen reader hears its name and its value, the percentage or `semanticValue`. `builder` paints it from
  `RawMeterDetails`.
- **`RawPagination` and `RawPageWindow`: pages of a long list.** The window says which pages show and where a run
  folds into a gap: the first and last `boundaries`, the page and its `siblings`, in one of three
  `RawPageWindowShape`s (`stable`, the default, keeps the number of keys steady as the page moves; `endRuns` shows a
  run at an end; `compact` shows only the ends and the page's neighbours), a gap of one page shown as that page
  (`fillSingleGaps`), or a list of your own (`RawPageWindow.from`). `RawPagination` makes each page a key: the
  current one is selected to a screen reader and takes focus and a press as the others do, a press on it staying put.
  The ways back and on come from `stepBuilder`, off at the ends. `layoutBuilder` lays the keys out from
  `RawPaginationParts`, whose `places` say what each stands for, so a look can pad its keys or put "Page 3 of 12" in
  their place where they don't fit. `semanticLabel` names the bar as navigation.
- **`RawSelect` chooses one of fixed options**, as Material's `DropdownMenu` and `DropdownButton` do, with no paint.
  The look paints the field (`fieldBuilder`, from a `RawSelectField`) and each option (`optionBuilder`), and decides
  where the list appears through `presentation`: a popover under the field (`RawSelectPresentation.popover`, the
  default, placed by its `placement` or a `positionDelegate`, a press outside going no further with
  `consumeOutsideTaps`) or a route of its own, a sheet, a dialog or a wheel (`RawSelectPresentation.route`, on the
  root navigator with `useRootNavigator`), whose `RawSelectMenu` holds `choose` and the ready list
  (`buildList`, with its `padding` and the `spacing` between rows). Options `isOptionEnabled` refuses are passed
  over. Opened from the keys or by a screen reader, the chosen option has the focus; opened by a pointer, the list
  lights none and holds the keys, its rows following the pointer, or starts at `pointerOpenPlace`
  (`RawSelectOpenPlace`): the chosen option unlit, the arrows stepping on from it, or lit as the pointer's place, as a
  native select's list opens. On a popover's field Down or Up opens the list; in it, Up and Down go round the ends,
  Home and End go to the first and last, typed letters go to the option they start (the same letter steps on, a run
  spells, a run that spells nothing starts over from its last letter), Enter chooses and Escape closes it unchanged,
  and the focus comes back to the field. A screen reader hears the field expanded or collapsed with the choice as its
  value, and each option selected or not. `doc/recipes.md` has a select in a form.
- **`RawFormField.forceErrorText`** shows an error the server sent back for the value, as `FormField.forceErrorText`
  does: it is the field's error while it is set, the validator is not asked, and a failed `RawForm` submit focuses
  the field.
- **`RawDisclosure` and `RawAccordion`**, as `ExpansionTile` and `ExpansionPanelList` do, with no paint: a header
  that opens and shuts a region under it on its `motion`, controlled (`expanded`), on its own
  (`initiallyExpanded`) or from Flutter's `ExpansibleController`. A screen reader hears the header expanded or
  collapsed, and a heading with `heading`, controlling the region `regionLabel` names; the look lays the header and
  the region out with `layoutBuilder`. A region that shuts leaves the
  semantics tree and the keys as the shut starts, and the focus in it moves to the header. `RawAccordion` groups
  disclosures by their `value`: several open at once (`multiple`, the default) or one, and with
  `collapsible: false` the open one stays open. `doc/recipes.md` has questions that open one at a time.
- **Overlays ask before a person opens or closes them.** `onOpenChangeRequested` on `RawPopover`, `RawContextMenu`,
  `RawSplitButton`, `RawSelect`, `RawModalRoute` (and so `RawModalDialogRoute`), `RawBottomSheetRoute`,
  `RawBottomSheetPage`, `RawSheetRoute` and `RawSideSheetRoute` hears a `RawOpenChangeRequest`: open or close, and
  what asked (`RawOpenChangeReason`: the anchor, a hover, a press outside, Escape, Back, an item's press, the
  surface's own close, a drag). Returning false refuses: nothing moves, the focus stays, and a refused drag springs
  back. `RawPopoverInfo.closeFor` closes a popover with a reason. Null, the default, asks nothing, as before.
  `doc/recipes.md` has a sheet that keeps a draft.
- **The inventory's slider, linear and circular progress indicator, meter, pagination, select and accordion rows
  name their behaviour**: `RawSlider`, `RawProgress`, `RawMeter`, `RawPagination`, `RawSelect` and `RawDisclosure`.
- **Recipes: a slider on `RawSlider`, a progress bar and pagination.** `doc/recipes.md`'s slider is now a
  `RawSlider` with a track and a thumb of its own; two new recipes build a progress bar on `RawProgress` and pagination
  on `RawPagination`.

## 2.1.0

- **`RawCarouselController` drives a carousel from outside**, as a `PageController` drives a `PageView`, so an app
  builds its own pager. `animateToPage`, `jumpToPage`, `nextPage` and `previousPage` turn it on the carousel's
  motion or one given, at once under reduced motion; next and previous go round only a carousel that loops. `page`
  is the slide shown, which the controller's listeners hear change, and `position` moves with a swipe, for dots that
  follow it. `RawCarousel.controller` takes it, and the carousel starts on the controller's page. The caller disposes
  it, as a `PageController`.
- **`RawSwipeActions.openFraction`** sets how far a slow swipe must open a side, as a share of its actions'
  resting width, for letting go to settle it open (0.4 opens a row as Fluent does). The default, 0.5, is the half it
  always was.
- **A turn from a control or the app is told to a screen reader while autoplay runs.** Only autoplay's own turns go
  untold; before, a control a touch pressed while the carousel played turned it untold too.

## 2.0.3

- **A reorderable list's handles grab, and the lifted item holds grabbing for the whole drag.** With no
  `RawReorderableList.mouseCursor`, every handle (`handle` and `buildHandle`) shows `SystemMouseCursors.grab`, and
  from the frame an item lifts to its drop the handles, all of the lifted item and the rest of the list show
  `SystemMouseCursors.grabbing` (a quick hand is past the lifted item until a frame brings it), as material_ui's
  `ReorderableListView` holds grabbing on its handles; a given `WidgetStateMouseCursor` also
  resolves `WidgetState.dragged`. Before, a handle showed the cursor under it and nothing showed the drag. No pixels
  move.
- A handle that a drag unmounts no longer sets its state after it is disposed, and a mouse drag on a handle no longer
  leaves a gesture recognizer undisposed (the item's long press replaced the handle's in the list).
- A handle's drag start is now ui_core's own `ReorderableDragStartListener` subclass (it holds the grabbing cursor),
  so a test that finds it by exact type, `find.byType(ReorderableDragStartListener)`, finds nothing: find
  `ReorderableDragStartListener` by subtype and skip the item's `ReorderableDelayedDragStartListener`.
- **A split view's divider holds its resize cursor for the whole drag.** While `RawSplitView`'s divider is dragged, both
  panes show the divider's cursor too (a quick hand is past the divider until a frame brings it), as `RawRangeSlider`'s
  track holds grabbing; a cancelled drag lets go of the divider. No pixels move.
- **The slider recipe holds one cursor through a drag.** `doc/recipes.md`'s slider showed the click cursor whenever a
  quick drag took the pointer past its thumb; its track now shows grabbing while it is dragged.

## 2.0.2

- **A selected tab wider than its scrolling strip shows where its words start.** `RawTabBar` reveals such a tab at
  its reading start, left to right or right to left, instead of at whichever end is nearer.
- **`RawTabBar.scrollInsets` keeps room for a look's scroll hints.** Opt-in: while the tabs overrun the width, they
  scroll between the insets, so no hint covers a tab, and no tab is wider than the room between them. The strip is
  fitted in its own layout and shows the tab in use from its first frame and after a resize.
- **`RawTabBar.labelDirectionOf`** gives a caption its own reading direction, so an ellipsis follows its words.

## 2.0.1

- **A toast covers no part kept clear.** A `RawToasterKeepClear` part that reaches neither edge and stands on no
  band (a page's foot that follows a short body, a key floating over a bar) still keeps no band: the toasts keep their
  place at the edge. Where that place would cover the part, they now stand over it (along the top, under it), the
  toaster's padding apart. A centred stack keeps its place.
- **`RawTypeface.apply` on a packaged style.** A style that names a package (a look's packaged face) takes the face's
  own family once: the old package's prefix no longer wraps the new family (`packages/look/packages/brand/Face`) or the
  face's fallbacks. The platform's face returns the style as it was.

## 2.0.0

ui_core 2.0 lets an app make every look its own. A look's laws move into its defaults, presets and docs, and nothing
in ui_core holds an app's styling to them: every radius, corner, stroke, depth and colour given is drawn as given. Parts
take Flutter's own types where one fits (a `Widget` for an icon or a label, an `OutlinedBorder`, a
`BorderRadiusGeometry`, a `MouseCursor`, a `List<BoxShadow>`, a duration and curve or Flutter's `AnimationStyle`),
and a look's theme gains the shared pieces it needs: a glyph set, typefaces with their cap heights, extensions for an
app's own tokens, and a motion setting with an off switch. Untouched, every part draws exactly as in 1.0.1.

### Moving from 1.x

Each break, and what to write instead. `dart fix --apply` makes the ones marked "dart fix" (`lib/fix_data.yaml`).

- **`RawShapeLimits` is `RawShapeRanges`, and nothing applies it.** `clamp`, `clampCorners`, `nearestStyle`,
  `nearestStep`, `cornerFreedom`, `cornerSteps` and `debugDescribeClamps` are removed. Use the scheme as given;
  keep the ranges for docs and tests: `ranges.describe(scheme)` lists what lies outside, `contains` asks, and `fit`
  moves a scheme in for an editor's reset. `dart fix` renames the class.
- **`RawCornerFreedom` is removed.** Drop it: a part draws every corner its style gives. A look that keeps its
  corners symmetric says so in its docs and presets (`RawCorners.vertical`, `RawCorners.horizontal`).
- **`RawStyle` has twelve more slots.** A subclass that overrides `copyWith`, `merge` or `==` adds them (no
  published look subclasses it).
- **`RawPalette.readableTone` and `RawPalette.accentFill` take `ratio` with no default.** Pass the ratio you
  chose (`ratio: 4.5` is what 1.x used). ui_core holds no contrast number of its own.
- **`RawTab.icon`, `RawNavigationDestination.icon` and `selectedIcon` are widgets.** Wrap the `IconData` in
  `Icon(...)`; a `destinationBuilder` that drew a glyph by its code point draws the widget, in an `IconTheme` of its
  own (`IconTheme.merge(data: IconThemeData(color: ...), child: destination.icon)`). A look without an icon font gives
  its glyphs as widgets, or by role through `RawGlyphs`.
- **`RenderCapCenter` takes its factor by name, and the factor may be null.** Write
  `RenderCapCenter(capHeightFactor: f)`; `RawCapCenter.capHeightFactor` and `RenderCapCenter.capHeightFactor`
  are `double?` (null: the platform face's). A check that read the factor reads
  `RenderCapCenter.effectiveCapHeightFactor`, the one the label is centred by. (`dart fix` cannot move a positional
  argument to a name.)
- **A label centres by its own family first.** `RawCapCenter` looks the label's family up in the
  `RawTypefaceScope` above, then in `RawCapCenter.knownCapHeights`, and only then takes the factor it was given.
  A label in a family neither lists draws exactly as in 1.x. A look that gave a listed family another number puts
  that face in its scope: `RawTypefaceScope(typefaces: [RawTypeface(family: 'Inter', capHeight: f)], ...)`.
- **`RawDensity.height` and `RawDensity.padding` hold no floor of their own.** `least` is 0 (it was 16 for a
  height and 4 for padding). Pass `least: 16` (or your floor) where you relied on it.
- **`RawMotionPolicy` takes a mode.** `RawMotionPolicy(reduceMotion: true)` is
  `RawMotionPolicy(mode: RawMotionMode.reduced)`; the `reduceMotion` getter stays (true when reduced or off), and
  `RawMotionPolicy.of` reads `RawMotionScope.of`. `dart fix` writes
  `mode: x ? RawMotionMode.reduced : RawMotionMode.full` for `reduceMotion: x`.
- **`RawCarousel.duration` is `motion`.** `duration: d` is
  `motion: RawMotion.timed(duration: d, curve: Curves.easeInOutCubic)` (the curve 1.x turned on); a spring or
  `RawMotion.none` works too. `dart fix` makes the change.
- **`RawAdaptiveShell.branches(transitionDuration:)` is `transitionMotion:`.** `transitionDuration: d` is
  `transitionMotion: RawMotion.timed(duration: d, curve: Curves.linear)` (the controllers 1.x ran were linear; the
  builder curves them), and `Duration.zero` is `RawMotion.none`. `dart fix` makes the change.
- **`RawInputDecorator.invalid` and `RawInputDecoratorDetails.invalid` are `isError`**, as on `RawButton`,
  `RawInputGroup` and `RawOtpField`. `dart fix` renames the arguments and the reads.
- **`RawSwipeAction.destructive` is `isDestructiveAction`**, as on `RawDialogAction` and `RawMenuEntry`.
  `dart fix` renames it.
- **`RawSegmentedButton.selectFollowsFocus` is removed.** It changed nothing: a one-choice group chooses as the
  arrows move, as a radio group does, and a group of many never does. `dart fix` drops the argument.
- **`RawToaster.tick` is removed.** A toast's time is counted in tenths of a second. `dart fix` drops the
  argument.
- **`RawAlertDialog.actionWidgets` is removed.** Give `RawDialogAction`s with a `labelWidget` (each keeps the
  dialog's focus order, safe action and screen reader label), or draw the whole bar with `actionsBuilder`.
- **`dart fix` carries 2.0's changes only.** The renames of 0.4.0 to 0.9.0, kept through 1.x, are gone: move a
  0.x app to 1.x's names with ui_core 1.x first.

### Added

- **`RawStyle` 2.0**: `iconColor`, `borderRadius` (in the look's corner style; `shape` wins over it, it wins over
  `corners`), `maximumSize`, `fixedSize`, `alignment`, `mouseCursor`, `depth` (a look's own relief per state),
  `shadows` (raw, winning over `depth`), `tapTargetSize` (`Size.zero` hugs the face), `backgroundBuilder` and
  `foregroundBuilder`, each layered, merged, lerped, compared, read by `RawStyleOf` and frozen like the rest.
- **`RawStyle.from`**: one colour in, the state tones out, as `ButtonStyle.styleFrom`; **`RawStateTones`** gives
  them: `.layer()` (Material's state layer), `.tone()` (HCT steps in the face), or a look's own subclass.
- **`RawCornerBorder.maybeFrom`** (public): Flutter's rounded, superellipse, bevelled and stadium borders as corner
  borders, so a look insets an app's border concentrically. **`RawCorners.vertical`** and
  **`RawCorners.horizontal`** pair corners. **`rawShadowExtent`** gives how far shadows reach past a box, side by
  side, so a look keeps room for the shadows it draws.
- **`RawPalette.mostReadable`**: the ink of a few that reads best on the grounds given, with no number.
- **`RawGlyph` and `RawGlyphs`**: glyphs by role. Thirty shared roles (back, close, the chevrons, check, search,
  the sort marks, info to error; `RawGlyph.values`), open to a look's own (`RawGlyph('appliance.lamp')`).
  `RawGlyphs` draws a role from a builder or an icon font (`RawGlyphs.icons`) in the `IconTheme`'s size and colour,
  left out of semantics, a directional role mirrored right to left; `merge` puts an app's roles over a look's. A
  role is built where it is placed, as an `Icon` is, so an `IconTheme.merge` round the call reaches it.
- **Widgets beside the words**: `labelWidget` on `RawTab`, `RawNavigationDestination`, `RawDialogAction`,
  `RawSplitAction`, `RawSplitButton` (handed to the main half as `RawSplitButtonDetails.labelWidget`),
  `RawMenuEntry`, `RawCommand`, `RawDataColumn` and `RawSwipeAction`; `leading` on `RawMenuEntry`, `RawCommand`,
  `RawSplitAction` and `RawSwipeAction`; `RawAlertDialog.titleWidget`; `RawToast.titleWidget`, `messageWidget` and
  `actionWidget`. The `String` stays what a screen reader, type-ahead and search read; a dialog's default action
  builder paints `labelWidget` when given.
- **`mouseCursor`** on the parts that take presses and had a fixed cursor: `RawTabBar`, `RawTabGroupTab`,
  `RawSegmentedButton`, `RawCalendarDatePicker`, `RawDataTable`, `RawTree`, `RawMenuBar`, `RawContextMenu`,
  `RawCommandPalette`, `RawSwipeActions`, `RawSplitButton`, `RawReorderableList` (its handles, through
  `RawReorderItemDetails.mouseCursor`), `RawCarousel`, `RawNumberField` (its step buttons), `RawOtpField`,
  `RawDateField`, `RawTimeField`, `RawPicker`, `RawRangeSlider`, `RawBottomSheetDragHandle` and
  `RawAdaptiveShell` (its destinations). A `WidgetStateMouseCursor` resolves per state; null keeps 1.x's cursor.
- **`RawTypeface`**: a family, the package that bundles it, its fallbacks and its cap height;
  `fontFamily` names it as a `TextStyle` does, `apply(style)` sets it on a style, `RawTypeface.fromAsset`
  reads the cap height from the font file, `lerp` steps at half way.
- **`RawTypefaceScope`** holds the faces in use below it (a look's theme puts its own there);
  `RawTypefaceScope.merge` adds an app's over them and `capHeightOf` reads one. Every `RawCapCenter` below
  centres a label by its face's cap height, so an app's own font centres by its own capitals.
- **`RawCapCenter.knownCapHeights`**: the cap heights of the platforms' faces and the Google Fonts
  families in `RawCapCenter`'s doc tables (each its capitals' height), and `capHeightFactor` is optional.
- **`RawLabel`**, what a look wraps each label slot in: a `Text` or `RichText` is cap-centred, any
  other widget (an app's `labelWidget`) is laid out as given.
- **`RawThemeExtension` and `RawThemeExtensions`**: a look's or an app's own tokens on a look's theme, found
  by type (`get<T>()`), merged and lerped as `ThemeData.extensions` are, without Material.
- `RawTapTargets.lerp` and `RawSpacing.lerp`, for a theme that lerps.
- **`RawMotion`**, a motion token: `RawMotion.spring` (ζ, k), `RawMotion.timed` (a duration on a curve, as
  `AnimationStyle` holds them), `RawMotion.none`, `RawMotion.fromAnimationStyle`; `drive(controller, target)` runs
  one under a mode, `lerp` blends like with like, and `durationOf` and `curveOf` give the time and curve a part that
  animates by time runs it on (a spring: its settling time and its own path). `RawSpringMotion`, `RawTimedMotion`
  (`style` gives an `AnimationStyle`) and `RawNoMotion` are its cases.
- **`RawMotionScope` and `RawMotionMode`** (`full`, `reduced`, `off`): an app's switch for every part's
  motion, the reader's Reduce Motion still honoured (the stricter wins). With motion off, every spring and timing
  lands at once.
- `RawStyle.motion`: a part's own motion token, for every state, layered, merged, lerped and read by
  `RawStyleOf` like the other slots.
- **`RawStyleSlot<T>` and `RawStyle.slots`**: a look's own slot (a relief, a shadow fill) on any part's style,
  kept through `copyWith`, `merge`, `layered` and `freeze`, blended by its key's `lerp`, read with
  `RawStyleOf.slot`. No look subclasses `RawStyle` for it.
- **`RawGlyphs.text`**: glyphs drawn as characters at the icon size and colour (a terminal's `>`); a directional
  role is laid out left to right and mirrored once.
- **`RawCornerStyles` and `RawCornerBorder.styles`**: a style per corner (a chamfer and a notch on one part),
  start and end mirrored right to left, lerped corner by corner. A border with no `styles` draws as in 1.x.
- **`RawDashedBorder`**: any `OutlinedBorder`'s side drawn in dashes, where the solid side would draw; it fills,
  clips and lays out as its border, and lerps from a solid border with its gaps opening.
- **`RawLitEdge`**: a highlight and a shade along any `ShapeBorder`'s edge, lit from a directional side (top start
  by default), inside or outside the outline, meeting in a hard line or blended over a `spread`.
- **`RawPattern`, `RawPatternKind` and `RawPatternDecoration`**: lines, a crosshatch or dots over any path, on a
  grid from its corner; the decoration fills a shape, patterns it, and draws its side.

### Changed

- `RawDensity` takes any number of steps (the -4 to 4 assert is gone); a height or padding never goes under the
  `least` its caller passes.
- `rawReduceMotionOf` is also true under an app's `RawMotionScope` of `reduced` or `off`, so every part that
  holds still under Reduce Motion holds still there too. Without a scope it reads as in 1.x.

## 1.0.1

- **Fixed: one scrollbar in a scroll area.** On desktop, `RawScrollArea` turns off the app's own scrollbar (Material's,
  Cupertino's or a `WidgetsApp`'s), which showed over the look's, for its scroll view; one nested in the area keeps it.
- Docs: the README says which two parts take a duration (`RawCarousel.duration`, `RawAdaptiveShell.branches`'
  `transitionDuration`), lists `RawStyle`'s eleven slots with `corners`, builds a lined-up text entry on
  `EditableText` (Material's `TextField` is a note for looks drawn with material_ui), leads its page transitions with
  `RawPage` under a `WidgetsApp`, and says no check in ui_core_test reads `RawKeylineRegion`. host.dart's library doc
  says who it is for, and `NavTab`, `ShellAction` and `MediaSlotImage` are documented without the words of the tool
  they came from. `RawAlertDialog.actionWidgets` says what happens when `actions` is given too. `RawTextEntryBox`'s
  example is an `EditableText`; `ShellInsets`, `RawInventoryGallery`, `RawSpacingScope` and `RawTapTargetScope` have
  examples. The app shell recipe names the file it imports. The pubspec description no
  longer counts the controls.

## 1.0.0

The first stable release. The API is 0.9.0's, with no removal, rename or signature change, and from here it follows
semantic versioning: a breaking change waits for 2.0.0. Two additions and two fixes come with it.

- **Docs for a design of your own.** The README starts a new app without Material (`flutter create --empty`, a
  `WidgetsApp` host with ui_core's localizations) and builds a first screen on it (a theme of its own as an
  `InheritedWidget`, a `RawButton` face, a `RawPageRoute`). The new Recipes page (`doc/recipes.md`, a dartdoc
  category) builds a text field, a date field, a switch row, a slider, a segmented choice, a list row, a dialog and an
  app shell, and says which part of each paints, takes taps, sets the cursor and carries what a screen reader hears.
  Every sample in the README and the recipes shows its imports and compiles under the package's tests
  (`test/readme_samples_test.dart`). The README and the library doc link the ui_core_design_system skill, for building
  your own design on ui_core with an AI coding agent.
- **Added `RawCapCenter.capHeightFactorOf(ByteData font)`**, which reads a font file's cap height over its em (the
  OS/2 table's `sCapHeight` over the head table's `unitsPerEm`), null where the file does not say.
  `RawCapCenter.capHeightFactor` lists the factors measured from each platform's system face and 36 common Google Fonts
  families.
- **Fixed: a field's label shows the cursor its control shows.** A tap on a `RawInputDecorator`'s label focuses its
  control, but a pointer over the label showed the basic arrow. It shows the text cursor over a text entry's label, as
  Material's `TextField` does over its label, and the click cursor over any other control's.
- **Fixed: a date or time field shows the text cursor.** `RawDateField` and `RawTimeField` showed the basic arrow over
  their segments. They show the text cursor while they take input, as Material's date field (a text field) does; off,
  they defer to what is under them.
- Docs: `RawNavigationDestination.icon` and the README say how a design with no icon font names its glyphs (const code
  points of its own with no `fontFamily`, drawn by its `destinationBuilder`). `RawInput.pointer` and
  `RawTapTargetPadding` say the pointer's floor of 24 is a target, not a face's height. `RawSegmentedButton.layoutBuilder`
  says what constraints its items are given. A test holds that an empty `RawCalendarDatePicker` marks no day chosen.
- The README's versioning section says what 1.0.0 promises.

## 0.9.0

The release that fixes the API for 1.0.0: every breaking change 1.0 needed lands here, and 1.0.0 keeps the last 0.9.x's
API. `host.dart` and `inventory.dart` are now under semantic versioning with the main library.

- **Behaviours named for what they do.** `RadioGroupKeyboardFix` is `RawRadioGroupTraversal`, `RawTooltipFocusFix` is
  `RawTooltipFocusTrigger`, `TapTargetPadding` is `RawTapTargetPadding`, and `RoutePresentation` and
  `RoutePresentationScope` are `RawRoutePresentation` and `RawRoutePresentationScope`. The two that worked round
  Flutter bugs stay when Flutter's floor has the fixes; their bodies will defer to Flutter's then. Their libraries are
  `radio_group_traversal.dart` and `tooltip.dart`.
- **`host.dart` and `inventory.dart` follow semver.** host.dart no longer exports `MediaSlot` (`MediaSlotImage` stays) or
  `DisplayFormat`, whose formats were English only: write dates and numbers with `RawWidgetsLocalizations`
  (`formatMediumDate`, `formatDecimal` and the others) or `intl`.
- **`RawOtpField` names itself in the reader's language.** `semanticLabel` is a `String?`; null reads the new
  `RawWidgetsLocalizations.oneTimeCodeLabel` (30 languages), an empty string gives the field no name of its own.
- **`RawChartTable` has no blank header.** `xHeader` is required; a slices table's `valueHeader` and `shareHeader` are
  `String?`, null reading the new `chartValueHeader` and `chartShareHeader` words.
- **Builders that can grow.** `RawSplitButton.buttonBuilder` takes `(context, RawSplitButtonDetails details)`: its
  `part`, `states` and `isOpen` (`RawSplitButtonBuilder`). `RawScrollArea.frameBuilder` takes the area's states,
  `WidgetState.focused` while the keyboard is on it, for its `bool` (`RawScrollAreaFrameBuilder`).
- **`RawTreeController` opens and closes as Flutter's tree does:** `expand(node)`, `collapse(node)` and
  `toggle(node)`, for `setExpanded(node, bool)`.
- **`RawCalendarController.hovered` is read-only**: the picker sets it from the pointer and the keyboard.
- **`RawForm.onSubmit` is `onSubmitted`**, as Flutter names events. **`RawFocusShown.focused` is `onFocusChange`**, and
  `RawFocusShown` has a library of its own (`focus_shown.dart`), out of `internal/`.
- **Render objects only ui_core builds are private:** `RenderChipGroup`, `ChipGroupParentData` and
  `RenderSemanticsProxy`. `RenderCapCenter` and `RenderTapTargetPadding` stay public.
- `RawColorController` reads back `hue`, `saturation`, `brightness` and `alpha`. `SwipeBackPageTransitionsBuilder`
  is `@immutable`. `RawShapeLimits.debugDescribeClamps` says its words are not API.
- Docs: every `[reference]` in the docs resolves (`comment_references` is on); the examples name no look of this
  family; README: the naming and value conventions, and the versioning policy below.

### Versioning from 0.9.0

All three libraries follow semantic versioning together. Until 1.0.0 a minor release may break, and says how to move
below. From 1.0.0 a breaking change waits for the next major: a name renamed in a minor keeps its old name, deprecated,
until then (0.4.0's rule, "one minor version", ends here). A patch never changes the API. Raising the Flutter floor is
a minor release, never a patch.

### Moving from 0.8

1. Raise the constraint to `ui_core: ^0.9.0` and run `dart fix --apply`. It renames the five classes above,
   `RawForm(onSubmit:)` and `RawFocusShown.focused`, in every file that imports `ui_core.dart` or `host.dart`, or a
   published look's `_ui`, `_parts` or `_host` library. dart fix leaves alone a name in a `show` or `hide` list,
   in a `const` creation (`const RadioGroupKeyboardFix(…)`) or in an `is` test, a parameter passed through a typedef
   of `RawForm`, Dart in Markdown (a README's blocks), and a file that reaches ui_core another way: rename those by
   hand, where `dart analyze` names each. It leaves comments too, `///` examples among them: search for the old
   names, since only a test that compiles the examples will name those.
   Inside a split-button or scroll-area builder it may write `onFocusChange` for the builder's own `focused` value;
   the builder edit below replaces that line. The longer names can wrap a one-line `if` that a lint then wants
   braced.
2. By hand, as `dart analyze` points at them:
   - `buttonBuilder: (context, part, states, open) => …` becomes `buttonBuilder: (context, details) => …`, reading
     `details.part`, `details.states` and `details.isOpen`.
   - `frameBuilder: (context, focused, area) => …` becomes `frameBuilder: (context, states, area) => …`, with
     `states.contains(WidgetState.focused)` for `focused`.
   - `controller.setExpanded(node, true)` becomes `controller.expand(node)`; `false`, `controller.collapse(node)`.
   - `RawChartTable(…)` names its first column: `xHeader: 'Month'`. A slices table may drop `valueHeader` and
     `shareHeader` for the localized words.
   - `DisplayFormat` from `host.dart`: format with `RawWidgetsLocalizations.of(context)` (`formatMediumDate`,
     `formatDecimal`, `formatPercent`…), or keep the English formats in your own code.
   - A test that set `RawCalendarController.hovered` moves a mouse over the day instead.
   - `RawOtpField(semanticLabel: null)` used to mean no name; pass `''` for that now.

## 0.8.9

- **Toasts step aside under a modal route.** `RawToaster` paints above the navigator, so a dialog's barrier never covered a toast: it stayed bright, tappable, focusable and heard under a dialog, a sheet or a menu that blocks, beside the modal's question. While a route that is not opaque holds the focus (on the app's navigator or a destination's), the toasts fade out and take no pointer, focus or screen reader, and their time waits (`paused` is true). They come back with the time they had left when it closes; a toast raised meanwhile waits for it, and an Undo keeps its action. A popover that does not block, a page pushed over the page, and the toaster's own route leave them as they are. Reduced motion switches at once.
- README: toasts under a modal route.

## 0.8.8

- **A sheet covers a page's foot and stands on the shell's bar only.** 0.8.7 lifted a bottom sheet over every part kept clear for toasts, so a look's form footer (Gloss's, Keycap's Save) stopped a phone date sheet above it and it looked cut off. Only `RawAdaptiveShell`'s navigation bar lifts a sheet now; a page's footer on the bar, or at the screen's foot on a pushed page with the bar gone, at every width, is covered. Toasts keep clear of both as before. `RawSideSheetRoute` follows the same line.
- **A popover keeps clear of the shell's navigation only.** A date field's calendar on a desk opened upward over the form with room below, turned by a page's footer kept clear for toasts; it now opens below, over the foot, where it fits.
- **A toast never stays for good after a focused key leaves.** A focused action removed from the tree (Undo replaced) left `RawToaster` paused on focus, so under the web's semantics every later toast stacked and stayed. The toaster now reads each toast's focus from the focus manager; a toast without an action leaves after its time, as its doc says.
- **`RawSwipeActions` cuts a slid row at its start and end**, so its words leave no scrap beside the row; at rest nothing is cut, and a shadow still reaches above and below.
- **A press on `RawValueHandle` takes the focus**, unshown, and so does a look's track press that sets `dragging`; `RawRangeSlider`'s track press focuses the thumb it moves. The arrows after a press move that slider, not the control focused before.
- README: sheets on the bar only; a slider's press takes the focus.

## 0.8.7

- **A sheet stands on the shell's bar.** A bottom sheet (`RawBottomSheetRoute`) opened on the app's root navigator over `RawAdaptiveShell.branches` ends at the top of the bar, and of a page's footer kept clear on it (`RawToasterKeepClear`), where a `RawToaster` above the navigator knows them. Since 0.8.6 keeps the bar under a popup, a floating sheet laid out to the screen's foot ended a few pixels over the bar with its labels showing under the card. The bar takes the bottom inset under the sheet; the barrier still covers it, so a tap there closes the sheet. A keyboard taller than the bar still lifts the sheet; a key floating with `edge: RawKeepClearEdge.bottom`, and a part kept clear inside the sheet, do not. `RawSideSheetRoute` runs down to the same line. Every look's sheet built on these routes gets it; a sheet on a destination's own navigator stands above the bar as before, and with no toaster a sheet stands on the screen's foot as before. A full-screen sheet (`RawSheetRoute`) and a dialog still cover the whole screen, the bar too.
- A popover open on a destination's page (a date field's calendar) holds Back but leaves the shell's bar, as 0.8.6's rule for popups gives it; 0.8.5 took the bar away while the popover was open. A test now holds it.
- README: sheets on the shell's bar, beside the toasts that keep clear of it.

## 0.8.6

- **Dates follow the app's locale, as Material's do.** English writes the month first, as American English and `DefaultMaterialLocalizations` do: `formatMediumDate` gives "Mar 3, 2025", `formatFullDate` "Monday, March 3, 2025", a date field's order M/d/y. `DefaultRawWidgetsLocalizations` (no delegate) and the delegate's English now agree; before, English wrote the day first ("3 Mar 2025") while its field typed M/d/y. **A look test that pins a day-first English date changes with it.**
- **The English of a region Material speaks** (`en_AU`, `en_CA`, `en_GB`, `en_IE`, `en_IN`, `en_NZ`, `en_SG`, `en_ZA`) keeps English's words with its own dates, times, numbers and first day of the week, from Flutter's own data: British English "3 Mar 2025", dd/MM/y, Monday first, a 24-hour clock. An app lists the region in its `supportedLocales`, since Flutter resolves the device's locale to a listed one only. `supportedLocales` still lists the 30 languages.
- One documented way to write dates of an app's own: extend `DefaultRawWidgetsLocalizations`, override `formatMediumDate` and `dateFieldPattern` together, and list the delegate first. The README shows it.
- **A popup leaves the shell's bar.** `RawAdaptiveShell.branches` takes the bar away (`hideBarOnPush`) only for a page route that covers the one under it. A dialog, a menu, a select's list, a date picker or a bottom sheet opened on a destination's navigator counted as a pushed page, so the bar and the page's footer sprang away under it. Back still closes a popup first.
- **A toast that rises under a resting pointer runs its time.** `RawToaster` pauses on a pointer moved over the stack, as Radix's toast viewport does; a toast rising under the pointer resting on the key just pressed paused until the pointer moved, so a toast raised by a click never left. Under `accessibleNavigation` (which the web turns on with its semantics) a toast without an action leaves after its time, as Material's does; one with an action stays until dismissed.
- `RawValueHandle` documents `semanticFormatterCallback`, which `RawRangeSlider` takes too: a screen reader hears a whole percentage of the range by default, as Material's `Slider` says it, or the callback's words ("12 books") for the value and the values Increase and Decrease reach.
- `RawFocusVisible.shown` documents its rule: a screen reader's tap (the web's semantics turn a click on a control into one) is no pointer press, and leaves focus shown where it lands, as Material's highlight mode does; a pointer's own press hides it.
- README: toasts across a shell's destinations (one `RawToaster` above the app's navigator; an app's footer in `RawToasterKeepClear`), the popup rule beside `hideBarOnPush`, a slider's spoken value, dates by locale with the override, and an optional date a picker clears (`DateTime?`, `controller.clear()`, `onChanged(null)`).

## 0.8.5

- **A part's own corners: `RawCorners`, a step per corner.** It is directional (top start, top end, bottom start, bottom end), so the corners mirror in a right-to-left app. A corner left null keeps the part's own (`over`). `RawCorners.only` squares the corners it does not name, as `BorderRadius.only` does, and `RawCorners.all` gives every corner one step. The steps are the look's, not lengths, so an app's two diagonal cuts, or a top start cut alone, follow the theme's scale, its "rounder" and its lerps.
- **`RawStyle.corners`**, a slot beside `shape` that resolves per state, so a part takes it from its `style:` or its component theme. `shape` keeps taking any border as given, outside the look's limits, as Material's `ButtonStyle.shape` does, and it wins over `corners`. `RawStyle.lerp` switches `corners` halfway; a part whose design moves its shapes morphs the border they resolve to. `RawStyleOf.corners` reads the slot, and `freeze` keeps it.
- **`RawCornerScale.borderOf`**: a border whose corners each take their own step, in the scale's one style. A single corner can be `full` (half the shorter side, at most `fullMaxRadius`), as in a pill cut square at one end. Corners that would overlap shrink together. Where every corner takes one step, `borderOf` gives the same border as `border`. A round border with corners of their own still draws as an `RRect`. `RawCornerBorder` lerps each corner's radius and fullness, so a `ShapeBorderTween` between two sets of corners, or from none, moves every frame. A corner growing from square grows from its point (a stair by whole steps, as its doc says). `inset` and `outset` keep a square corner square and a full corner full.
- **`RawShapeLimits.clampCorners`**: the corners a part draws, an app's over the part's own, as far as the look allows. `cornerFreedom` sets how far:
  - `fixed` (the default) ignores an override;
  - `uniform` takes an override that leaves all four corners one step over the part's own (every corner given, or a partial one that leaves the four equal), and ignores one that leaves them differing;
  - `perCorner` takes each corner.

  `cornerSteps` sends a step the look does not allow to the nearest one (`nearestStep`, the larger on a tie). The steps resolve through the look's held scale, so every corner lies in its step's band. In debug, an ignored override or a moved step is printed once per look.
- README: "A part's own corners", with an app's two diagonal cuts and a look's card reading them.

## 0.8.4

- **Shapes a look can open: `RawShapeScheme`**, its corners (`RawCornerScale`), its `stroke` and its `depth`, for a look that opens them to an app as Material 3 opens its shape scale. A corner scale has Material 3's five steps plus none and full (`RawCorner`), Material 3's numbers by default, and one `RawCornerStyle` for every corner: round, continuous, bevel, notch, step or concave. `scaled` makes every step rounder or squarer in one value. A null stroke or depth is not opened: the look draws its own constant. A scheme lerps in a theme's lerp; a value opened on one side only switches halfway.
- **`RawCornerBorder`, the `ShapeBorder` each style draws.** A round corner at rest draws and clips as an `RRect`, Flutter's fast path; the other styles draw a path made once per size and text direction. A `ShapeBorderTween` between any two styles, or from or to Flutter's `RoundedRectangleBorder`, `RoundedSuperellipseBorder`, `BeveledRectangleBorder` and `StadiumBorder`, morphs the corner frame by frame, where Flutter's borders of two kinds switch halfway. Ink splashes and `ShapeBorderClipper` follow every style. A stair's steps fall on whole logical pixels, two to four by its size. `inset` gives the face inside a frame with concentric corners: a round corner less the inset (elliptical where insets differ), a chamfer at its own distance, a notch and a stair at their own size, a scoop meeting the sides where its parallel does. A corner of 0 stays 0 inside and out; `floor` gives a look's least. `outset` gives a focus ring's outline. A stroke draws on its centre line by the side's alignment.
- **`RawShapeLimits` and `RawBand`: the bands a look holds a scheme to.** These are the styles the look allows (the nearest stands in for one it does not: round and continuous are kin, as are bevel, notch and step) and a band per step, for the stroke and for the depth. `clamp` holds any scheme in debug and release alike, and drops a stroke or depth the look does not open. In debug, it prints what it held once per look, value and band end (a slider dragged past a band prints one line). `debugDescribeClamps` lists the same changes.
- README: "Shapes a look can open", with a look's theme data holding a scheme to its limits.

## 0.8.3

- **A part shows its focus on Tab after a mouse has moved over the app, on a touch platform.** Before any input, Flutter's highlight mode on Android or iOS is touch, and turns traditional as a mouse or a trackpad connects without telling its listeners, so a `FocusableActionDetector` built before that never offers its focus highlight. A mouse that moved (no press) and then a Tab left `RawButton`, every part built on it (tabs, segmented buttons, menu bar items, split buttons, tree and table rows), `RawValueHandle`, `RawRangeSlider`, `RawColorArea`, `RawColorSlider` and `RawPicker` with no focus ring. They take the focus itself and decide by the live mode, as `RawFocusShown` reads it, and `RawColorArea` shows a mouse's hover by the pointer itself, as `RawButton` does.
- `RawFocusShown` takes the detector's `onFocusChange` (its doc example and the README say so): fed `onShowFocusHighlight`, a look's own pressable misses the case above.
- `RawAdaptiveShell.branches` takes a look's `transitionBuilder` (`RawBranchTransitionBuilder`, handed each branch's coming in and going out, as a page route's transition is) and `transitionDuration`, for a look whose design moves between destinations. Without one it switches at once, as before and as Material's `NavigationBar` over an `IndexedStack` does. With one, both branches are painted only while it runs; the one going out takes no pointer, focus or screen reader, and its tickers stop once it is hidden; each keeps its state; a change of destination in the middle carries on from the frame on screen; reduced motion, or a zero duration, switches at once.
- `RawAdaptiveShell.branches` moves focus that was in the branch going out to the one coming in (back where it was in it), where it was left in a branch that could no longer hold it. Focus on a destination stays there, also when a branch shows for the first time: its first page no longer takes the focus off the navigation.

## 0.8.2

- **`RawAdaptiveShell.branches`: Tab reaches the navigation from a page with nothing to focus on it.** Each branch's navigator focuses its page's scope, as a route does when pushed. A scope holding nothing to focus is its own first focus, so Tab, Shift+Tab, Enter and Space did nothing: in every mode, a shell whose pages show words alone (or a page pushed in a branch that does) kept the keyboard off its destinations. Traversal now moves on from such a page to the navigation, as from a page that holds a field, and the page is no stop on the way round. Shift+Tab from the navigation goes back to what a page holds, and Enter or Space chooses a destination, as with a `Scaffold`'s `NavigationBar` or `NavigationRail`.

## 0.8.1

- `RawButton.mergeSemantics` (true by default, as before): false keeps the press's node a container that merges nothing into it, as an `InkWell`'s is. The face's words still name it, and a control inside keeps a node of its own that a screen reader reaches apart: a row's share or "more" button in the row's own press, which 0.8.0 merged into the row's node (`Dune / Share Dune`) with no way out.
- `RawFocusShown`'s doc example compiles as written: a look's own pressable and its state, with the `_ring` it paints declared. A look's package check compiles each of ui_core's doc examples on its own, and 0.8.0's leaned on a field it left out, so every look's check failed on it. A test now compiles every doc example as that check does.

## 0.8.0

- **`RawAdaptiveShell` keeps its navigation in the semantics tree under a pushed page.** The body is a semantics node of its own, so a page pushed in it (a branch's, or a navigator of the app's) covers the pages under it and no longer drops a rail or a sidebar from what a screen reader reaches.
- `RawNavigationMode.top`: the destinations in a row in a header across the top, the body below it, with a bar's keys and a tab bar's meaning. **Breaking:** a `switch` over `RawNavigationMode` takes the new case.
- `RawAdaptiveShell.modeForWidth` picks the mode for the shell's width, for a look's own widths or its header; `RawNavigationMode.fromWidth` takes `rail` and `sidebar` thresholds (600 and 1200 by default).
- `RawAdaptiveShell.branches` steps the bar away while the selected branch has a page over its root, and brings it back as the page pops (`hideBarOnPush`, on by default; off keeps the bar under pushed pages, as Cupertino's tab scaffold does). `RawNavigationDetails.pushed` says so. A rail, a sidebar or a header stays beside the page.
- `RawToasterKeepClear.edge` (`RawKeepClearEdge`) keeps toasts off one edge whatever the part reaches. The shell keeps toasts beside its rail or sidebar, so they centre on the page at a desk, and below its header.
- A part kept clear stays kept after a page pushed over it pops, while its page moves in a transition (it reads where it stands as its route moves, and again as a toast shows).
- A popover, a menu or a select's list prefers the side of its anchor where it stays clear of the parts kept clear along the top and the bottom (a tab bar, a page's foot): a calendar under a date field near a phone's tab bar opens above the field when it fits there.
- **Removed** the names deprecated in 0.7.2: `DesignLocalizations` (renamed `RawWidgetsLocalizations` in 0.4.0) and the `Design*` names 0.6.0 renamed `Raw*`, the inventory's among them. `dart fix --apply` still renames each one in code that uses it.
- `RawSwipeActions` offers its actions on the row's own semantics node and no longer merges the row: a trailing control in the row (a "more" button, a switch) keeps its own node. A row with no node of its own takes its words into the swipe row's node, with the actions; a row that is a `RawButton` takes the actions on its node; a look's row whose own `Semantics(container: true)` makes its node puts `RawSwipeActionsSemantics` inside it, round the row's content.
- `RawFocusShown` is public: a look's own pressable on a bare `FocusableActionDetector` gives it the detector's `onShowFocusHighlight` and shows its focus as `RawButton` does, as a browser's `:focus-visible` decides (shown after a key, hidden after a press or a click that reaches the app as a semantics action, until the next key), not as Flutter's highlight mode, which a mouse leaves traditional: on the web a row a click focused, or a click-opened menu gave the focus back to, no longer keeps its ring.
- `RawNamedPalette`: a palette a look offers by name, with the `id` an app stores, the `label` a picker shows and a few swatches by day and by night.
- `RawWidgetsLocalizations.formatMediumDate`: a day with its month short and its year, in the locale's order ("3 Mar 2025" in ui_core's English, "3. März 2025" in German, "2025年3月3日" in Japanese), in all 30 languages: one format for a date field's value and a list's dates, beside `formatFullDate`, which a screen reader says. **Breaking** for a class that implements `RawWidgetsLocalizations` without extending `DefaultRawWidgetsLocalizations`: it implements the new method.
- The README's "A look's forms": one column of fields at the column's width, a measure and one gap, the field's rhythm in its `RawInputDecorator`, validation through `RawForm` and `RawFormField`, and one date format.

## 0.7.2

- `RawPickerWords` gives a date or a time picker's title in the app's language, under Material's names: `RawWidgetsLocalizations.of(context).datePickerHelpText` ("Select date") and `timePickerDialHelpText` ("Select time"), in Material's words for the 30 languages ui_core speaks. `DefaultRawWidgetsLocalizations` holds them, so an app or a look words them its own way, or in a language ui_core does not speak, by overriding them in its subclass. It is an extension, so a class that implements `RawWidgetsLocalizations` keeps compiling; a later minor makes them members, and reading them stays the same.
- Deprecated, going in 0.8.0: the `Design*` names renamed `Raw*` in 0.6.0 and `DesignLocalizations` (renamed `RawWidgetsLocalizations` in 0.4.0). Each deprecation now names its replacement and the version it goes in; `dart fix --apply` moves the code.
- Documentation: the README has an install line and a link to the component docs, its testing section names the checks ui_core_test has, and the API docs no longer name checks it does not ship. `behaviourContract`'s tap-target line says 40 by 40, the floor it checks.

## 0.7.1

- `RawPalette` holds the palette maths a look's own colour API stands on, in Material's HCT colour space (hue, chroma and tone, as `ColorScheme.fromSeed` reckons them), so a look keeps its own words for its colours (its `from`) and takes the numbers from here. `RawPalette.contrastRatio` gives WCAG 2's ratio, a translucent colour read laid over its ground. `RawPalette.readableTone` gives a colour, or the tone of its hue and chroma nearest it that reads at a ratio (4.5 by default) on every ground it is painted on (a page, a panel, a selected row); its hue stays where HSL's lightness would drift it. `RawPalette.accentFill` gives a filled control's colour and its label's ink for a named accent, by `RawAccentRule`: `scheme` (the default), which pairs them as Material pairs a primary and its on-primary (light words by day on the fill darkened as far as they need, dark words by night on the fill lightened as far as they need; `fromSeed` puts every primary at one tone instead), or `named`, which keeps the named colour as the fill whenever a light or a dark ink reads on it (a gold stays gold, with dark words).
- `RawNeutralTones` gives the tones of a tinted ground in a named neutral's hue: its own chroma at the light end, at most `darkChroma` (6 by default, as the neutral palette of Material's tonal-spot scheme holds) at the dark end, so a cream page stays cream by day and its night grounds are a warm charcoal, not brown. A grey neutral (white, black, #FAFAFA) gives sRGB's greys; a near-white cream (#FFFBF5) is a tint, and its night stays warm.
- `RawHct` is a colour by hue, chroma and tone, with `withTone` and `withChroma`.
- ui_core carries Material's HCT maths from material_color_utilities 0.13.0 (Apache 2.0; `THIRD_PARTY_NOTICES/`), value for value, and takes no new dependency.

## 0.7.0

- **The touch floor is 40 by 40** (was 44): `RawTapTargets`' `touch`, and with it `RawTapTargets.fallback`, `TapTargetPadding` and every part that stands at the floor. A pointer's stays 24 by 24. 40 is WCAG 2.2's 24 with room for a fingertip, under Apple's 44 and Material's 48, either of which a look still declares in its `RawTapTargetScope`. The defaults that copied the old floor move with it: `RawSegmentedButton.minimumSize`, `RawSplitButton.minimumSize`, `RawValueHandle.minimumSize`, `RawColorArea.thumbSize`, `RawColorSlider.thumbSize`, `RawRangeSlider.thumbSize` and a bottom sheet's drag handle, 40 by 40. A look that wants 44 declares it.
- `RawChipGroup` wraps chips, tags and filters onto runs as `Wrap` does, but puts `spacing` and `runSpacing` between their faces, not their tap targets: each child's `TapTargetPadding` reaches into the room between, so two faces stand the spacing apart, or the floor less a face where that is more, and their targets meet without overlapping, each still at the floor. 32 px chips 8 apart on the 40 floor stand 8 apart; in a `Wrap` they stand 16. Both axes; right to left and `VerticalDirection.up` mirror it; a child with no tap target lays out as in a `Wrap`. `RenderTapTargetPadding.faceRect` gives where its face stands, for a parent that lays out by faces.
- `RawCapCenter` centres a one-line label laid out in a box taller than its line (a `Text` in a `SizedBox(height: 32)`): it read such a box as many lines and left the words at its top. The capitals now sit on the face's middle, as a label that hugs its line does; the control's semantics box stays its face.
- `RawPageRoute` and `RawPage` move the page under them out as they come in over a Material or Cupertino page (`MaterialApp(home:)`, `MaterialPageRoute`), as they do over one of their own: those routes play their exit only for a route that hands them one (`delegatedTransition`), and these handed none, so the page under stood still. A `PageTransitionsBuilder` that hands its own keeps it; under Reduce Motion the page under stays.
- `RawNumberField` beside an input that says itself whether it is enabled (Material's `TextField`): one node, the field's name, value and steps over the input's text. Flutter keeps apart two nodes that both say it, so the field's node took no value (which Flutter 3.47 asserts against) or, with the value given round the input as 0.6 told, stood over an unnamed node of the input's. The field's node now leaves that word to the input when the two agree.
- `RawToaster`: its docs show a toaster round one pane at a desk (a list/detail's detail), as Material scopes a `ScaffoldMessenger` round a pane: the pane's toasts stand in it, centred on it and above the parts it keeps clear, and the rest of the app keeps the app's toaster. No change in behaviour.

## 0.6.1

- `RawToasterKeepClear`: a part that stands on one kept clear along the bottom (its bottom on that one's top, the two overlapping across) keeps the toasts above both, as `Scaffold` keeps a snackbar above its `persistentFooterButtons` and those above its `bottomNavigationBar`. A page's foot over a status line over a tab bar now keeps them above all three; only a part reaching the toaster's bottom edge counted, so a toast stood over the foot and its Save button. Chains of bars and feet stack, and along the top a strip hanging under a kept top bar keeps top toasts below both. A part that floats over the band with a gap, lines up with it beside it rather than on it, or would join both bands (a rail between a kept top bar and a kept status line) keeps nothing clear, as before; a part on a covered route lets go, as before.
- `RawTimeFormatting` gives a look's own time picker its figures in the app's digits, under Material's names: `RawWidgetsLocalizations.of(context).formatHour(time)`, the hour on the locale's clock (English's 3 for 15:00, Arabic's ٣; 09 on English's 24-hour `HH:mm`), and `formatMinute(time)` (07, Arabic's ٠٧). A dial's numbers, a picker's hour and minute fields and a wheel's rows read these; `n.toString().padLeft(2, '0')` stays in ASCII digits in every language. It is an extension, so a class that implements `RawWidgetsLocalizations` keeps compiling. `RawTimeField` already writes its segments (these figures) and its spoken value in the app's digits, and takes typed digits in ASCII or in the app's.

## 0.6.0

- `RawPage<T>` is a page of a look's screens in a `Navigator`'s page list (a router's page builder), as Material's `MaterialPage` is a Material app's, and `RawPageRoute<T>` is its route for `Navigator.push`, as `MaterialPageRoute` is. Each plays the look's `PageTransitionsBuilder` (`transitionsBuilder`), wrapped once in iOS's swipe back, on iOS only (a `SwipeBackPageTransitionsBuilder` given already plays as it is), and under Reduce Motion fades the page in and out in its place. A router that gives the same key a new page rebuilds the screen in place, its state kept. A full-screen dialog page (`fullscreenDialog`) does not move the page under it. An app no longer writes its own `PageRoute` with a platform switch, the swipe and the fade.
- `RawBottomSheetPage<T>` puts a `RawBottomSheetRoute` in a page list, so a sheet joins a router's pages; its pop leaves the list as the navigator's `onDidRemovePage` says. The route reads the page it holds now for `builder`, `semanticLabel` and `barrierDismissible`.
- `RoutePresentation` and `RoutePresentationScope` are exported from `package:ui_core/ui_core.dart` (they were in `host.dart` alone, which still exports them). `RoutePresentation.of` reads a full-screen dialog page and a popup (a sheet, a dialog) raised over a page as a `sheet`, whose bar closes it, as Material's `AppBar` does; it read them as `pushed`. A published `RoutePresentationScope` still wins, and a root and a pushed page read as before. `RoutePresentation.dismissLabel(context)` gives the words of the screen's back or close control in the app's language: `RawWidgetsLocalizations.backButtonTooltip` on a pushed page, `closeButtonLabel` on a sheet, none on a root.
- `RawTabGroup.maybeOf<T>(context)` gives the nearest tab group round a part, or null outside one, with its `groupValue`, `onChanged` and `orientation`, as Flutter's `RadioGroup.maybeOf` gives a radio group. The part builds again when they change.
- `RawModalRoute.closeOnEscape`, and `RawModalDialogRoute`'s: false leaves Escape to the page (a form that asks first, an editor whose Escape is its own), and Escape that nothing in the page takes does nothing. Android's back, a barrier tap and `RawModalDetails.close` still close the route. True by default, as before.
- `RawCalendarDatePicker`'s days are tap targets at least the look's `RawTapTargets` floor tall (44 by 44 for a finger, 24 by 24 for a pointer, unless the look sets its own), as wide as their column: a small day face no longer makes a small target. The face is centred in its target, a tap anywhere in the target picks the day, and the day's one node spans it. A row too narrow for seven floors keeps each day its seventh. A look whose day face draws the grid's rules (borders that meet the next row's) builds the face at its floor's height (`RawTapTargets.of(context).floorOn()`), or the rules gap between rows.
- `RawCalendarDayDetails.label`: a day's number in the app's digits (`RawWidgetsLocalizations.formatDecimal`: English's 20, Arabic's ٢٠), as Material's day picker writes it. A day builder paints `day.label`; `'${day.date.day}'` stays in ASCII digits in every language. `RawCalendarController.dayOf` takes it as `label`, and a day made without one reads its number in ASCII digits. The month's header (`RawCalendarHeaderDetails.label`, from `formatMonthYear`) already writes its year in the app's digits.
- **Renamed:** the public names that still began with `Design` take `Raw` names, as 0.4.0's did: 89 in all (the table below), `package:ui_core/inventory.dart` and `package:ui_core/host.dart` included. Four take another name where `Raw` would clash or read wrongly: `DesignDialogRoute` is `RawModalDialogRoute` (Flutter has a `RawDialogRoute`), `RenderDesignCapCenter` and `RenderDesignSemanticsProxy` are `RenderCapCenter` and `RenderSemanticsProxy` (render objects take no `Raw`), and `showDesignCommandPalette` is `showRawCommandPalette`. Each old name stays through 0.6 as a deprecated typedef, function or constant of its new one, and `dart fix --apply` renames it (`lib/fix_data.yaml`). `DesignSpringDrive`, an extension, has no alias: it stays as a deprecated extension whose `springTo` runs `RawSpringDrive`'s, and `RawSpringDrive` is the one a call takes wherever both are in scope. A name in a string (a test that finds a widget by its type's name, `'DesignCapCenter'`) is renamed by hand. ui_core_test's checks keep their names.
- A package that re-exports ui_core names with `show` (`export 'package:ui_core/ui_core.dart' show …`) runs `dart fix --apply` and then renames what is left by hand, by the table below. dart fix renames a name only in a file that imports ui_core, or a published look's library, itself; it follows no re-export. So it renames the name in the package's own `show`, but not in the package's files that take the name through that `show`, and those files then name something the `show` no longer gives.
- **Removed:** the names 0.4.0 deprecated: its 147 rename typedefs (0.4.0's table), `DesignRadioGroup` and `DesignRadioItemBuilder` (Flutter's `RadioGroup` with `RawRadio` and `RadioGroupKeyboardFix`), and `DesignTooltip` (Flutter's `RawTooltip` with `RawTooltipFocusFix` and `RawTooltipPlacement`). `dart fix --apply` still renames the 147. `DesignLocalizations` stays deprecated through 0.6; use `RawWidgetsLocalizations`.

### The 0.6.0 renames

| 0.5 name | 0.6 name |
|---|---|
| `DesignAdaptiveShell` | `RawAdaptiveShell` |
| `DesignBandScale` | `RawBandScale` |
| `DesignBarrierBuilder` | `RawBarrierBuilder` |
| `DesignBranchBackBehavior` | `RawBranchBackBehavior` |
| `DesignCapCenter` | `RawCapCenter` |
| `DesignChart` | `RawChart` |
| `DesignChartBuilder` | `RawChartBuilder` |
| `DesignChartDetails` | `RawChartDetails` |
| `DesignChartFormat` | `RawChartFormat` |
| `DesignChartPoint` | `RawChartPoint` |
| `DesignChartPointRef` | `RawChartPointRef` |
| `DesignChartSeries` | `RawChartSeries` |
| `DesignChartTable` | `RawChartTable` |
| `DesignChartTableCellBuilder` | `RawChartTableCellBuilder` |
| `DesignChartTableCellDetails` | `RawChartTableCellDetails` |
| `DesignChartValueBuilder` | `RawChartValueBuilder` |
| `DesignChartValueFormat` | `RawChartValueFormat` |
| `DesignChartXAxis` | `RawChartXAxis` |
| `DesignComboboxField` | `RawComboboxField` |
| `DesignComboboxFieldBuilder` | `RawComboboxFieldBuilder` |
| `DesignControlBox` | `RawControlBox` |
| `DesignDensity` | `RawDensity` |
| `DesignDestinationBuilder` | `RawDestinationBuilder` |
| `DesignDestinationDetails` | `RawDestinationDetails` |
| `DesignDialogBuilder` | `RawDialogBuilder` |
| `DesignDialogDetails` | `RawDialogDetails` |
| `DesignDialogRoute` | `RawModalDialogRoute` |
| `DesignForm` | `RawForm` |
| `DesignFormField` | `RawFormField` |
| `DesignFormState` | `RawFormState` |
| `DesignHandleBuilder` | `RawHandleBuilder` |
| `DesignHaptics` | `RawHaptics` |
| `DesignHapticsScope` | `RawHapticsScope` |
| `DesignInput` | `RawInput` |
| `DesignInputGroup` | `RawInputGroup` |
| `DesignInputGroupBuilder` | `RawInputGroupBuilder` |
| `DesignInventory` | `RawInventory` |
| `DesignInventoryEntry` | `RawInventoryEntry` |
| `DesignInventoryError` | `RawInventoryError` |
| `DesignInventoryGallery` | `RawInventoryGallery` |
| `DesignInventoryGroupBuilder` | `RawInventoryGroupBuilder` |
| `DesignInventoryRow` | `RawInventoryRow` |
| `DesignInventoryRowBuilder` | `RawInventoryRowBuilder` |
| `DesignKeylineFace` | `RawKeylineFace` |
| `DesignKeylineRegion` | `RawKeylineRegion` |
| `DesignLinearScale` | `RawLinearScale` |
| `DesignListDetail` | `RawListDetail` |
| `designMatchScore` | `rawMatchScore` |
| `DesignMotionPolicy` | `RawMotionPolicy` |
| `DesignNavigationBuilder` | `RawNavigationBuilder` |
| `DesignNavigationDestination` | `RawNavigationDestination` |
| `DesignNavigationDetails` | `RawNavigationDetails` |
| `DesignNavigationMode` | `RawNavigationMode` |
| `DesignOptionSearch` | `RawOptionSearch` |
| `DesignOverlayAnchor` | `RawOverlayAnchor` |
| `DesignOverlayAnchorBuilder` | `RawOverlayAnchorBuilder` |
| `DesignPieChart` | `RawPieChart` |
| `DesignPieChartBuilder` | `RawPieChartBuilder` |
| `DesignPieChartDetails` | `RawPieChartDetails` |
| `DesignPieSlice` | `RawPieSlice` |
| `DesignPieSliceDetails` | `RawPieSliceDetails` |
| `designReduceMotionOf` | `rawReduceMotionOf` |
| `DesignScale` | `RawScale` |
| `DesignScaleTick` | `RawScaleTick` |
| `DesignScrollbarVisibility` | `RawScrollbarVisibility` |
| `designShortcutKeys` | `rawShortcutKeys` |
| `designShortcutLabel` | `rawShortcutLabel` |
| `DesignSpacing` | `RawSpacing` |
| `DesignSpacingScope` | `RawSpacingScope` |
| `designSpring` | `rawSpring` |
| `DesignSpringDrive` | `RawSpringDrive` |
| `designSpringSimulation` | `rawSpringSimulation` |
| `designSpringTolerance` | `rawSpringTolerance` |
| `DesignStyle` | `RawStyle` |
| `DesignStyleOf` | `RawStyleOf` |
| `designSwipeBack` | `rawSwipeBack` |
| `DesignTapTargets` | `RawTapTargets` |
| `DesignTapTargetScope` | `RawTapTargetScope` |
| `DesignTextEntryBox` | `RawTextEntryBox` |
| `DesignTimeScale` | `RawTimeScale` |
| `DesignTree` | `RawTree` |
| `DesignTreeController` | `RawTreeController` |
| `DesignTreeItem` | `RawTreeItem` |
| `DesignTreeRow` | `RawTreeRow` |
| `DesignValueHandle` | `RawValueHandle` |
| `DesignWindowSizeClass` | `RawWindowSizeClass` |
| `RenderDesignCapCenter` | `RenderCapCenter` |
| `RenderDesignSemanticsProxy` | `RenderSemanticsProxy` |
| `showDesignCommandPalette` | `showRawCommandPalette` |

## 0.5.6

- `DesignAdaptiveShell` keeps the toasts clear of its navigation only as a bar, as `Scaffold` keeps a snackbar above its `bottomNavigationBar` alone. A rail or a sidebar under an app's top bar reached the window's bottom edge and not its top, so `RawToasterKeepClear` took it for a bottom bar as tall as the window less the top bar, and the toasts stood at the top of the window, half under the top bar; they now stand where they would with no navigation. A bar keeps them above it as before.

## 0.5.5

- A `RawPopover` surface its `positionDelegate` places is sized by the bounds the popover keeps to (`RawPopoverPositionContext.bounds`: the overlay less the safe area, the on-screen keyboard, a `RawPopoverPadding` and the placement's margin), and `RawPopoverInfo.maxSize` is their size. It was sized by the room on its placement's side of the anchor, so a delegate that turned a menu over its control low on the screen got a surface as short as the room under the control: the lower rows were cut off and took no press. The placement's widths and side are kept, and a popover that places itself is sized as before.
- `RawPopover.role` gives the surface's node a semantics role beside its `semanticLabel` (`SemanticsRole.menu` for a menu, `SemanticsRole.dialog` for a popover that holds a task), so a screen reader hears what it is. With none, the default, its node is as before.
- A `RawPopover` surface drawn through its close spring takes no pointer and no focus: a press on a row as it closes, or a screen reader's tap there, no longer reaches the row, and a row asking for the focus no longer takes it back from where it went. A tap on it is a tap outside it, as on a route going out. Opened again during the spring, it takes them again.

## 0.5.4

- A required `RawInputDecorator` with no `labelText`, named by what its control says (the words it draws, merged into its node, or a semantic label), says that it is required: `requiredHint` starts its hint, as it does where the control says the label itself. It carried the required flag and no words, so a screen reader everywhere but the web (where the flag is heard on a text field's input) never heard it. The same holds merged whole (`mergeSemantics: true`), in a group of its own (`false`), and on the node a number field's or a tag input's entry carries the words on. A labelled field is as before.
- `RawTabGroupTab.order` places a tab among its group's tabs for the arrows, Home and End where they are not in reading order, as `RawRovingFocusItem.order` places an item: the group takes the tabs' order when every tab gives one.
- `RawReorderItemDetails.buildHandle` builds a drag handle whose face paints from its states, as a `RawButton`'s does: `WidgetState.focused` while the keyboard's focus shows on it (where Alt+Up and Alt+Down move the item), `WidgetState.hovered` under a pointer and `WidgetState.pressed` while a pointer holds it down. `handle` gave the face no states, so a look could not show where the keyboard was. `handle` is unchanged.
- `SwipeBackPageTransitionsBuilder` gives a route one swipe however often its transition is wrapped: one round another, or round a builder that hands the route to one. Each added a recognizer at the screen's edge, an edge and a slide of its own; the outermost now plays the swipe and those inside it add nothing. A page in a navigator of its own keeps its own swipe.

## 0.5.3

- `RawTagInput` in a `RawInputDecorator`: the text entry's node, and the area a tap on it reaches, is at least a touch target (`DesignTapTargets.floorOn`, the look's own where it declares one) about the entry's middle. A look whose entry is a short text line beside its tags read it on a node as small as the line (24 px), under the floor of the platforms' tap target guidelines. The target keeps inside the tag input and stops at each tag, which keeps its own taps and its own node; a tap in it that reaches nothing else goes to the entry's line. A node the look gives its line that is larger still (a lane round it) is kept: the entry's node was the entry's box alone. The layout and the pixels are unchanged.
- `DesignCapCenter` measures its label's baseline once for each layout of the label's line and keeps it between paints, hit tests and transforms, each of which laid the label's words out again. A full repaint of a screen with six cap-centred labels on the web (profile build) goes from 2.0 ms to 1.5 ms (each label's move from 27 µs to 3 µs). It lays out again when the system's fonts change (a web font arriving), as the label does. The pixels are unchanged.

## 0.5.2

- `RawModalRoute` raises a modal page that states no role: the barrier, the spring in and out, Escape and Android back, Tab kept inside (on the web too, where a route lets Tab leave the page by default) and the focus given back to the opener, as `DesignDialogRoute` has them. Its page is a route's scope with no role, named as the page names itself (a heading with `namesRoute`), so a modal page that is not a dialog (a search over the page, a picture shown large) is no longer heard as "dialog". Its `builder` gets `RawModalDetails` (`animation`, `close`). `DesignDialogRoute` is now a `RawModalRoute` that says dialog, and `DesignDialogDetails` a `RawModalDetails` that adds `isAlert`; nothing else about them changes.
- `RawPopover.positionDelegate` places the surface where its caller says, as Flutter's `RawTooltip.positionDelegate` places a tip: a `RawPopoverPositionDelegate` returns the surface's top-left corner in the overlay from a `RawPopoverPositionContext` (the anchor's rectangle, the surface's size as laid out for its side, the overlay's size, the bounds the popover keeps to when it places itself, the side, the reading direction and the point it opened at). The popover keeps the rest: dismissal, focus, semantics, the surface's fit and `RawPopoverInfo.surfaceRect`. With no delegate it places itself as before.

## 0.5.1

- `RenderDesignSemanticsProxy` is a `RenderSemanticsAnnotations`, the render object of Flutter's `Semantics` widget, with empty `properties` (it was a plain `RenderProxyBox`). A layout that looks through the render objects which add only semantics by Flutter's types (`RenderSemanticsAnnotations`, `RenderMergeSemantics`, `RenderExcludeSemantics`, `RenderBlockSemantics`, `RenderIndexedSemantics`) now looks through ui_core's own too (round a labelled `RawButton`'s face, a `RawInputDecorator`'s control, a `RawTabGroup`'s tabs), with no import of ui_core. The semantics tree, the layout and the pixels are unchanged.
- `RawToasterKeepClear` lets go while its part is out of sight under an opaque route. It read where its part stood each frame the part was laid out or painted, and a page under an opaque pushed route stays in the tree, so a bar on it (`DesignAdaptiveShell`'s too) kept holding the toasts up on the pushed page. It now lets go while tickers are off where it stands (`TickerMode`, which the `Overlay` turns off on a covered route, as a shell does in a hidden branch) and keeps clear again as they come back on: the toasts settle at the screen's edge once the pushed page covers the bar, and rise above the bar again as it pops. A page under a dialog keeps its bar in sight, and its toasts clear of it.
- `RawTagInput` in a `RawInputDecorator` reads the field's label, error and help on its text entry. Holding a tag, it brought two or more controls to the field (the entry and each tag), so the field read its words on a group node of its own, apart from the entry, and `DesignFieldWordsCheck` failed. The entry now carries them, with the field's validity and required flag, on one node with its text field, which it merges, so they read together also where the look's entry is a field of its own (a text field built on a `RawInputDecorator`, whose node stood apart under the words); words the entry says already are not said twice, and an entry that holds another control (a clear key) is not merged, so each keeps its node and action. Each tag keeps its own node, with its name and its remove action. With no tags the words are read as before, on the entry.
- A heading and the text under it stay two nodes under `RawToaster`, `DesignAdaptiveShell`, `DesignListDetail` and `RawCommandShortcut`. Their keys (F6 between panes, F6 to the toasts, Ctrl+K and Cmd+K) sat on a `Shortcuts` or `CallbackShortcuts` whose `Focus` added a semantics annotation of its own (focusable: false) over everything they held, so on a page (under a route's node) the nodes of plain siblings merged into one: a heading and the text after it read as one header. They now add no semantics (`includeSemantics: false`; `RawCommandShortcut` sets its keys on a `Focus` that adds none), and a page under them reads as it does without them. `RawCommandPalette`'s field is a field's node, as a `RawInputDecorator`'s: words the look draws beside its text field (a "Search" before it) name the text field on its one node, read once (they did only through that merge). The popover surface's keys and `RawDataTable`'s Ctrl+A / Cmd+A add no semantics either, which drops an empty node round an open surface and one between a table's headers and its rows; their children read as before.

## 0.5.0

- `RawActionBar` lays out a dialog's or a sheet's actions: side by side while they fit (at the end, or sharing the row when `expanded`), else stacked in one column, each as wide as the bar, the last given (the confirming one) on top and the first (the dismissive one) at the foot, as Material and iOS stack them; never two on a line and one under them. The row is mirrored right to left. Whether they fit is read from each action's widest content, so text at 2x stacks them where 1x fits. `onStackedChanged` tells the look when they stack, for its stacked styles. A look gives it its styled actions and draws nothing else; `RawAlertDialog` lays its actions out with it, so its stacked actions are now as wide as the dialog (before, each kept its own width at the end of its line).
- `DesignChartValueFormat` writes a chart's values with their unit (`prefix`, `suffix`, or `DesignChartValueFormat.custom` from the reader's figure) in the reader's digits, each tick at its scale's decimals (`DesignScaleTick.fractionDigits`, so 0.5, 1.0, 1.5 keep their decimals). `DesignChart`, `DesignPieChart` and `DesignChartTable` take one as `valueFormat`, for the axis, the readout and what a screen reader hears; `formatY` and `formatValue` still win where given. `DesignChart.yLabelGutter` keeps the y labels' room at the reading start (the right, right to left), measured with `DesignScaleTick.widestLabel`; `DesignChartDetails.textDirection` tells a painter the side. A look's painter drops its own number formatting, label measuring and mirroring.
- Focus that a pointer, a screen reader or a closing route gives is told apart from the keyboard's (`DesignFocusVisible`): a tooltip, a `RawTooltipFocusFix`'s tip and a hover card show on focus only when the keyboard moved it, as a browser's `:focus-visible` does, so a click or a screen reader's focus on a tipped control shows no tip, and focus given back as a dialog closes shows the control's ring and no tip. A `RawCombobox` whose focus is given back (a dialog over it closed, by keys or a pointer) no longer opens its list; a Tab into it still does.
- `RawPopoverPlacement.fit`: `RawPopoverFit.whole` for a surface that can't shrink sensibly (a calendar, a grid, a picker's wheels) wants its whole measured extent on its side before it takes it, so a 300 px month opens above a field low on a phone rather than shrink and scroll below, or run off the screen's foot, while above holds it whole. It is measured on the roomier side, so a surface that caps itself at `RawPopoverInfo.maxSize` still shows its whole extent; where neither side holds it, it takes the roomier and scrolls. `RawPopoverFit.scroll`, the default, keeps a list's rule: below while below holds it or 200 px of it (`preferredExtent`). A look that passed `preferredExtent: double.infinity` for this passes `fit: RawPopoverFit.whole` instead.
- A field's help and error: Material's `TextField` reads its error as the field's hint and keeps both inside the field's node, and `RawInputDecorator` already does the same (its `helperText` and `errorText`), keeping 0.4.1's stable entry node. A look that draws them beside the decorator, as most published looks do, leaves a screen reader on the field without them: ui_core_test 0.3.0's `DesignFieldWordsCheck` finds it.
- `RawToasterKeepClear` keeps the nearest `RawToaster`'s toasts clear of a bar along the screen's bottom or top, as Material's `Scaffold` keeps a snackbar above its bottom navigation bar: the toasts stand above the bar (below a top one), following it as it springs in or away, and stand where they did once it goes. `DesignAdaptiveShell` keeps its phone bar clear, so a toast no longer covers the tab bar; a rail or a sidebar keeps nothing clear. A look that padded its toaster by its bar's height drops that padding.
- `DesignComboboxField.isOpen` tells a combobox's or a tag input's field whether its options show under it (the list, or its loading, no-match or failure view), so a look turns its chevron as a select's anchor does by `DesignOverlayAnchor.isOpen`, and says it on its text input, `Semantics(expanded: field.isOpen, child: input)`, as a select says it on its button. A command palette's field hears `true`: its list always shows.
- A `RawPopover` that takes the focus as it opens leaves it on a widget in its surface that asks for it as it mounts (`autofocus: true`): a select's chosen option, a calendar's chosen day, kept in view, however the surface was opened, as browsers, Material and Radix focus a select's chosen option. Before, the surface's first focusable widget took it (a select's first option, the month's arrows ahead of the chosen day). A surface with nothing asking is as before.
- A part that keeps the focus while its arrows move inside it (`RawCalendarDatePicker`'s day) shows it on the first key after a touch. Flutter switches its highlight mode after ui_core's key handler has run, and what the parts that show focus hold now hears that switch too: registered as the first of them mounts and taken away as the last goes, as in 0.4.2. Before, the day stayed unlit until the next key.
- `DesignCapCenter` reads its label's baseline afresh, in the fonts the engine has now. A font that arrives after the first layout (a web font) left Flutter's dry baseline on the fallback font's: over a `DesignTextEntryBox` with a hint, or a label, a debug build failed Flutter's dry-baseline check as it painted, and a release build set the capitals off the middle.
- `RawRovingFocusGroup` and `RawRovingFocusItem` give a caller's own group (a row of tabs it lays out, a toolbar, a grid of choices) what the radio group, the toggle group and the tab bar share: one tab stop, the arrows along `orientation` (mirrored right to left), wrapping (`loop`), Home and End (`homeAndEnd`), items turned off passed over, the order the caller gives (`order`), and an app changing a key the Flutter way through `RawRovingFocusIntent`. The group moves the focus only: selection that follows the focus is chosen in the item's `onMovedTo`, selection on a press in the control's own press.
- `RawTabGroup<T>` and `RawTabGroupTab<T>` are a tab bar's behaviour round tabs the caller lays out as given, shaped as Flutter's `RadioGroup`: the group is a scope (`groupValue`, `onChanged`, `selectionFollowsFocus`), and each tab finds it by its `value` wherever it stands below, in the caller's frames, between its words, in a row, a wrap or a scroll view. It owns the roving focus, the selection and the semantics: each tab is read as a tab with its own words and whether it is selected, and the group's node is a tab bar (`SemanticsRole.tabBar`) while every node under it is a tab, as Flutter's debug check requires. Words between the tabs make no node of their own and are read with the bar's name; a part with a node of its own between the group and its tabs (a scroll view inside the group, an image with a label) leaves the group a plain group, its tabs still tabs, rather than failing the check. A tab the arrows reach is brought into view in the scroll views round it. `RawTabBar` is now this group with its own strip: its pixels and its semantics are unchanged.
- `RenderDesignSemanticsProxy` is the one public type of every render object ui_core puts round a control only to add semantics (round a labelled `RawButton`'s face, a `RawInputDecorator`'s control, a `RawTabGroup`'s tabs): it lays out, paints and takes hits as its child. A layout that looks through such proxies by type names this one.
- A required `RawInputDecorator` sets the required flag (`isRequired`) on its field's node, a number field's included. Its "required" words stay in the name where the platform says nothing of the flag: in Flutter 3.47 everywhere but the web, which reads the flag as `aria-required`; on the web a field whose node is its text entry drops them, and a group, a select or a field merged whole keeps them.
- `RawInputDecorator.invalid` marks a field invalid with no words to say why (`SemanticsValidationResult.invalid`, as `errorText` does), and `RawInputDecoratorDetails.invalid` tells the look to paint its error state.
- `RawButton.semanticSelected` says why a toggle button stays selected rather than `toggled` (a switch on every platform) or `checked`.

## 0.4.2

- A page drawn with ui_core instantiated afresh over a Flutter framework that lives on (a widget-preview host that runs each preview with its own package instances, such as App Preview) no longer fails its first focus-showing part with `'!_globalRoutes.containsKey(route)': is not true` from `PointerRouter.addGlobalRoute`. What ui_core hears focus by, to show it after a key and hide it after a press as a browser's `:focus-visible` does (a pointer route, a key handler, a semantics action listener), is now held by the parts that show focus: registered afresh as the first of them mounts, each registration its own, and taken away as the last is disposed, so nothing outlives the page that made it. Focus shows and hides as in 0.4.1.

## 0.4.1

- A list opens below its field while below holds it, as Material's menus and autocomplete place theirs. `RawCombobox` now opens down by default (it opened on the side with more room, so a field in a form's lower half opened its list upward with room to spare below), and a list on its side, `RawTagInput`'s suggestions too, takes the other side only when the side it asks for can't hold it, or 200 px of a longer one, and the other side has more room; else it fills the room and scrolls. A list is never drawn on the wrong side, even in the frame it opens. `OptionsViewOpenDirection.mostSpace` keeps Flutter's meaning, the larger side. `RawPopover` measures its surface before it turns: a short list that fits under its anchor stays there, though the room is under the placement's `preferredExtent`.
- A `RawInputDecorator`'s text entry keeps its semantics node as controls come and go beside it (a clear key that shows with the first letter), when its line's tap is left out of the semantics tree (`GestureDetector.excludeFromSemantics`), as Flutter's text field leaves its own: the entry is the field's node, alone or beside its keys. On the web that node is the browser's input, and a new one loses the keys typed while it is made. A lone entry that stands in a node of its own (a line's tap left in the tree, or a node between) is still one node with the field's label and hint, as in 0.4.0, so a screen reader reads it as a named text field; a control that joins it stands it apart.
- `RawMenuEntry.isDestructiveAction` marks an item that destroys something (Delete, Remove), for the look to paint in its destructive tone, as Cupertino's context menu and dialog actions do. It is false by default and changes nothing else: the item is pressed, reached and read as any other.
- `DesignLinearScale.nice` with `includeZero` gives zeros alone (an empty week) a scale from 0 up in whole steps, 0 to 4 for about five ticks, as a week with data counts. Before, it gave -1 to 1, and a chart drew its zero bars down from the middle of the plot.

## 0.4.0

- **Renamed:** the behaviours and the parts they are built from take `Raw` names, as Flutter's own unstyled widgets do (`RawButton`, `RawPopover`, `RawCombobox`, `RawDataTable`), 148 names in all (the table below). Each old name stays through 0.4 as a deprecated typedef of its new one, so code that names it still builds, and `dart fix --apply` renames it (`lib/fix_data.yaml`) where a file imports it from ui_core or from a published look. What `dart fix` cannot reach is renamed by hand: a name in a `show` or `hide` list, in a string (a test that finds a widget by its type's name), or in a file that imports it through a library of its own that re-exports it. `DesignValueHandle` and `DesignInputGroup` keep their names until they change shape.
- **Deprecated:** `DesignRadioGroup`. Use Flutter's `RadioGroup` with a `RawRadio` per radio, its face drawn in `RawRadio.builder` on a box that is hit all over (a press between a face's painted parts otherwise misses the radio), and `RadioGroupKeyboardFix` inside the group, round the radios. The fix makes two keys work as Flutter's own fixes make them, until a Flutter release that ui_core needs has them: Tab stops on the group when the chosen radio is turned off ([flutter#197073](https://github.com/flutter/flutter/pull/197073)), and Left and Right follow right-to-left text. `dart fix` can't make this move: the group's shape differs.
- **Deprecated:** `DesignTooltip`. Use Flutter's `RawTooltip`, with `RawTooltipFocusFix` round its child, which shows it on the keyboard's focus as a hover does ([flutter#196554](https://github.com/flutter/flutter/issues/196554)) and hides it on Escape, as Flutter 3.47's `RawTooltip` does not, and `RawTooltipPlacement` round it, which places the tip as a popover is placed and tells it which side it took (`RawTooltipPlacement.sideOf`), for a tail. Drive the tip's spring or fade from the animation `tooltipBuilder` gets. Put the `RawTooltip` in a `MergeSemantics`: `DesignTooltip` merged its message into the control's semantics node, and `RawTooltip` does not, so without it a screen reader hears the tip apart from the control. `dart fix` can't make this move either.
- A toggle button built with `RawButton` reads as a button that is selected, as `IconButton(isSelected:)` does: give it `semanticSelected`. `toggled` and `checked` are for a switch and a checkbox, which are not buttons. A `RawSegmentedButton` that allows many choices gives its items `semanticSelected`. Before, it gave them `toggled`, and a screen reader heard switches.
- In a scroll view, a mouse press shows as pressed at once. A touch or a stylus still waits `kPressTimeout`, in case it starts a scroll. A mouse waits too when the scroll view drags with a mouse (its `ScrollBehavior.dragDevices`).
- `DesignRadioGroup`, `RawSegmentedButton` (and so a segmented control) and `RawTabBar` answer the keys alike, through one implementation inside the package: one Tab stop on the chosen item (else the first enabled one), arrows that wrap and pass over items turned off, mirrored right to left. A `RawSegmentedButton` of one choice now moves and chooses with every arrow, as a radio group does; before, the arrows across it moved without choosing.
- `RawRovingFocusIntent` (with `RawRovingFocusMove`) is the move an arrow, Home or End makes in those groups. An `Actions` round a group with an action for it runs in place of the group's own, which is `Action.overridable`.
- A `RawBottomSheetRoute`'s barrier says "Dismiss", and a `RawSideSheetRoute`'s "Close sheet", only over the part of the screen the sheet leaves (above the sheet and the keyboard, beside a side sheet), as Material's modal bottom sheet does. Before, a screen reader outlined the whole window.
- A drag adds `WidgetState.dragged` beside `WidgetState.pressed` to the states a look draws for, as Flutter's `Slider` and `Scrollbar` do: a `DesignValueHandle` (and so a range slider's thumbs, a split view's divider and a colour slider), a `RawColorArea`'s thumb, a `RawScrollArea`'s thumb and a `RawPicker`'s column. A `RawBottomSheetDragHandle`'s states take it while a finger drags the sheet, as Material's sheet's drag handle does.
- `DesignValueHandle.statesController`: a caller's `WidgetStatesController` watches and drives a handle's states, as `RawButton.statesController` does a pressable's.

### The renames

| 0.3 name | 0.4 name |
|---|---|
| `DefaultDesignLocalizations` | `DefaultRawWidgetsLocalizations` |
| `DesignAnchoredOverlay` | `RawPopover` |
| `DesignBottomSheetBuilder` | `RawBottomSheetBuilder` |
| `DesignBottomSheetController` | `RawBottomSheetController` |
| `DesignBottomSheetDetails` | `RawBottomSheetDetails` |
| `DesignBottomSheetDragHandle` | `RawBottomSheetDragHandle` |
| `DesignBottomSheetRoute` | `RawBottomSheetRoute` |
| `DesignCalendar` | `RawCalendarDatePicker` |
| `DesignCalendarController` | `RawCalendarController` |
| `DesignCalendarDay` | `RawCalendarDayDetails` |
| `DesignCalendarDayBuilder` | `RawCalendarDayBuilder` |
| `DesignCalendarHeader` | `RawCalendarHeaderDetails` |
| `DesignCalendarMode` | `RawCalendarMode` |
| `DesignCarousel` | `RawCarousel` |
| `DesignCarouselControls` | `RawCarouselDetails` |
| `DesignColorArea` | `RawColorArea` |
| `DesignColorAreaDetails` | `RawColorAreaDetails` |
| `DesignColorChannel` | `RawColorChannel` |
| `DesignColorController` | `RawColorController` |
| `DesignColorPicker` | `RawColorPicker` |
| `DesignColorSlider` | `RawColorSlider` |
| `DesignCombobox` | `RawCombobox` |
| `DesignCommand` | `RawCommand` |
| `DesignCommandPalette` | `RawCommandPalette` |
| `DesignCommandShortcut` | `RawCommandShortcut` |
| `DesignContextMenu` | `RawContextMenu` |
| `DesignDataTable` | `RawDataTable` |
| `DesignDateField` | `RawDateField` |
| `DesignDateFieldFrameBuilder` | `RawDateFieldFrameBuilder` |
| `DesignDateLiteralBuilder` | `RawDateLiteralBuilder` |
| `DesignDateRange` | `RawDateRange` |
| `DesignDateSegmentBuilder` | `RawDateSegmentBuilder` |
| `DesignDateSegmentDetails` | `RawDateSegmentDetails` |
| `DesignDateSegmentType` | `RawDateSegmentType` |
| `DesignDialog` | `RawAlertDialog` |
| `DesignDialogAction` | `RawDialogAction` |
| `DesignDialogActionBuilder` | `RawDialogActionBuilder` |
| `DesignDialogActionDetails` | `RawDialogActionDetails` |
| `DesignDialogFrameDetails` | `RawAlertDialogFrameDetails` |
| `DesignDialogPartBuilder` | `RawAlertDialogPartBuilder` |
| `DesignDividerBuilder` | `RawDividerBuilder` |
| `DesignField` | `RawInputDecorator` |
| `DesignFieldBuilder` | `RawInputDecoratorBuilder` |
| `DesignFieldParts` | `RawInputDecoratorDetails` |
| `DesignListSurfaceBuilder` | `RawOptionsSurfaceBuilder` |
| `DesignLocalizations` | `RawWidgetsLocalizations` |
| `DesignMenuBar` | `RawMenuBar` |
| `DesignMenuEntry` | `RawMenuEntry` |
| `DesignMenuItemBuilder` | `RawMenuItemBuilder` |
| `DesignMenuLevel` | `RawMenuLevel` |
| `DesignMenuSurfaceBuilder` | `RawMenuBarOverlayBuilder` |
| `DesignNumberField` | `RawNumberField` |
| `DesignNumberFieldBuilder` | `RawNumberFieldBuilder` |
| `DesignNumberFieldButtonBuilder` | `RawNumberFieldButtonBuilder` |
| `DesignNumberFieldButtonDetails` | `RawNumberFieldButtonDetails` |
| `DesignNumberFieldDetails` | `RawNumberFieldDetails` |
| `DesignNumberFieldLayoutBuilder` | `RawNumberFieldLayoutBuilder` |
| `DesignOptionBuilder` | `RawOptionBuilder` |
| `DesignOtpContextMenuBuilder` | `RawOtpContextMenuBuilder` |
| `DesignOtpController` | `RawOtpController` |
| `DesignOtpField` | `RawOtpField` |
| `DesignOtpLayoutBuilder` | `RawOtpLayoutBuilder` |
| `DesignOtpSlot` | `RawOtpSlot` |
| `DesignOtpSlotBuilder` | `RawOtpSlotBuilder` |
| `DesignOverlayAlign` | `RawPopoverAlign` |
| `DesignOverlayInfo` | `RawPopoverInfo` |
| `DesignOverlayPadding` | `RawPopoverPadding` |
| `DesignOverlayPlacement` | `RawPopoverPlacement` |
| `DesignOverlaySide` | `RawPopoverSide` |
| `DesignOverlaySurfaceBuilder` | `RawPopoverOverlayBuilder` |
| `DesignOverlayTrigger` | `RawPopoverTrigger` |
| `DesignPaletteLayoutBuilder` | `RawPaletteLayoutBuilder` |
| `DesignPasswordController` | `RawPasswordController` |
| `DesignPasswordDetails` | `RawPasswordDetails` |
| `DesignPasswordReveal` | `RawPasswordReveal` |
| `DesignPressable` | `RawButton` |
| `DesignPressableBuilder` | `RawButtonBuilder` |
| `DesignPressableState` | `RawButtonState` |
| `DesignPullToRefresh` | `RawRefreshIndicator` |
| `DesignPullToRefreshState` | `RawRefreshIndicatorState` |
| `DesignRangeSlider` | `RawRangeSlider` |
| `DesignRangeTrack` | `RawRangeSliderTrackDetails` |
| `DesignRangeValues` | `RawRangeValues` |
| `DesignRating` | `RawRating` |
| `DesignRatingItemBuilder` | `RawRatingItemBuilder` |
| `DesignRatingItemDetails` | `RawRatingItemDetails` |
| `DesignRatingLayoutBuilder` | `RawRatingLayoutBuilder` |
| `DesignRefreshDetails` | `RawRefreshIndicatorDetails` |
| `DesignRefreshMode` | `RawRefreshIndicatorMode` |
| `DesignReorderItem` | `RawReorderItemDetails` |
| `DesignReorderableList` | `RawReorderableList` |
| `DesignScrollArea` | `RawScrollArea` |
| `DesignScrollThumb` | `RawScrollbarThumbDetails` |
| `DesignScrollbarBuilder` | `RawScrollbarThumbBuilder` |
| `DesignSearchError` | `RawSearchError` |
| `DesignSearchErrorBuilder` | `RawSearchErrorBuilder` |
| `DesignSelection` | `RawDataTableSelection` |
| `DesignSheetEdge` | `RawSheetEdge` |
| `DesignSheetInfo` | `RawSideSheetDetails` |
| `DesignSheetPageRoute` | `RawSheetRoute` |
| `DesignSideSheetRoute` | `RawSideSheetRoute` |
| `DesignSortDirection` | `RawSortDirection` |
| `DesignSplitAction` | `RawSplitAction` |
| `DesignSplitButton` | `RawSplitButton` |
| `DesignSplitPart` | `RawSplitPart` |
| `DesignSplitView` | `RawSplitView` |
| `DesignSwipeAction` | `RawSwipeAction` |
| `DesignSwipeActionBuilder` | `RawSwipeActionBuilder` |
| `DesignSwipeActionDetails` | `RawSwipeActionDetails` |
| `DesignSwipeActions` | `RawSwipeActions` |
| `DesignSwipeActionsController` | `RawSwipeActionsController` |
| `DesignSwipeBackPageTransitionsBuilder` | `SwipeBackPageTransitionsBuilder` |
| `DesignTab` | `RawTab` |
| `DesignTabBar` | `RawTabBar` |
| `DesignTabBuilder` | `RawTabBuilder` |
| `DesignTabController` | `RawTabController` |
| `DesignTabDetails` | `RawTabDetails` |
| `DesignTabIndicatorBuilder` | `RawTabIndicatorBuilder` |
| `DesignTabIndicatorDetails` | `RawTabIndicatorDetails` |
| `DesignTabView` | `RawTabBarView` |
| `DesignTableColumn` | `RawDataColumn` |
| `DesignTableController` | `RawDataTableController` |
| `DesignTableHeaderBuilder` | `RawDataTableHeaderBuilder` |
| `DesignTableRow` | `RawDataRowDetails` |
| `DesignTagBuilder` | `RawTagBuilder` |
| `DesignTagDetails` | `RawTagDetails` |
| `DesignTagInput` | `RawTagInput` |
| `DesignTagLayoutBuilder` | `RawTagLayoutBuilder` |
| `DesignTapTarget` | `TapTargetPadding` |
| `DesignTimeField` | `RawTimeField` |
| `DesignTimeOfDay` | `RawTimeOfDay` |
| `DesignToast` | `RawToast` |
| `DesignToastBuilder` | `RawToastBuilder` |
| `DesignToastClosedReason` | `RawToastClosedReason` |
| `DesignToastDetails` | `RawToastDetails` |
| `DesignToastHandle` | `RawToastController` |
| `DesignToastStackBuilder` | `RawToastStackBuilder` |
| `DesignToaster` | `RawToaster` |
| `DesignToasterState` | `RawToasterState` |
| `DesignToggleGroup` | `RawSegmentedButton` |
| `DesignToggleItemBuilder` | `RawSegmentBuilder` |
| `DesignWheelColumn` | `RawPickerColumn` |
| `DesignWheelColumnBuilder` | `RawPickerColumnBuilder` |
| `DesignWheelColumnDetails` | `RawPickerColumnDetails` |
| `DesignWheelItemBuilder` | `RawPickerItemBuilder` |
| `DesignWheelItemDetails` | `RawPickerItemDetails` |
| `DesignWheelPicker` | `RawPicker` |
| `RenderDesignTapTarget` | `RenderTapTargetPadding` |

## 0.3.4

- A checkbox, switch or radio built with `DesignPressable` exposes its checkable role by default. An ordinary button keeps its button role.
- A selectable `DesignDataTable` row exposes its checked state, including when the look adds a checkbox. Enter still opens a row with an activation callback.
- `DesignRadioGroup` gives custom radio faces a single Tab stop, arrow-key selection in reading order, wrapping, disabled-option skipping and right-to-left navigation. Pass each radio's existing focus node with `focusNodeFor` to preserve programmatic focus and its listeners.
- The package metadata links to the design systems documentation.

## 0.3.3

- A date or time field's segments wrap between parts when its frame is narrower than them, each segment kept with the separator after it, so no line starts with one. Right to left, a run of digits wraps left to right within itself. Segments that fit stay on one line, laid out as before.
- A key pressed with Control, Meta or Alt while a date or time segment has focus goes on to the app's shortcuts (Control-S, Command-K, Control-Z) instead of being typed. AltGr still types.
- A colour picker says its values in the reader's language and digits: the area says "Saturation 40%, Brightness 60%" with `DesignLocalizations`' channel names, list separator and percentages, the hue slider says degrees ("270°"), and the other sliders say percentages.
- Value handles format their spoken percentages in the current locale, including the next and previous values.
- A range slider announces the values each thumb can actually reach and offers adjustments only while there is room to move.
- The Ink proof example shows how to draw custom controls with a paper selector and a halftone wheel. Its widget tests can be adapted to another look.
- The example's chart and data table switch can be reached with Tab and activated with Enter or Space.
- A `DesignField` round a text entry and other controls (a search field's Search button, a clear button) says its label, help and error on the entry's node, as Material's `TextField` does, and each other control keeps its own node and name. Before, it said them on a node of its own round all of them.
- A `DesignNumberField`'s node spans the field but its step buttons (each cut away from the side of the entry it stands on), so a tap through the semantics tree on a step button reaches the button, not the number. Inside a `DesignField` it says the field's label, help and error itself, and the field says them on no other node.
- A `DesignPressable` turned off takes no tap and no long press, and offers a screen reader no long press.
- A state the widget brings to a `DesignPressable` (`selected`, turned off) reaches its controller's listeners and `onStatesChanged`, as a state the pointer brings does.
- A range slider whose drag is cancelled lets its thumb go: it is no longer drawn pressed, and `onChangeEnd` gets the values. A slider turned off mid-drag lets go without calling `onChangeEnd`.
- The inventory's Segmented control row names its behaviour, `DesignToggleGroup`: a segmented control is a toggle group of which one is chosen. An inventory page that prints a row's behaviour shows it.
- Docs: `DesignPressable` says how a small icon keeps its tap target (`DesignTapTarget`), and `DesignFormField` that it validates and registers but draws nothing, a `DesignField` built in its `builder` drawing the label, help and error.

## 0.3.2

- Focus shows as a browser's `:focus-visible` shows it. A dialog, sheet, menu or popover opened with a mouse, a touch or a screen reader still focuses its safe action or first control, so Enter, Tab and Escape work as before, but paints no focus until the next key press. Opened from the keyboard, it paints the focus at once. A mouse press anywhere hides a shown focus until the next key. Buttons, value handles, wheel pickers, colour areas, calendars, carousels, scroll areas, tooltips and hover cards follow it; text fields still show their focus on a click. An app that sets `FocusHighlightStrategy.alwaysTraditional` shows focus whatever the input, as before.
- A mouse over a value handle (a slider's or a colour slider's thumb, a knob) shows the grab cursor, and the grabbing cursor while it is dragged; a range slider's and a colour slider's track show the click cursor, and the grabbing cursor over the whole slider while a thumb moves; a wheel picker grabs and is grabbing while the mouse turns it; a split view's divider shows the resize cursor along its axis. A disabled one shows the basic arrow. A cursor a look passes still wins.
- Moving a calendar's keyboard focus to another day scrolls that day into view inside a scroll view, such as a date picker's popup.
- `DesignField` no longer makes one node of a group of controls. With `mergeSemantics` left null, the new default, a child that holds one control (a text field, a select, a switch, a slider) is still one node with the field's label, help and error. A child that holds several (a stepper's buttons and its field, segmented buttons, chips, radios) keeps each control's own node under the label, so a screen reader's tap, or a click on the web with semantics on, reaches the control under it. The label is not added again when the child already says it, as a stepper named as its field or a group that names itself does; a required field then says it is required at the start of its hint. `true` and `false` keep 0.3.1's behaviour.

## 0.3.1

- Escape dismisses a chart's hovered or touch-selected point while keyboard focus stays in place. A dialog or menu above the chart handles Escape first.
- Combobox and tag suggestions open on the side of the field with more space. Enter selects the highlighted suggestion on a hardware keyboard, including when the field already contains tags.
- Split-button menus keep their trailing alignment. Use `placement` to align the menu with the leading edge or choose a different side.
- Moving the pointer away from a menu bar clears its highlight immediately. The open menu still accepts keyboard input. Switching menus highlights the new title as soon as it opens.
- Buttons announce matching visible and supplied labels or values once. Additional text, such as a row subtitle, remains available to screen readers.
- Plain reorder handles accept keyboard focus. Press Alt+Up or Alt+Down to move the item and keep its focus.
- Number fields expose their configured minimum and maximum in Flutter semantics.
- Wheel pickers support mouse dragging. Ratings expose the pressed state on the item under the pointer.
- On compact screens, dialog actions share the row equally and stack when their labels need more space. Use `DesignDialog.actionWidgets` to supply custom actions.
- Use `DesignSheetPageRoute` for a full-screen sheet with native back navigation and reduced-motion support.
- Opening a bottom sheet from a focused control puts keyboard focus on its first action, or on the control with autofocus.
- Pass `divisions` to `DesignLinearScale.nice` for an exact number of chart intervals with a rounded domain.

## 0.3.0

Forty behaviours, up from 24. Overlays open at a point and keep clear of the on-screen keyboard, menus light one row,
and there are a context menu, a tooltip, shortcut labels and a search that may take time and fail. Routes add a dialog,
a bottom sheet, tabs, an adaptive shell and a list beside its detail, each moving on a spring, with F6 between panes.
Values add a wheel picker, date and time fields typed in segments, a number field, a rating and headless charts, with
numbers, dates and times in the reader's language, and haptics in one table. Every new word is in all 30 languages.
The checks a look's tests run moved to a package of their own, `ui_core_test`, so an app carries none of them.
It compiles on Flutter 3.50, where `RawDialogRoute` gained a `barrierBuilder` that the command palette's route
clashed with.

### Breaking

- `package:ui_core/alignment.dart` is removed: its 24 names (the alignment matrix and sheet, the text entry check,
  the screen checks and their results) moved, unchanged, to `ui_core_test`. Add `ui_core_test: ^0.1.0` to
  `dev_dependencies` and import `package:ui_core_test/ui_core_test.dart` in its place (see Tooling).
- `DesignSideSheetRoute.transitionDuration` is removed: the sheet moves on a spring. Give `dampingRatio` and
  `stiffness` (ζ 1, k 700 by default) in its place.
- `DesignLocalizations` has 59 new members, the new behaviours' words and the number, date and time formatters
  (`formatDecimal`, `parseDecimal`, `formatTimeOfDay` and the rest). A subclass of `DefaultDesignLocalizations` gets
  them, in English until it translates them; a class that implements `DesignLocalizations` itself must add them.

### Overlays
- A surface opens at a point: `controller.open(position:)` on a `DesignAnchoredOverlay` (an offset in its anchor)
  places it below the point from its start in reading order, above it or towards its other end where there is no
  room, never under the point; `DesignOverlayInfo.position` says where. A list opened at a point does not take its
  anchor's width.
- Every anchored surface (menus, lists, popovers) keeps clear of the on-screen keyboard: one below a field the
  keyboard covers flips above it, and one open as the keyboard comes up moves. It reads the keyboard and the safe area
  from the overlay's own view, so a scaffold that took them out of its page no longer hides them. A look's own chrome
  over its pages (a desktop side bar) is kept clear of with `DesignOverlayPadding` round the pages.
- `DesignOverlayInfo.surfaceRect`: where the surface landed after any flip or shift, set as it is laid out, so a
  painter given it as its `repaint` points a tail or an arrow at the anchor from the first frame and follows it.
- A menu (`arrowKeyNavigation`) that a pointer opened starts with the focus on the surface itself and no item lit, as
  a clicked menu does on every desktop: Down then goes to the first item, Up to the last, Tab to the first and
  Shift+Tab to the last. Opened from the keys or by a screen reader, it starts on its first item as before. On the
  web with semantics on, a click arrives as a screen reader's tap: a mouse resting on the anchor makes it the
  pointer's. A look's test that tapped a menu open and expected its first item focused should press Down first.
- In a menubar's menus and a split button's menu the highlight follows the pointer (`highlightFollowsPointer`, new,
  true by default, as on every desktop): a pointer over an item moves the keys there, and one item is lit, the current
  one, hovered when the pointer moved last and focused when the keys did; no other item is hovered or focused, a
  disabled item under the pointer lights none, and the pointer leaving the menu lights none. A submenu a pointer opened
  lights none of its items, its own item staying selected. False keeps 0.2's states, each item's own. A look that
  drew the hover and the focus apart (Ledger's split menu) can drop its own bookkeeping, and one that left an item
  unlit until the first key after a pointer open (Comic's quiet menu) must: the menu surface now takes that first key
  itself, so a wrapper waiting for it never hears it and the next key is spent waking it.
- `DesignMenuSurfaceBuilder` names the menu panel builder's type (`DesignMenuBar.surfaceBuilder`'s, unchanged).
- `DesignContextMenu`, new: a menu of `DesignMenuEntry`s over a region, opened at the pointer by a right click or a
  long press of a finger (with `DesignHaptics.longPress`), at the focused widget by Shift+F10 or the Menu key, and by
  a screen reader's "Show menu" (a custom action, and the long press's hint). Its rows are the menubar's. On the web
  the browser's own menu stays shut while a pointer is over the region or pressed in it, focus is in it, or its menu
  is open, and is left alone when the app shut it itself. A region inside another opens alone. Focus goes back where
  it was, not to the region's first control.
- `DesignTooltip`, new: a message beside a control, shown after a pointer rests on it (`hoverDelay`), at once when it
  takes the keyboard's focus, and after a long press of a finger (with `DesignHaptics.longPress`; `triggerMode` takes
  Flutter's `TooltipTriggerMode`). As WCAG 1.4.13 asks: the pointer may move onto the tip, Escape hides it without
  moving the focus and goes no further, and it stays until the pointer or the focus leaves. One at a time, app-wide;
  the next shows at once within `DesignTooltip.warmUpDuration` (300 ms). A screen reader hears the message as the
  control's tooltip, in one node; the tip itself stays out of the tree. Its placement (above, centred, flipping below)
  and `surfaceRect` are the anchored overlay's; it fades on an effects spring. `DesignTooltip.dismissAll()` hides it.
- `designShortcutLabel` and `designShortcutKeys`, new: a `SingleActivator`'s or a `CharacterActivator`'s keys as
  Flutter's own menu rows (`MenuItemButton`) show them, for a look's `DesignMenuEntry.shortcut`: ⌃ ⌥ ⇧ ⌘ in Apple's
  order on macOS and iOS ("⇧ ⌘ N"), Alt, Ctrl, Win or Meta and Shift elsewhere ("Ctrl+Shift+N"), arrows and Enter as
  symbols, the other named keys in the reader's words. `appleSymbols: false` spells Apple's keys out
  ("Shift+Command+N") for a look whose font draws no ⌘. Fifteen key names are Material's own translations
  (`keyboardKeyControl`, `keyboardKeyMetaMacOs` and the rest, under Material's names); `keyboardKeyOption`,
  `keyboardKeyEnter` and `keyboardKeyTab` are ui_core's own, translated, awaiting a native speaker's check.
- A combobox's, a tag input's and a command palette's field takes Enter in its input's `onEditingComplete`
  (`onEditingComplete: field.submit`), never `onSubmitted`, as the docs and their examples now say: the field keeps
  the focus for the next words. With `onSubmitted`, Flutter restarts the text input's connection after Enter, and on
  the web the restarted input never takes the browser's focus, so letters stop reaching a field that still looks
  focused. A look that wired `onSubmitted` should move to `onEditingComplete`; nothing else changes.
- A combobox's and a tag input's `search` may take time and fail: `debounceDuration`, `loadingBuilder` and
  `errorBuilder`, new on both, null by default (0.2's behaviour). `debounceDuration` runs the search once typing
  rests, not at every letter. `loadingBuilder` paints the list's surface while a search is pending; a screen reader
  hears `loadingLabel` as it appears. `errorBuilder` paints a failed search with a way to try again
  (`DesignSearchError.retry`, lit while `focused`: Down moves the keys there and Enter runs it, the focus staying in
  the field); a screen reader hears `searchFailedMessage` ("Couldn't load results", new, ui_core's own, translated,
  awaiting a native speaker's check) as it appears. Only the latest words' result shows: a search that ends after a
  later one started is dropped, as is one pending when the list closes. A search that fails with no `errorBuilder`
  closes the list and goes to `FlutterError.reportError`, where 0.2 left an unhandled error.

### Routes
- A dialog route, `DesignDialogRoute`: it opens and closes on a spring (ζ 1, k 1400 by default; under Reduce Motion it
  fades), keeps Tab inside it and gives focus back to what opened it as it closes. Escape, Android's back, a barrier
  tap and its `close` go through `Navigator.maybePop`, so a `PopScope` may refuse them. An alert (`isAlert`) is heard as
  an alert dialog and its barrier does not close it; Escape does. `DesignDialog` lays out a title and words that scroll
  over actions that stay put, side by side at the end while they fit and stacked, the confirm on top, when they do
  not; focus opens on the safe action (`DesignDialog.safeActionIndex`). New words: `dialogLabel`, `alertDialogLabel`,
  `bottomSheetLabel`, `drawerLabel` and `tabLabel`, Flutter's own in every locale.
- A bottom sheet route, `DesignBottomSheetRoute`: it rises on a spring (ζ 1, k 700) and rests at one of its
  `snapSizes` (shares of the room above the on-screen keyboard), laid out at its size, or at its content's own
  height. A drag moves it with the finger; let go, it settles on the nearest size, or the next one a fling points to,
  and below half its smallest size, or flung down from it, it closes through `Navigator.maybePop` (a `PopScope` that
  refuses springs it back). The scroll view given `details.scrollController` hands drags over: up, the sheet grows to
  its largest size first; down with the content at its top, it shrinks. `DesignBottomSheetController` moves it from
  outside; `DesignBottomSheetDragHandle` is the handle's behaviour (a press to the next size, Up and Down, a screen
  reader's increase and decrease). It plays `thresholdCrossed` as a drag passes the point where letting go closes it
  and `selectionChanged` as a drag settles it on another size. New word: `dragHandleLabel`, in every locale.
- The side sheet (`DesignSideSheetRoute`) moves on the routes' spring: `dampingRatio` and `stiffness` (ζ 1, k 700 by
  default); a drag let go settles at its speed. `transitionDuration` is removed (see Breaking).
- Escape closes a dialog, a bottom sheet or a side sheet whose barrier does not dismiss however the focus sits. With
  nothing in it focused (the focus on the route's own scope, from the push until something in it takes the focus) it
  stopped at the barrier, as Flutter's own Escape does; a side sheet's stopped there wherever the focus was. A
  `PopScope` still refuses it. The command palette's barrier always dismisses, so its Escape already reached it.
- The dialog, bottom sheet and side sheet routes take a close token, `closeDampingRatio` and `closeStiffness`, so a
  look can close on a spring of its own (a quicker fall than the rise, or a slower one). Each defaults to the open
  token's, so a route that gives neither closes as before. Under Reduce Motion a close still fades, and a sheet
  dragged away carries the drag's speed into the close spring.
- Swipe rows (`DesignSwipeActions`) in one scroll view open one at a time: opening one closes the others, and the
  scroll view scrolling closes it (`closeOnScroll`, on by default). A `DesignSwipeActionsController` opens either side
  or closes it from outside and says whether it is open. The slide and the edge action's widening move on a spring
  (`dampingRatio`, `stiffness`; ζ 1, k 700), a let-go carrying its speed, and a full swipe plays `thresholdCrossed` as
  it arms.
- iOS's swipe back (`DesignSwipeBackPageTransitionsBuilder`) follows the finger from where it went down on a page that
  paints nothing at its leading edge. Before, the route's barrier held the gesture there until the drag passed its
  slop, and the page trailed the finger by it (18 px).
- A drag that leaves a sheet open, or a swipe back that leaves the page, gives the focus back to where it was inside
  it, and a swipe back that pops the page gives the page under it its focus, as a back button does. Flutter takes the
  focus out of every route while a drag or swipe runs and does not bring it back, so Escape and the keys went to the
  page under the sheet.
- Tabs: `DesignTabController`, `DesignTabBar` and `DesignTabView`, Material's three on the widgets layer. The bar is one
  tab stop; the arrows move along it (mirrored right to left, Up and Down when vertical), wrapping, Home and End, disabled
  tabs skipped, and choose as they move unless `selectionFollowsFocus` is false. Swiping the pages moves the selection
  (`controller.animation`), so the look's indicator (`indicatorBuilder`) and each tab's `selection` follow the finger;
  pages, indicator and a scrolling bar (`isScrollable`) settle on the controller's spring. A screen reader hears a tab
  bar of tabs, "Inbox, Tab 1 of 3", each controlling its page, a tab panel.
- A tab is laid out along the bar at the extent it was measured at (its share, or its own in a scrolling bar), never
  held at a size: a tab whose words grow where it stands (twice the text size, a tab renamed, the chosen tab's words
  turning bold as a tap or an arrow key chooses it) lays the bar out again rather than cutting its words or
  overflowing. Across the bar every tab's face stands as tall as the tallest face (as wide as the widest,
  in a column). A tab whose touch target (`DesignTapTarget`) stands larger than its face keeps the target as its hit
  area and the face at its own size in it, on both axes: a 32 high face in a 48 target was stretched to 48.
- The indicator is laid out in the selected tab's face (`DesignTabIndicatorDetails.rect`: what a touch target larger
  than the face holds, else the whole tab), the whole tab in `tabRect`, and is handed the selected tab's states
  (`states`: hovered, pressed, focused), so it can take the tab's hover and press inks. `indicatorPosition` paints it
  under the tabs (`DecorationPosition.background`, the default: a pill or a fill behind the words must not cover
  them) or over them (`foreground`: a line a tab's own fill would hide).
- An adaptive shell, `DesignAdaptiveShell`: the destinations in a bar along the bottom, a rail or a sidebar at the start
  by the shell's width (`DesignNavigationMode.fromWidth` on Material's window size classes, `DesignWindowSizeClass`), the
  body beside or above. The destinations are one tab stop with the tabs' arrow keys; Enter or Space chooses. A bar is a
  tab bar to a screen reader, a sidebar the "Navigation menu". A tab bar holds tabs and nothing else (Flutter fails one
  that holds anything else), so a look whose bar holds more than its destinations (a compose button beside them)
  places `DesignNavigationDetails.group` round the destinations alone, which is then the tab bar.
  `showNavigation: false` springs the bar away.
  `DesignAdaptiveShell.branches` gives each destination its own navigator, built when first shown and kept; choosing
  the selected one again pops it to its root, and back pops the selected branch, then goes where `backBehavior` says.
- A list and its detail, `DesignListDetail`: side by side from 840 wide (resizable with a `dividerBuilder`), else the
  list alone and the chosen item's detail pushed in the look's route, its pop clearing the choice. Crossing the width
  keeps the reader where they were.
- F6 and Shift+F6 move focus between panes: a shell's navigation and body, a list-detail's list and detail, and a
  shown `DesignToaster`'s toasts, landing where each pane last had focus. With no other pane about, a toaster's F6
  still goes to its newest toast.

### Values
- Haptics in one table, `DesignHaptics`: a step (`selectionChanged`), a long press (`longPress`) and a drag past its
  threshold (`thresholdCrossed`), each the platform's own feedback by default, swapped or silenced below a
  `DesignHapticsScope`. A slider's or a range slider's thumb plays a step as a drag crosses each division.
- A wheel picker, `DesignWheelPicker`: columns of rows that turn past a centre line, linked (the columns are a function
  of the selection, so a pick refills the others, February's days included), with rows that can't be chosen
  (`DesignWheelColumn.minIndex`, `maxIndex`, `isItemEnabled`) passed on to the nearest live one, looping columns, the
  keys (Up and Down, Page Up and Down, Home and End, typing a row's name, Left and Right between columns) and an
  adjustable node per column for a screen reader. Keys and a parent's new selection turn the wheels on a spring.
- Numbers, dates and times in the reader's language, on `DesignLocalizations`: `formatDecimal` and `parseDecimal`
  (German's `1.234,5`, India's `12,34,567`, Arabic's `١٬٢٣٤٫٥`; a grouping separator out of place does not read),
  `formatPercent`, `formatYear`, `formatShortMonth`, `formatShortMonthDay`, `formatTimeOfDay` (`DesignTimeOfDay`, a
  time with no date) and the fields' patterns, `dateFieldPattern` and `timeFieldPattern` (CLDR's yMd, jm, Hm). The
  symbols and patterns are CLDR's through package:intl's data, read when the translations are generated: no
  dependency on intl. With them 24 words: five of Material's, the segment names from CLDR, the empty segments'
  letters, and the rating's and the charts' (counts in each language's plural forms), the last 11 awaiting a native
  speaker's check.
- Date and time fields, `DesignDateField` and `DesignTimeField`: a date or a time typed segment by segment in the
  reader's order (`M/d/y`, `d.M.y`, `y/M/d`; `h:mm a`, `HH:mm`, Korean's `a h:mm`), each segment a tab stop and an
  adjustable node a screen reader steps and hears by name ("Month, November"). Digits, the reader's or ASCII, fill a
  segment and move on once no further digit fits; Up and Down step and wrap, Home and End go to the ends, Backspace
  clears and then moves back, Left and Right move as drawn, a typed separator moves on; a phone's keyboard types through
  one text input, a number pad but for AM/PM. A day past the month's end moves back to its last day; outside
  `firstDate` and `lastDate` the field reads as invalid and says so once. Right to left, a run of digits reads left to
  right, as a number does (Hebrew's `16.11.2026`, Arabic's `٣:٠٥`). With them `DesignLocalizations.formatMonth`, a
  month's standalone name, which a month segment's value speaks.
- A number field, `DesignNumberField`: a number typed in the reader's digits and separators (German's `1.234,5`,
  Arabic's `١٢`, or ASCII), taken on Enter (`onEditingComplete`: the focus stays), as the focus leaves or on a step,
  clamped to `min` and `max` and rounded to `fractionDigits` (by default the step's and `min`'s); text that does not
  read puts the last value back. A step goes to the next multiple of `step` (1 by default) counted from `min`, exactly
  in decimals; Up and Down step, Page Up and Down by `pageStep`, Home and End stay the caret's. Two step buttons
  (`buttonBuilder`, placed by `layoutBuilder`) step on a press and repeat while held; they are no tab stops and no
  nodes, as the field is adjustable itself. A whole step gets a number pad with no decimal key, a `min` of 0 or more
  no minus, and formatters keep out what can't become a number. The field's node takes its value from the input's; an
  input that says itself whether it is enabled (Material's `TextField`) stays a node of its own, so a look gives the
  value round it (`Semantics(value:)` on the field's text, as `DesignNumberField`'s docs show), or Flutter 3.47
  asserts that a node that steps has next and previous values but no value.
- A rating, `DesignRating`: a row of `itemCount` items filled up to a value, in whole steps or halves (`allowHalf`),
  a fraction shown as one. A tap sets the item tapped (a tap on the value already set changes nothing); hovering
  previews (`DesignRatingItemDetails.isPreview`); a drag sweeps across, changing the value as it goes, a step played at
  each, between `onChangeStart` and `onChangeEnd`. One tab stop: Right and Up step up, Left and Down down (mirrored
  right to left), End fills it, Home or 0 clears it, a digit sets that many; a screen reader hears a slider, "Rating,
  3 of 5", and steps it. `readOnly` shows a value (an average of 3.7): no input, no tab stop, not read as disabled.
- Charts, headless: the look draws every mark, axis and readout from the details it is handed. Scales with no
  widgets: `DesignLinearScale` (`.nice`: whole 1, 2 or 5 × 10ⁿ ticks), `DesignTimeScale` (ticks on calendar steps,
  seconds to centuries) and `DesignBandScale` (categories, `indexAt`), their ticks labelled in the reader's numbers and
  dates. `DesignChart` (line, area, bars, a sparkline; x as numbers, times or categories) and `DesignPieChart` (a pie or
  a donut) pick a point: a mouse the nearest along x, its series the nearest by y (a pie, the slice under it); a finger
  scrubs with a horizontal drag and a list still scrolls; a tap holds it until a tap elsewhere; one tab stop, Left and
  Right along x (mirrored right to left), Up and Down across series, Home, End and Escape. A screen reader hears the
  data in a sentence ("2 series, 12 points, January 2026 to December 2026, lowest 820, highest 1,640") or the picked
  point, steps through every point, and is offered "Show data table": `DesignChartTable`, the data as a table with
  its roles. New data springs from the values drawn, critically damped under Reduce Motion; x runs right to left in
  right-to-left text.

### Tooling
- **Breaking: moved to ui_core_test.** The checks a design system's tests run, and the sheets that draw them for
  review, left `package:ui_core/alignment.dart` for a package of their own, `ui_core_test` (0.1.0, its versions its
  own), which a design system takes as a dev dependency, as an app takes flutter_test. An app compiles, analyzes and
  downloads none of it now: ui_core's library is about 9,700 lines smaller. `package:ui_core/alignment.dart` is gone,
  with no stand-in. To move: add `ui_core_test: ^0.1.0` to `dev_dependencies` (to a gallery example's
  `dependencies` when a page of it shows a sheet) and import `package:ui_core_test/ui_core_test.dart` where you
  imported `package:ui_core/alignment.dart`. The names are unchanged:
  - the alignment matrix: `DesignAlignmentMatrix`, `DesignAlignmentRow`, `DesignAlignmentEntry`,
    `DesignAlignmentBuilder`, `DesignAlignmentTheme`, `DesignInlineControl`, `DesignAlignmentSheet`;
  - the text entry check: `DesignTextEntryCheck`, `DesignTextEntryBuilder`;
  - the screen checks: `DesignKeylineCheck`, `DesignKeylineSheet`, `DesignLabelCheck`, `DesignRowCheck`,
    `DesignWidthCheck`, `DesignWidthLimit`, `DesignWidthKind`, `DesignWordBreakCheck`, `DesignClipCheck`,
    `DesignTapTargetCheck`, `DesignCursorCheck`, `DesignShadowClipCheck`, `DesignSpacingCheck`;
  - their results: `DesignAlignmentReport`, `DesignAlignmentError`.

  `DesignSpacing`, `DesignSpacingScope`, `DesignInput`, `DesignTapTargets` and `DesignTapTargetScope`, which
  `alignment.dart` also passed on, stay in `package:ui_core/ui_core.dart`. What a look's widgets wear for the checks
  stays too: `DesignCapCenter`, `DesignKeylineRegion` and `DesignKeylineFace`.
- `RenderDesignCapCenter`, `DesignCapCenter`'s render object, is public, as `RenderBaseline` is `Baseline`'s, so that
  a check in ui_core_test can find the cap center a label is drawn in and read its `capHeightFactor`.

## 0.2.1

- A menu or popover (`DesignAnchoredOverlay`) that its anchor opened gives focus back to the anchor as it closes
  (Escape, Android's back, a choice), even when a tap on the anchor left focus elsewhere. Before, focus went back to
  whatever held it before the tap: a combobox's field, say, whose list then opened again and held Android's next back,
  so the page did not pop.
- A combobox's or a tag input's list no longer opens on focus that ui_core gives back to its field (a popover the app
  opened, closing). Focus the user gives (a tap, Tab) opens it as before, and Down, a press or typing opens it at any
  time.
- Home and End in a menu or popover (`DesignAnchoredOverlay` with `arrowKeyNavigation`) focus its first or last item
  and keep it wholly in view, a lazy list run to that end first so the row is built; the item focused as it opens is
  kept in view too. Before, focus could land on a row scrolled out of sight, or, in a lazy list, on the last row built
  rather than the last item.
- Reduce Motion now includes iOS's. Flutter puts iOS's Reduce Motion in dart:ui's `AccessibilityFeatures.reduceMotion`,
  not `MediaQuery.disableAnimationsOf`, which is all ui_core read, so on an iPhone with Reduce Motion on, every spring
  ran as designed. A new read, `designReduceMotionOf(context)`, is true for Android's Remove animations, the web's
  `prefers-reduced-motion` and iOS's Reduce Motion. A widget that read it builds again when any of them changes.
  `DesignMotionPolicy.of` and every part that calms its motion (the carousel, side sheet, pull to refresh, command
  palette, scroll area, swipe actions and toasts) now read it. A look's own `MediaQuery.disableAnimationsOf` reads
  should move to it.

## 0.2.0

Nothing is renamed or removed: an app on 0.1.0 compiles on 0.2.0 unchanged. In a debug build, a value out of its
range now fails at once (see Behaviours). A list opened from a field is now the field's width, wider only to fit its
widest item (see Behaviours).

### Words in 30 languages

- `DesignLocalizations.delegate` loads the words for an app's locale: English and 29 more
  (`DesignLocalizations.supportedLocales`), English for any other. Translations are opt in: add the delegate beside
  Flutter's (`...GlobalMaterialLocalizations.delegates`, from `flutter_localizations`), as the README shows; a look
  supplies its own Material and Cupertino words.
- Dates, plurals and digits come from CLDR, through `DesignLocaleData`; the words Material already translates are
  Material's own. Our own 38 messages are new translations, awaiting a native speaker's check in every language but
  English (the README lists them).
- Three more shared words: Try again, Done and Confirm (`retryButtonLabel`, `doneButtonLabel`,
  `confirmButtonLabel`).

### Tap targets, density, spacing and style

- `DesignTapTargetScope` and `DesignTapTargets` declare the floors a look's controls stand at (44 by 44 for a finger,
  24 by 24 for a pointer, by default), and `DesignTapTarget` lays a control out at its floor, aligned where you say,
  with its semantics node spanning the whole target. `DesignInput` says whether a finger or a pointer reaches the
  controls.
- `DesignDensity` tightens a control's face in steps, never its tap target.
- `DesignSpacingScope` and `DesignSpacing` declare the grid a look's spacing stands on (4 pt by default).
- `DesignStyle`: one per-part style (fill, foreground, edge, overlay, side, shape, padding, minimum size, text
  style, icon size, each resolved against the part's states) for every look, in place of a copy in each.
  `DesignStyleOf` reads a part's own `style:` and then its component theme, first wins.

### The checks a look is held to

- `DesignTapTargetCheck`: every control's tap target reaches the look's floor for its input, where it is drawn.
- `DesignCursorCheck`: a live control shows the click cursor (or one that says more) over its whole hit area, an off
  control nothing of its own.
- `DesignShadowClipCheck`: no shadow, glow or rim is cut flat by a clip, and none shows square behind a round face.
  A scroll view's edge along its scroll, with more content past it, is scrolling, not a cut. `near:` reads only the
  casts that reach one control, for a test of its press, hover or focus.
- `DesignSpacingCheck`: a page's margin, concentric insets and gaps on the grid; `literals` reads a look's sources
  for spacing off its grid.
- `DesignWidthCheck.checkList` also fails a list wider than the larger of its field and its widest item, and names
  both widths. It reads a text field's face round its entry (an autocomplete's field view, with no toggle), a
  right-to-left line's words from the end they start at (Latin words in a right-to-left layout too), and a list as
  drawn where it can (one laid out with room round its face for a shadow is as wide as its face), its face too where
  it lies over the field's edge by a rule they share. It takes only a list across from its field, nearest first (a
  dialog's button beside the field's column is none of its), and reads a face lit from one corner (a groove's
  highlight too faint to stand off) to its box on its lit sides, so right to left its leading edge is not read short.
- `DesignAlignmentReport.advisories`: what a check notes without failing (uneven gaps, say).
- `test/moving_states.dart`: holds a press, a hover, a focus, a sheet and a swipe halfway, so a test can capture and
  check the moments between states.

### Behaviours

- A list opened from a field (`DesignAnchoredOverlay` above or below, `DesignOverlayPlacement.matchAnchorWidth`, on
  by default) is the field's width, wider only as far as its widest item needs, up to
  `DesignOverlayPlacement.maxWidth` (320 by default), never to the screen; its width is set before its first frame,
  so a reveal inside it stays under the field from the start. Before, a list whose rows stretched spread to the
  screen's width. Its widest item is read from its intrinsic width: rows in a `Column` (in a
  `SingleChildScrollView` when they scroll) say it; a lazy `ListView` keeps the field's width. A popover that keeps
  its own width (a calendar, a picker) turns `matchAnchorWidth` off, as before.
- A menu, select or popover (`DesignAnchoredOverlay`, the menu bar's menus) closes when a route is pushed over its
  anchor's (an alert, a dialog, a sheet), on the anchor's navigator or another (an alert on the root navigator over a
  page in a nested one), and leaves focus to that route. Before, it stayed open under the new route, and was still
  open when the route was popped.
- A quick tap shows its press, in a list and beside a long press: `DesignPressable` takes its pressed state from the
  pointer, and holds it at least `minimumPressDuration`.
- Under Reduce Motion an effects spring (opacity, colour) is a short fade with no overshoot, as a spatial one already
  was.
- `DesignScrollArea.thumbLength` gives the thumb one length whatever the content's (null keeps it proportional).
- `showDesignCommandPalette` and `DesignSideSheetRoute` take a `barrierBuilder`, so a look can paint its own barrier;
  `barrierColor` stays the default.
- An open swipe row shows the click cursor, and its strip clips only along the swipe, so an action's shadow is not
  cut at its top and bottom.
- A combobox's and a tag input's field keep a node of their own, so a screen reader outlines the field, not the
  options beside it.
- A combobox's and a tag input's list keys are ui_core's own, over `RawAutocomplete`'s: Up and Down go round past the
  ends; on a closed list, Down or Up opens it without moving; an opened list's highlight starts on the combobox's
  `value` (else the first option that can be taken). Opened before the user edits the words (by Down, a press, focus,
  a look's toggle), a combobox lists every option (with a `search`, what it finds for no query), its value
  highlighted; it filters once the user edits them. Home, End and letters stay with the text. Before, the keys stopped
  at the ends, Down on a closed list opened it one past the highlight, and a combobox reopened on its value listed
  only that option.
- `isOptionEnabled` (`DesignCombobox`, `DesignTagInput`) disables an option: it is painted with
  `WidgetState.disabled`, the keys pass over it, and neither a tap nor Enter takes it (nor, in a tag input, its name
  typed before a separator, pasted, or entered as free text).
- `highlightFollowsPointer` (`DesignCombobox`, `DesignTagInput`; off by default) makes the pointer and the keys one
  place, as in a native menu: a pointer moving over an option that can be taken highlights it, the keys go on from
  there, the highlight stays when the pointer leaves the list, and no option shows `WidgetState.hovered` apart. Off,
  the pointer's option is hovered and the keys' focused, for a look that paints them apart.
- A long list opened from a field (`DesignCombobox`, `DesignTagInput`) or in a command palette opens with its value
  (else its highlighted option) in view, and keeps the highlighted row wholly in view as the keys move it: round the
  ends, a page at a time, to the first or the last, rows of differing heights too. Before, a lazily built list never
  scrolled to a row it had not built yet, and the highlight moved out of sight.
- Android's back (its button or gesture) closes what ui_core holds open, the innermost first, and the page stays; the
  back after the last pops it. A menu or popover (`DesignAnchoredOverlay`: the menu bar's menus, a split button's, a
  popover) returns focus to its anchor; a combobox's or a tag input's list closes as Escape closes it, focus staying in
  the field; a list in a popover closes before the popover. Before, the back popped the page under them.
- In a menu bar's menu, a typed letter goes to the next item it starts (the same letter steps through them), and
  letters typed in a run spell the start, as a select's do.
- Every public widget describes its fields in the widget inspector and in test failures (`debugFillProperties`).
- A value out of its range fails at once in a debug build, with what was given: a slider's or a handle's value past
  its `min` and `max`, a `min` over its `max`, a split view's fraction outside 0 to 1, a non-positive step, size or
  spring.

### For a look's package

- ui_core's `analysis_options.yaml` is a template a look copies: the strict modes and Flutter's lints, with
  `public_member_api_docs`, `avoid_dynamic_calls`, `unawaited_futures` and a few more.
- `test/flutter_test_config.dart` turns on Flutter's leak tracking for every test, the test helpers' own objects left
  to them as in Flutter's config; `test/doc_examples.dart` compiles and runs every example in a package's docs. Copy
  them into your package's `test/`. A test that walks a whole gallery in one go passes the config's
  `longWalkLeakTesting` as its `experimentalLeakTesting:`: it tracks no leaks of its own, where a stack kept for every
  object it makes would run it out of memory.
- A rename keeps its old name, deprecated, for one minor version, with a `dart fix` (`lib/fix_data.yaml`) and a
  `test_fixes/` pair; the README shows the pattern, and how a theme's `.of` falls back. A package's `test_fixes/` has
  analysis options of its own, as Flutter's has, so `dart fix --compare-to-golden test_fixes` reads it through the
  package's exclude.
- A look's page transitions (the README's "A look's page transitions"): a look exposes its push as a map of
  widgets-level `PageTransitionsBuilder`s, one map for both Materials, and its example puts it in the app's
  `ThemeData`. Installed only in the Material theme a look builds (material_ui's), it never reaches Flutter's
  `MaterialPageRoute`. `example/test/page_transitions_test.dart` holds the pattern for a look's example to copy.
- `DesignSwipeBackPageTransitionsBuilder` keeps iOS's swipe back from the screen's leading edge round a look's own
  push, which drops Cupertino's transition and the swipe with it; `designSwipeBack` wraps a map's iOS entry in it. The
  README's page-transition pattern puts it in a look's map, and the example's test swipes a page back on iOS.
- `host.dart`, `inventory.dart` and `alignment.dart`, and a look's `<look>_parts.dart` and `<look>_host.dart`, say in
  their library docs that they are outside semver: tooling for looks that may change in any version.

## 0.1.0

- First release: 24 headless behaviours (see the README), the press and the value handle they are built from,
  `DesignLocalizations` for the words they and a look say by themselves, and spring motion that respects Reduce Motion.
- `host.dart`: the scaffold contract the look packages share (tabs, the shell's action, how a route is presented,
  preview frames, the media slot, English formats). It leaves the package in a later minor version.
- `inventory.dart`: the component checklist a design system answers, and the gallery that lists its answers.
- `alignment.dart`: the checks a design system's tests and review pages run on its screens: that its controls line
  up where they share a line, on Android, iOS and macOS, from their drawn pixels (`DesignAlignmentMatrix`,
  `DesignRowCheck`), that each label sits on the middle of its face (`DesignLabelCheck`), that a card's or a
  gallery section's contents start and end on shared lines (`DesignKeylineCheck`), that controls keep to their
  content's width on a wide screen (`DesignWidthCheck`), that no word breaks across lines
  (`DesignWordBreakCheck`) and nothing is cut (`DesignClipCheck`), and the sheets that draw them for review.
  `DesignKeylineRegion`, in the main library, marks a card or a section for them.
- `DesignControlBox` and `DesignTextEntryBox`: the layout that keeps a control or a text entry on its line.
- `DesignCapCenter`: a one-line label drawn with its capitals on the middle of its box.
