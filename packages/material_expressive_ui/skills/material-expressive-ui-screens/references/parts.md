# The parts of material_expressive_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `ExpressiveApp`: The app itself: the look in light and dark mode, page motion, snackbars. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 24 more.
- `ExpressivePageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `fullscreenDialog`.
- `ExpressiveNavItem`: One place of the app shell. First `icon`, `label`, without their names. Takes `selectedIcon`, `badge`, `enabled`.
- `ExpressiveAppBarAction`: One action of an app bar; what has no room goes into its menu. First `icon`, without its name. Needs `label`, `onPressed`.

## Buttons

All in [buttons.md](parts/buttons.md).

- `ExpressiveButton`: The common button in one of five kinds and five sizes.
- `ExpressiveOutlinedButton`: A button of middle weight, with an outline. Needs `child`. Takes `onPressed`, `busy`, `size`, `shape`, `icon`, `leading`, `trailingIcon`, `expand`.
- `ExpressiveTextButton`: The least of a page's buttons. Needs `child`. Takes `onPressed`, `busy`, `size`, `shape`, `icon`, `leading`, `trailingIcon`, `expand`.
- `ExpressiveFabMenu`: A floating button that opens into a few related acts. Needs `icon`, `items`. Takes `closeIcon`, `expanded`, `initiallyExpanded`, `onExpandedChanged`, `size`, `color`, `alignment`, `padded` and 4 more.
- `ExpressiveToggleButton`: A button that stays on or off. Needs `value`, `onChanged`, `label`. Takes `kind`, `size`, `shape`, `icon`, `colors`, `shapes`, `expand`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `ExpressiveChoiceGroup`: Large tiles to choose from, one or several. Needs `options`, `value`, `onChanged`.
- `ExpressiveChipRow`: Chips that flow onto more lines. Needs `children`. Takes `scrollable`, `padding`.
- `ExpressiveHoldToConfirm`: A button that fills while it is held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.

## Words and marks

All in [words-and-marks.md](parts/words-and-marks.md).

- `ExpressiveText`: Text in one of Material's type styles, plain or emphasized. First `data`, without its name. Takes `role`, `size`, `emphasized`, `color`, `textAlign`, `maxLines`, `overflow`, `softWrap` and 1 more.
- `ExpressiveIcon`: A Material symbol, filled when its part is chosen. First `icon`, without its name. Takes `selected`, `size`, `color`, `weight`, `grade`, `opticalSize`.
- `ExpressiveAmount`: Money, large or small. First `text`, without its name. Takes `size`, `color`, `was`.
- `ExpressiveLoadingIndicator`: The changing shape that shows a short wait. Takes `progress`, `contained`, `color`, `containerColor`.
- `ExpressiveMaterialShapeBorder`: One of Material's 35 shapes as the shape of a part. First `shape`, without its name. Takes `side`.
- `ExpressiveGrid`: A grid of cards that takes as many columns as fit. Needs `itemCount`, `itemBuilder`. Takes `columns`, `minItemWidth`, `spacing`, `childAspectRatio`, `itemHeight`, `padding`, `controller`, `shrinkWrap` and 1 more.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showExpressiveDialog`: Opens a dialog and waits for its answer. Needs `context`, `builder`. Takes `barrierDismissible`, `useRootNavigator`.
- `ExpressiveDialogAction`: One button of a dialog and the answer it gives. First `label`, without its name. Takes `onPressed`, `value`, `closesDialog`, `enabled`, `filled`, `isDestructiveAction`.

## Actions

- [Button](parts/button.md), `ExpressiveFilledButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `child`. Takes `onPressed`, `busy`, `size`, `shape`, `icon`, `leading`, `trailingIcon`, `expand`.
- [Icon button](parts/icon-button.md), `ExpressiveIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. First `icon`, without its name. Needs `onPressed`. Takes `size`, `width`, `shape`, `vibrant`, `tooltip`, `onLongPress`.
- [Floating action button](parts/floating-action-button.md), `ExpressiveFloatingActionButton`: A floating action button stays within reach while the page scrolls. Use it for the one thing people most often start on this screen, such as a new note. Needs `icon`, `onPressed`. Takes `size`, `color`, `lowered`, `tooltip`.
- [Button group](parts/button-group.md), `ExpressiveButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `children`. Takes `size`, `expand`, `weights`, `expandedRatio`.
- [Toolbar](parts/toolbar.md), `ExpressiveFloatingToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `expanded`, `axis`, `kind`, `leading`, `trailing`, `floatingActionButton`, `fabPosition`, `scrollBehavior` and 4 more.
- [Toggle group](parts/toggle-group.md), `ExpressiveToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `segments`, `value`, `onChanged`. Takes `label`, `kind`, `size`, `showLabels`, `selectFollowsFocus`.
- [Split button](parts/split-button.md), `ExpressiveSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. First `label`, without its name. Needs `onPressed`. Takes `icon`, `kind`, `size`, `menu`, `menuOpen`, `onMenuOpenChanged`, `menuLabel`, `trailingIcon`.
- [Slide to confirm](parts/slide-to-confirm.md), `ExpressiveSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `ExpressiveLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. First `text`, without its name. Needs `onPressed`.
- No keyboard key: Material draws no keyboard keys (shadcn's Kbd): a shortcut is a menu item's trailing text

## Inputs

- [Text field](parts/text-field.md), `ExpressiveTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `kind`, `rounded`, `tonal`, `labelText`, `label`, `labelPosition`, `alwaysMinimizeLabel` and 30 more.
- [Text area](parts/text-area.md), `ExpressiveTextArea`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `kind`, `rounded`, `tonal`, `labelText`, `label`, `labelPosition`, `alwaysMinimizeLabel` and 26 more.
- [Mentions](parts/mentions.md), `ExpressiveMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `ExpressiveSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `controller`, `hintText`, `leading`, `trailing`, `clearable`, `onChanged`, `onSubmitted`, `onEditingComplete` and 1 more.
- [Password field](parts/password-field.md), `ExpressivePasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `kind`, `labelText`, `hintText`, `helperText`, `errorText`, `enabled`, `hideOnBlur` and 7 more.
- [Input group](parts/input-group.md), `ExpressiveInputGroup`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `hintText`, `leading`, `trailing`, `enabled`, `isError`, `keyboardType`, `textInputAction` and 2 more.
- [One-time code](parts/one-time-code.md), `ExpressiveInputOtp`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `controller`, `kind`, `rounded`, `numeric`, `obscureText`, `enabled`, `isError` and 8 more.
- [Number field](parts/number-field.md), `ExpressiveNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `labelText`, `format`, `errorText`.
- [Money field](parts/money-field.md), `ExpressiveMoneyField`: A money field takes an amount in a currency, such as €1,250.00. Use it for a price, a rate or a budget. Needs `value`, `onChanged`. Takes `currencies`, `min`, `max`, `labelText`, `hintText`, `helperText`, `errorText`, `readOnly` and 5 more.
- [Phone field](parts/phone-field.md), `ExpressivePhoneField`: A phone field takes a phone number of any country and writes it as people there do. Use it where you call or text people, such as about a delivery. Needs `value`, `onChanged`. Takes `initialCountry`, `countries`, `topCountries`, `labelText`, `hintText`, `helperText`, `errorText`, `readOnly` and 4 more.
- [Select](parts/select.md), `ExpressiveSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `options`, `value`, `onChanged`. Takes `kind`, `rounded`, `tonal`, `labelText`, `hintText`, `leading`, `helperText`, `errorText` and 6 more.
- [Combobox](parts/combobox.md), `ExpressiveCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Needs `options`. Takes `onSelected`, `onChanged`, `onSubmitted`, `filter`, `controller`, `menuController`, `kind`, `rounded` and 15 more.
- [Multi-select](parts/multi-select.md), `ExpressiveMultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `options`, `values`, `onChanged`. Takes `labelText`, `hintText`, `maxValues`, `onCreate`, `isError`, `search`, `debounceDuration`.
- [Checkbox](parts/checkbox.md), `ExpressiveCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`. Takes `onChanged`, `tristate`, `isError`.
- [Checkbox group](parts/checkbox-group.md), `ExpressiveCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `labelText`, `helperText`, `errorText`, `required`, `isEnabled` and 2 more.
- [Radio group](parts/radio-group.md), `ExpressiveRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`, `value`. Takes `onChanged`, `contentPadding`, `errorText`.
- [Switch](parts/switch.md), `ExpressiveSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`. Takes `onChanged`, `checkedIcon`, `uncheckedIcon`.
- [Slider](parts/slider.md), `ExpressiveSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `onChangeStart`, `onChangeEnd`, `min`, `max`, `steps`, `size`, `centered`, `icon` and 2 more.
- [Range slider](parts/range-slider.md), `ExpressiveRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `start`, `end`, `onChanged`. Takes `onChangeEnd`, `min`, `max`, `steps`, `size`, `valueLabel`, `startSemanticLabel`, `endSemanticLabel` and 1 more.
- [Segmented control](parts/segmented-control.md), `ExpressiveSegmentedButton`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`, `onChanged`. Takes `kind`, `size`, `expand`.
- [Chips](parts/chips.md), `ExpressiveChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. First `label`, without its name. Takes `onPressed`, `selected`, `onDeleted`, `deleteLabel`, `icon`, `enabled`.
- [Filter editor](parts/filter-editor.md), `ExpressiveFilterEditor`: A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list. Use it above a list or a table with several facts about each item, where people look for something else each time. Needs `fields`, `filter`, `onChanged`. Takes `currentDate`, `words`.
- [Rating](parts/rating.md), `ExpressiveRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`. Takes `max`, `onChanged`, `size`.
- [File upload](parts/file-upload.md), `ExpressiveFileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `labelText`, `onBrowse`. Takes `helperText`, `browseLabel`, `dragging`, `errorText`, `files`, `onRemove`.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `ExpressiveDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Takes `selected`, `onChanged`, `firstDate`, `lastDate`, `selectableDayPredicate`, `firstYear`, `lastYear`, `initialMonth` and 10 more.
- [Date range picker](parts/date-range-picker.md), `ExpressiveDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Takes `start`, `end`, `onChanged`, `firstDate`, `lastDate`, `selectableDayPredicate`, `namedRanges`, `firstYear` and 9 more.
- [Month picker](parts/month-picker.md), `ExpressiveDockedDatePicker`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Takes `value`, `onChanged`, `label`, `firstDate`, `lastDate`, `selectableDayPredicate`, `currentDate`, `unit` and 6 more.
- [Time picker](parts/time-picker.md), `ExpressiveTimePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `controller`. Takes `vibrant`, `layout`, `autoSwitchToMinute`, `errorText`.
- [Time range picker](parts/time-range-picker.md), `ExpressiveTimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `label`, `supportingText`, `errorText`, `alwaysUse24HourFormat`.
- [Date-time picker](parts/date-time-picker.md), `ExpressiveDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `label`, `supportingText`, `errorText`, `initialTime`, `currentDate`, `selectableDayPredicate`, `firstDayOfWeek`, `alwaysUse24HourFormat`.
- [Inline calendar](parts/calendar.md), `ExpressiveCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `currentDate`, `selectableDayPredicate`, `initialMonth`, `unit`, `months`, `firstDayOfWeek` and 1 more.
- No wheel picker: Material has no wheel: a number takes ExpressiveScrollField (Compose's ScrollField), a word the select
- [Ruler picker](parts/ruler-picker.md), `ExpressiveRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `label`, `valueFormat`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `ExpressiveDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `label`, `valueFormat`, `tickCount`, `size` and 2 more.
- [Colour picker](parts/color-picker.md), `ExpressiveColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `value`, `onChanged`. Takes `showAlpha`, `showHex`, `areaHeight`.
- [Form field](parts/form-field.md), `ExpressiveFormField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Needs `child`. Takes `labelText`, `helperText`, `errorText`, `required`, `enabled`, `group`.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `ExpressiveAppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `subtitle`, `leading`, `actions`, `overflow`, `large`, `size`, `centered` and 2 more.
- [Bottom navigation bar](parts/navigation-bar.md), `ExpressiveNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Takes `itemPosition`, `arrangement`.
- [Navigation rail](parts/navigation-rail.md), `ExpressiveNavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Takes `header`, `expanded`.
- [Navigation drawer](parts/navigation-drawer.md), `ExpressiveNavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Takes `header`.
- [Tabs](parts/tabs.md), `ExpressiveTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`, `selectedIndex`, `onChanged`. Takes `variant`, `scrollable`, `edgePadding`.
- [Breadcrumbs](parts/breadcrumbs.md), `ExpressiveBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`. Takes `maxShown`.
- [Pagination](parts/pagination.md), `ExpressivePagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `page`, `pageCount`, `onChanged`. Takes `siblings`.
- [Table of contents](parts/table-of-contents.md), `ExpressiveContents`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `ExpressiveStepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `count`, `currentStep`. Takes `labels`, `labelBuilder`, `kind`.
- [Page indicator dots](parts/page-dots.md), `ExpressivePageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `pageCount`, `page`. Takes `onChanged`.
- [Menu bar](parts/menu-bar.md), `ExpressiveMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- No command palette: shadcn's command palette: Material searches with the search bar and its view (ExpressiveSearchBar)
- [App shell](parts/app-shell.md), `ExpressiveAppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `selectedIndex`, `onDestinationSelected`, `body`. Takes `showNavigation`, `action`.

## Containers

- [Card](parts/card.md), `ExpressiveCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `child`. Takes `variant`, `onPressed`, `onLongPress`, `padding`, `dragged`.
- [List row](parts/list-row.md), `ExpressiveListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `overline`, `subtitle`, `leading`, `trailing`, `onTap`, `onLongPress`, `enabled`, `dragged` and 1 more.
- [Grouped list](parts/grouped-list.md), `ExpressiveListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`. Takes `header`, `footer`, `segmented`, `divider`, `containerColor`.
- [Section header](parts/section-header.md), `ExpressiveSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. First `label`, without its name. Takes `trailing`.
- [Disclosure](parts/disclosure.md), `ExpressiveDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `overline`, `subtitle`, `leading`, `expanded`, `initiallyExpanded`, `onExpansionChanged`, `enabled`, `contentPadding` and 2 more.
- [Accordion](parts/accordion.md), `ExpressiveAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`, `headingLevel`, `header`, `containerColor`.
- [Table](parts/table.md), `ExpressiveTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `stackBelow`.
- [Data table](parts/data-table.md), `ExpressiveDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cellBuilder`. Takes `detailBuilder`, `selectable`, `onActivate`, `columnFlex`.
- [Data grid](parts/data-grid.md), `ExpressiveDataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`, `density`.
- [Divider](parts/divider.md), `ExpressiveDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `inset`, `vertical`.
- [Scroll area](parts/scroll-area.md), `ExpressiveScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `axis`, `alwaysShown`, `focusable`.
- [Resizable panels](parts/resizable-panels.md), `ExpressiveResizable`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `ExpressiveCarouselView`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `itemCount`, `itemBuilder`. Takes `preferredItemWidth`, `height`, `itemSpacing`, `padding`, `itemCorner`, `controller`, `onItemTap`, `minSmallItemWidth` and 1 more.
- [Reorderable list](parts/reorderable-list.md), `ExpressiveReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `itemCount`, `itemBuilder`, `onReorder`. Takes `segmented`, `containerColor`.
- [Board](parts/board.md), `ExpressiveBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- [Schedule](parts/schedule.md), `ExpressiveSchedule`: A schedule shows events by days and hours, as a calendar app does. Use it for meetings, bookings or shifts, which have a start and an end. Needs `events`, `slotOf`, `labelOf`. Takes `eventBuilder`, `selected`, `onEventPressed`, `onCreate`, `onMove`, `canMove`, `onDaysChanged`, `controller` and 7 more.
- [Animated rows](parts/animated-rows.md), `ExpressiveAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `ExpressiveSwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `leading`, `trailing`, `allowsFullSwipe`.
- [Pull to refresh](parts/pull-to-refresh.md), `ExpressiveRefreshIndicator`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`.
- No tree view: shadcn's tree; Material has none: a list or the navigation drawer's sections hold a hierarchy
- [Timeline](parts/timeline.md), `ExpressiveTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`. Takes `currentStep`.
- [Chat bubble](parts/chat-bubble.md), `ExpressiveMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `text`, `side`. Takes `position`, `author`, `timestamp`, `status`, `semanticText`, `time`, `onRetry`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `ExpressiveFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `ExpressiveArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `ExpressiveCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `ExpressiveSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `ExpressiveAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Needs `name`. Takes `image`, `icon`, `size`, `tone`, `shape`.
- [Avatar group](parts/avatar-group.md), `ExpressiveAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `members`. Takes `total`, `max`, `size`.
- [Count badge](parts/badge.md), `ExpressiveBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. Takes `label`, `child`.
- [Tag](parts/tag.md), `ExpressiveTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. First `label`, without its name. Takes `tone`, `icon`.
- [Media with fallback](parts/media.md), `ExpressiveMedia`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Takes `image`, `aspectRatio`, `fit`, `alignment`, `corner`, `placeholder`.
- [Empty state](parts/empty-state.md), `ExpressiveEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `icon`, `title`. Takes `body`, `actionLabel`, `onAction`.
- [Description list](parts/description-list.md), `ExpressiveDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `items`. Takes `dividers`.

## Overlays

- [Dialog](parts/dialog.md), `ExpressiveDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Takes `title`, `text`, `content`, `icon`, `actions`.
- [Bottom sheet](parts/bottom-sheet.md), `showExpressiveBottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. First `context`, without its name. Needs `builder`. Takes `skipPartiallyExpanded`, `useRootNavigator`.
- [Side sheet](parts/side-sheet.md), `ExpressiveSheet.show`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. First `context`, without its name. Needs `builder`. Takes `title`, `actions`, `edge`, `width`, `useRootNavigator`.
- No action sheet: iOS's action sheet: Material lists a context's actions in a modal bottom sheet (showExpressiveBottomSheet)
- [Popover](parts/popover.md), `ExpressivePopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `content`. Takes `child`, `builder`, `trigger`, `position`, `padding`, `label`, `controller`.
- No hover card: shadcn's hover card; Material has none: a rich tooltip carries what one would
- [Tooltip](parts/tooltip.md), `ExpressiveTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `position`, `persistent`, `controller`.
- [Tour](parts/tour.md), `ExpressiveTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`, `width`.
- [Image viewer](parts/image-viewer.md), `ExpressiveThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `ExpressiveMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Takes `groups`, `entries`, `child`, `builder`, `trigger`, `vibrant`, `position`, `label` and 5 more.
- [Toast or snackbar](parts/toast.md), `showExpressiveSnackBar`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `actionLabel`, `onAction`, `withDismissAction`, `actionOnNewLine`, `duration`.
- [Banner](parts/banner.md), `ExpressiveBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `message`. Takes `title`, `icon`, `actions`, `tone`.

## Feedback

- [Linear progress](parts/linear-progress.md), `ExpressiveLinearProgressIndicator`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Takes `value`, `wavy`, `expand`, `color`, `trackColor`.
- [Circular progress](parts/circular-progress.md), `ExpressiveCircularProgressIndicator`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `value`, `wavy`, `color`, `trackColor`.
- [Skeleton](parts/skeleton.md), `ExpressiveSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Needs `height`. Takes `width`, `corner`.
- [Status view](parts/status-view.md), `ExpressiveStatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Takes `message`.
- [Work mark](parts/work-mark.md), `ExpressiveWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`.
- [Swap](parts/swap.md), `ExpressiveSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `ExpressiveMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `label`, `value`, `limit`. Takes `note`, `format`, `wavy`.

## Charts

- [Line chart](parts/line-chart.md), `ExpressiveLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `points`. Takes `highlight`, `aspectRatio`, `domain`, `labels`, `span`, `ticks`, `emptyLabel`, `band` and 6 more.
- [Bar chart](parts/bar-chart.md), `ExpressiveBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `points`. Takes `highlight`, `aspectRatio`, `target`, `loading`, `tooltip`, `interaction`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `ExpressiveAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `points`. Takes `highlight`, `aspectRatio`, `target`, `loading`, `tooltip`, `interaction`, `showTableToggle`, `labelHeader`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `ExpressiveScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `height`, `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged`, `onShowTable` and 1 more.
- [Pie or donut chart](parts/pie-chart.md), `ExpressivePieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `points`. Takes `centerValue`, `centerLabel`, `aspectRatio`, `loading`, `interaction`, `showTableToggle`, `labelHeader`.
- [Heatmap](parts/heatmap.md), `ExpressiveHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `formatValue`, `highlight`, `legend`, `semanticSummary`, `emptyLabel` and 3 more.
- [Gauge](parts/gauge.md), `ExpressiveGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `tickCount` and 2 more.
- [Sparkline](parts/sparkline.md), `ExpressiveSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `points`. Takes `aspectRatio`, `color`.
- [Stat tile](parts/stat-tile.md), `ExpressiveStat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `format`, `fractionDigits`, `supporting`, `trend`, `icon`, `size`, `emphasized`, `crossAxisAlignment` and 6 more.
- [Counter](parts/counter.md), `ExpressiveCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. First `value`, without its name. Needs `style`. Takes `format`, `fractionDigits`, `semanticsLabel`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
