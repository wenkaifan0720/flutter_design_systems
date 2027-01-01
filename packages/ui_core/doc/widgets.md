# Every widget

What ui_core has, with the classes to use and Flutter's nearest widget. Each class's documentation has an example. They
are built from `RawButton`, which gives any widget a tap, focus, hover and semantics, and from `RawValueHandle`, for a
value that is dragged or changed with the keyboard.

| Widget | Class | Flutter's nearest |
|---|---|---|
| Anchored overlay (popover, menu surface) | `RawPopover` | `RawMenuAnchor` |
| A list or a route opened from inside a popover, which leaves it open | `RawPopoverTapRegion`, `RawPopover.stayOpenWhile` | `TapRegion` |
| Calendar | `RawCalendarDatePicker`, `RawCalendarController` | `CalendarDatePicker` |
| Carousel | `RawCarousel`, `RawCarouselController` | `CarouselView`, `CarouselController` |
| Chat message (runs of one sender, its status as text, a retry) | `RawChatMessage` | (none) |
| Colour picker | `RawColorPicker`, `RawColorArea`, `RawColorSlider` | |
| Combobox | `RawCombobox` | `RawAutocomplete` |
| Select (one of fixed options, in a popover, a sheet or a wheel) | `RawSelect`, `RawSelectPresentation`, `RawSelectOpenPlace` | `DropdownMenu`, `DropdownButton` |
| Opening a select of your own from the keyboard (arrows, letters, Alt with an arrow) | `RawSelectKeys` | (none) |
| A button that says whether what it opens is open | `RawOpener` | (none) |
| A menu in a route of your own, for a screen reader in a browser | `RawMenuSemantics` | (none) |
| The name of a dialog or a sheet of your own, for a screen reader | `RawPageSemantics` | (none) |
| The name and the value of a widget that is no control, such as a ring or a chart | `RawValueSemantics` | `Semantics.value` |
| Command palette | `RawCommandPalette`, `showRawCommandPalette` | |
| Data table | `RawDataTable`, `RawDataTableController` | `DataTable` |
| Disclosure and accordion | `RawDisclosure`, `RawAccordion` | `ExpansionTile`, `ExpansionPanelList` |
| Checkbox group (a fieldset's checkboxes, a parent that checks them all) | `RawCheckboxGroup` | (none) |
| Filter: conditions people put together | `RawFilterEditor`, `RawFilter` | (none) |
| Form field | `RawInputDecorator`, `RawForm`, `RawFormField` | `InputDecorator`, `Form` |
| Schedule (events by days, hours, weeks, months and people, of any type; keys go from event to event) | `RawSchedule`, `RawScheduleView`, `RawScheduleSlot` | (none) |
| Wizard (a form in steps: each is checked on its own, one can be skipped or depend on an answer, Back goes a step back) | `RawWizard`, `RawWizardStep` | `Stepper` |
| Text field | `RawTextField`, `RawTextFormField`, `RawTextFieldHint` | `TextField`, `TextFormField` |
| A text field's selection handles, menu and magnifier | `RawTextSelectionControls`, `RawTextSelectionMenu`, `RawTextSelectionMenuBar`, `RawTextSelectionMenuControl`, `RawTextMagnifier` | `TextSelectionControls`, `AdaptiveTextSelectionToolbar`, `TextMagnifier` |
| Escape clears a search field | `RawEscapeClears` | (none) |
| Input group | `RawInputGroup` | |
| Menu bar | `RawMenuBar` | `MenuBar` |
| One-time code | `RawOtpField` | |
| Pagination (page buttons, back and next, gaps) | `RawPagination`, `RawPageWindow` | (none) |
| Password reveal | `RawPasswordReveal` (`peek` for a button that is held), `RawPasswordPeek` | |
| Progress and meter | `RawProgress`, `RawProgressSemantics`, `RawMeter` | `LinearProgressIndicator`, `CircularProgressIndicator` |
| Gauge (a meter on an arc, its angles and ticks) | `RawGauge` | (none) |
| Stat (a number, its change as text, good or bad news; its units and footnote, a row aligned on the numbers, all in one size) | `RawStat`, `RawStatValue`, `RawStatGroup` | (none) |
| Pull to refresh | `RawRefreshIndicator` | `RefreshIndicator` |
| Range slider | `RawRangeSlider` | `RangeSlider` |
| Escape takes back the drag of a slider or a dial of your own | `RawDragEscape` | (none) |
| Slider | `RawSlider`, `RawSliderInteraction` | `Slider`, `SliderInteraction` |
| Switch (a finger or a mouse pushes its thumb; the press is `RawButton`'s) | `RawSwitchDrag`, `RawSwitchThumb` | `Switch` |
| Ruler and dial pickers (a value on a scrolling scale or round an arc, a slider's keyboard) | `RawRulerPicker`, `RawDialPicker` | (none) |
| Reorderable list | `RawReorderableList` | `ReorderableListView` |
| A list's row that presses, with a control of its own at its end | `RawListRow` | `ListTile` |
| A row's text with a value or a control at its end, or under it where there is no room | `RawBesideOrUnder` | `OverflowBar` |
| The rows of a list or the cards of a grid chosen by keys, letters and clicks, one or several, by drawing over them (`editing`) and by a frame round them (`frameBuilder`) | `RawListSelection`, `RawListSelectionItem`, `RawListSelectionItemDetails` | (none) |
| An index of letters at a list's side | `RawListIndex`, `RawListIndexMark` | (none) |
| A list that goes to a row by its index, opens at one and knows the rows in sight; rows of any height, and those in between aren't built | `RawSliverList`, `RawListController`, `RenderRawSliverList` | `SliverList` |
| A label's letters drawn whole where it ends in an ellipsis | `RawWholeLetters` | `Text` |
| Scroll area | `RawScrollArea` | `RawScrollbar` |
| Side sheet | `RawSideSheetRoute` | |
| Split button | `RawSplitButton` | |
| Split view | `RawSplitView` | |
| Panels that people arrange, in groups with tabs that they move, make wider and close | `RawDockView`, `RawDockLayout`, `RawDockPanel` | (none) |
| Swipe actions | `RawSwipeActions`; `RawSwipeActionsSemantics` inside a row's own semantics node | `Dismissible` |
| Tag input | `RawTagInput` | `InputChip` |
| Toasts | `RawToaster` | `ScaffoldMessenger` |
| A bar toasts keep clear of | `RawToasterKeepClear` | `Scaffold.bottomNavigationBar` |
| Toggle group | `RawSegmentedButton` | `SegmentedButton` |
| Toolbar (one tab stop, arrow keys between its controls, a "More" for what does not fit, by rank or from the end) | `RawToolbar`, `RawToolbarOverflow` | (none) |
| Radio group | `RawRadioGroupTraversal`, inside Flutter's `RadioGroup`, round its `RawRadioButton`s | `RadioGroup` |
| Radio button (drawn by the design system, its focus shown after a key alone) | `RawRadioButton` | `RawRadio` |
| Tree, its nodes put in another place by dragging | `RawTree`, `RawTreeController` | `TreeSliver` |
| Blurs and shadows drawn once ahead, so that the first touch doesn't wait for them (on the web) | `RawDrawAhead` | `ShaderWarmUp` |
| Gradients a browser builds quickly (on the web) | `RawLinearGradient`, `RawRadialGradient`, `RawSweepGradient`, `RawGradient`, `RawGradientHost` | `LinearGradient`, `RadialGradient`, `SweepGradient` |
| Haptics | `RawHaptics`, `RawHapticsScope` | `HapticFeedback` |
| A theme whose widgets measure their text again when a font arrives (on the web, after the first frame) | `RawRebuildWhenSystemFontsChangeMixin` | `RelayoutWhenSystemFontsChangeMixin` |
| The platform the widgets behave as (a preview's, a test's) | `RawPlatformScope` | `ThemeData.platform` |
| The user's wish for solid surfaces or stronger contrast, where Flutter doesn't tell it | `RawSystemSettings` | `MediaQuery.highContrastOf` |
| A status-bar tap scrolls the screen to its top (iOS, macOS) | `RawStatusBarScrollToTop` | `Scaffold`'s |
| Page Up, Page Down, Home and End scroll the page, in a browser Space and the arrow keys too, and on macOS and iOS Command with Up or Down | `RawPageKeys` | `ScrollIntent` |
| Overlay padding (a design system's bars that a surface keeps clear of) | `RawPopoverPadding` | `MediaQuery.padding` |
| Scroll padding (how much of a list the bars over it cover, at rest, once scrolled and now) | `RawScrollPadding` | `MediaQuery.padding` |
| An overlay that asks before it opens or closes (`onOpenChangeRequested`) | `RawOpenChangeRequest`, `RawOpenChangeReason` | `PopScope` |
| Context menu | `RawContextMenu` | `ContextMenuController` |
| A menu that is a route of its own, which Tab leaves | `RawMenuRoute` | `PopupRoute` |
| A row of a menu that a design system builds itself in a `RawPopover` | `RawMenuRow` | `MenuItemButton` |
| A row of such a menu that opens a menu beside it | `RawSubmenuRow` | `SubmenuButton` |
| A typed letter goes to a row of a menu or a list of your own | `RawTypeToFind`, `RawTypedLetters` | `DropdownMenu`'s |
| Tooltip | `RawTooltipFocusTrigger`, `RawTooltipPlacement`, `RawTooltipContent` and `RawTooltipSemantics`, with Flutter's `RawTooltip` | `Tooltip` |
| Shortcut label (in a menu row) | `rawShortcutLabel`, `rawShortcutKeys` | `MenuItemButton`'s |
| Bottom sheet | `RawBottomSheetRoute`, `RawBottomSheetController`, `RawBottomSheetDragHandle` | `ModalBottomSheetRoute`, `DraggableScrollableSheet` |
| Full-screen sheet | `RawSheetRoute` | `PageRoute` |
| Dialog and alert | `RawModalDialogRoute`, `RawAlertDialog` | `DialogRoute`, `AlertDialog` |
| Over the on-screen keyboard | `RawAboveKeyboard` | `Dialog`'s `insetPadding` |
| A panel whose top stays as its list gets shorter | `RawSteadyAlign` | `Align` |
| A title, content that scrolls and buttons (a dialog's, a sheet's) | `RawScrollingBody` | `AlertDialog.scrollable` |
| Swipe actions, from outside | `RawSwipeActionsController` | |
| More for a screen reader to do with a control, such as its menu or a swipe of your own | `RawControlActions` | `Semantics.customSemanticsActions` |
| Something that goes on while a button is held, such as a recording | `RawHoldRegion` | `GestureDetector`'s long press |
| Tabs | `RawTabController`, `RawTabBar`, `RawTabBarView`; `RawTabGroup<T>`, `RawTabGroupTab<T>` round tabs the caller lays out | `TabController`, `TabBar`, `TabBarView` |
| Tabs that open, close and move, such as documents | `RawTabStrip<T>` | |
| A group's arrows (one tab stop) | `RawRovingFocusGroup`, `RawRovingFocusItem`, `RawRovingFocusIntent` | `RadioGroup`'s, `TabBar`'s |
| A control of your own in a toolbar that uses the arrow keys itself, such as a dial | `RawArrowKeyControl` | (none) |
| Tab goes through a page to its end before its footer | `RawReadingOrderTraversalPolicy` | `ReadingOrderTraversalPolicy` |
| Tab to a control the page has been scrolled away from | `rawFocusInView`, a policy's `requestFocusCallback` | `FocusTraversalPolicy.defaultTraversalRequestFocusCallback` |
| Adaptive shell (a bar, a rail, a sidebar or a header) | `RawAdaptiveShell`, `RawWindowSizeClass`, `RawNavigationMode` | `NavigationBar`, `NavigationRail`, `NavigationDrawer` |
| The same keys and tabs for a bar, a rail or a sidebar without the shell | `RawNavigationGroup`, `RawNavigationItem`, `RawNavigationItemDetails`, `RawNavigationSafeArea` | |
| List and detail | `RawListDetail` | |
| Wheel picker | `RawPicker`, `RawPickerColumn` | `CupertinoPicker` |
| Dialog and sheet actions | `RawActionBar` | `OverflowBar` |
| Date and time fields | `RawDateField`, `RawTimeField`, `RawTimeOfDay` | `InputDatePickerFormField`, `TimeOfDay` |
| Date-time picker (a day and a time, one commit) and field | `RawDateTimePicker`, `RawDateTimeField` | (none) |
| Tour (a spotlight and a card per step over a screen; focus, Escape, step n of m) | `RawTour`, `RawTourStep`, `RawTourBarrier` | (none) |
| Number field | `RawNumberField` | `TextField` with `keyboardType: number` |
| Rating | `RawRating` | (none) |
| Charts (picked by pointer and keyboard, upright or as bars in rows; `RawChartInteraction` leaves a card's taps to the card) | `RawChart`, `RawPieChart`, `RawChartTable`, `RawChartBounds`; `RawLinearScale`, `RawTimeScale`, `RawBandScale` | (none) |
| Heatmap (a grid of values as colour, picked by pointer and keyboard) | `RawHeatmap` | (none) |
| Text or an icon that changes in place, its width following | `RawSwap` | `AnimatedSwitcher` |
| Rows that come, go and move over | `RawAnimatedRows` | `AnimatedList` |
| A number that rolls to the next | `RawCounter` | (none) |
| Text that comes in pieces, what is there never moving | `RawArrivingText`, `RawArrivalPainter` | (none) |
| A list that stays at its newest row until the reader scrolls away | `RawFollowEnd` | (none) |
| A mark for work: waiting, working, needs you, paused, done, failed | `RawWorkMark`, `RawWorkState` | (none) |
| Lines of code: numbers, additions, removals, copying | `RawCodeBlock`, `RawCodeLine` | (none) |
| A recording as bars, played or made | `RawSoundBars` | (none) |
| The controls of a player of video or sound, and its line | `RawPlayerControls`, `RawPlayback`, `RawPlayerLine` | (none) |
| A step that takes a slide or a hold | `RawSlideToConfirm`, `RawHoldToConfirm` | (none) |
| Mentions and commands in a text field | `RawMentions`, `RawMentionsController` | (none) |
| Enter sends a message, Shift+Enter starts a line | `RawEnterToSend` | (none) |
| A message field that stays whole in view as it grows, its send button too | `RawWholeInView` | `TextField.scrollPadding` |
| A picture that opens out of its small one | `RawThumbnail`, `RawImageViewerRoute` | `Hero`, `InteractiveViewer` |
| A picture that people crop, turn and zoom, such as a portrait for an account; the part as a value, and the picture cut to it | `RawImageCropper`, `RawImageCrop`, `RawCroppedImage` | `InteractiveViewer` |
| A board of cards in columns | `RawBoard` | `Draggable`, `DragTarget` |
| Dragging from any place of a page to another, such as a card into a folder, also with the keyboard and a screen reader | `RawDragArea`, `RawDraggable`, `RawDragTarget` | `Draggable`, `DragTarget` |
| Places for things that are moved or made longer, such as the events of a schedule | `RawDragPlaces`, `RawDragHandle` | (none) |
| A meter with several colours | `RawPartsMeter` | (none) |
| Chips and tags under the minimum tap target | `RawChipGroup` | `Wrap` |
| A palette's colours (readable tones, a filled control's colour and foreground, tinted backgrounds) | `RawPalette`, `RawAccentRule`, `RawNeutralTones`, `RawHct` | `ColorScheme.fromSeed` |
| A design system's named palettes, for an app's palette picker | `RawNamedPalette` | (none) |
