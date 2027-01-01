# The parts of minimal_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `MinimalApp`: The app itself: Minimal in light and dark mode, page transitions, toasts. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers` and 22 more.
- `MinimalScaffold`: Every page: its top bar, its body, its footer for the page's buttons. Needs `body`. Takes `topBar`, `footer`, `floating`, `scroll`, `padding`, `fullBleed`, `maxWidth`.
- `MinimalPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `requestFocus`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`, `barrierDismissible`.
- `MinimalNavItem`: One of the main pages in the app shell. First `icon`, `label`, without their names.
- `MinimalSection`: A section of a page with its small heading, for what isn't a list. Needs `title`, `child`. Takes `count`, `actionLabel`, `onAction`, `gutter`.
- `RawDragArea`: The part of a page in which rows, cards and folders are dragged from one place to another. Needs `child`. Takes `selected`, `useRootOverlay`, `motion`.
- `RawDraggable`: Something of your own that can be dragged in a RawDragArea. Needs `data`, `label`, `builder`. Takes `feedbackBuilder`, `edges`, `onPressed`.
- `RawDragTarget`: A place of your own that takes what is dragged, such as a bin. Needs `label`, `onAccept`, `builder`. Takes `onWillAccept`, `onOpen`.
- `MinimalActionBar`: A bar at the bottom of a page, with a total or a count beside the main action. Takes `label`, `summary`, `detail`, `summaryContent`, `action`, `onPressed`, `busy`, `busyLabel` and 1 more.
- `MinimalLayout`: The widths the layout changes at, and how wide a page's content gets.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `MinimalForm`: The fields of a form, checked together when it is sent. Needs `child`. Takes `onSubmitted`.
- `MinimalTextFormField`: A text field that is checked in a MinimalForm. Takes `controller`, `initialValue`, `validator`, `onSaved`, `onChanged`, `onFieldSubmitted`, `autovalidateMode`, `labelText` and 17 more.
- `MinimalFormSection`: Form rows under a small heading and a line, without a card. Needs `children`. Takes `title`, `footer`.
- `MinimalFormRow`: A setting or a form row: a label with its control at the end. Needs `label`. Takes `trailing`, `onPressed`, `icon`.
- `MinimalInputRow`: A text field inside a row of a form. Needs `labelText`. Takes `controller`, `hintText`, `errorText`, `onChanged`, `onSubmitted`, `keyboardType`, `textInputAction`, `enabled` and 5 more.
- `MinimalSelectionGroup`: One choice out of a few, as rows with a line between them. Needs `value`, `onChanged`, `children`. Takes `padding`.
- `MinimalChoiceRow`: One option of a MinimalSelectionGroup. Needs `value`, `title`. Takes `subtitle`, `leading`, `content`, `enabled`.
- `MinimalPropertyBar`: The properties of a new thing (due, priority, project) as small buttons in a row. Needs `pills`.
- `MinimalPropertyPill`: One property of a MinimalPropertyBar. Needs `icon`, `label`. Takes `name`, `hasValue`, `mono`, `onPressed`, `items`.
- `MinimalFilterBar`: The filters above a list, in one row. Needs `children`. Takes `trailing`, `divider`, `padding`.
- `MinimalMetaRow`: Small facts about one thing, on one line. Needs `middle`. Takes `leading`, `leadingWidth`, `trailing`, `spacing`.

## Marks and figures

All in [marks-and-figures.md](parts/marks-and-figures.md).

- `MinimalStatRow`: Statistics side by side, equally high. Needs `children`.
- `MinimalStatusBadge`: The status of a record, as a small label with a border and a dot. First `label`, without its name. Takes `tone`, `dot`.
- `MinimalPriorityIcon`: How urgent a piece of work is, as three bars. First `priority`, without its name. Takes `size`, `onPressed`.
- `MinimalSegmentBar`: A count out of a small whole. Needs `value`, `total`. Takes `tone`, `label`, `labelWidth`, `showPercent`.
- `MinimalFormat`: Money, days and times, in the format of the app's language.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showMinimalDialog`: Opens a dialog and waits for its answer. First `context`, without its name. Needs `builder`. Takes `isAlert`, `barrierDismissible`, `useRootNavigator`.
- `MinimalComposer`: The field a message is written in, growing line by line. Takes `controller`, `hintText`, `onSend`, `sendOnEnter`, `onAttach`, `onVoice`, `onDictate`, `onStop` and 10 more.
- `MinimalHoldToConfirm`: A button that fills while it is held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.

## Actions

- [Button](parts/button.md), `MinimalButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `child`. Takes `onPressed`, `variant`, `size`, `icon`, `expand`, `busy`.
- [Icon button](parts/icon-button.md), `MinimalIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. First `icon`, without its name. Takes `onPressed`, `variant`, `size`, `selected`.
- No floating action button: A floating action button is Material vocabulary; Minimal puts the page's one action in its top bar or a primary MinimalButton.
- [Button group](parts/button-group.md), `MinimalButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `items`. Takes `expand`.
- [Toolbar](parts/toolbar.md), `MinimalToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `direction`, `overflowBuilder`.
- [Toggle group](parts/toggle-group.md), `MinimalToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `items`, `selected`. Takes `onSelectionChanged`, `multiSelectionEnabled`, `emptySelectionAllowed`, `small`, `outlined`.
- [Split button](parts/split-button.md), `MinimalSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. First `label`, without its name. Needs `onPressed`, `actions`. Takes `variant`, `size`, `icon`, `menuLabel`.
- [Slide to confirm](parts/slide-to-confirm.md), `MinimalSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `MinimalLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. First `label`, without its name. Takes `onPressed`, `external`, `textStyle`.
- [Keyboard key](parts/keyboard-key.md), `MinimalKbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `keyLabel`, without its name.

## Inputs

- [Text field](parts/text-field.md), `MinimalTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `labelText`, `label`, `hintText`, `hint`, `errorText`, `error`, `icon`, `controller` and 28 more.
- [Text area](parts/text-area.md), `MinimalTextArea`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `errorText`, `error` and 7 more.
- [Mentions](parts/mentions.md), `MinimalMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- [Search field](parts/search-field.md), `MinimalSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `hintText`, `presentation`, `controller`, `onChanged`, `onSubmitted`, `onEditingComplete`, `enabled`, `showCancel` and 7 more.
- [Password field](parts/password-field.md), `MinimalPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `errorText`, `error` and 7 more.
- [Input group](parts/input-group.md), `MinimalInputGroup`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `labelText`, `hintText`, `helperText`, `errorText`, `controller`, `prefixText`, `suffixText`, `leading` and 8 more.
- [One-time code](parts/one-time-code.md), `MinimalInputOtp`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `groupSize`, `labelText`, `errorText`, `onChanged`, `onCompleted`, `onSubmitted`, `inputFormatters` and 4 more.
- [Number field](parts/number-field.md), `MinimalNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `min`, `max`. Takes `step`, `onChanged`, `labelText`, `format`, `unit`, `errorText`, `invalid`.
- [Money field](parts/money-field.md), `MinimalMoneyField`: A money field takes an amount in a currency, such as €1,250.00. Use it for a price, a rate or a budget. Needs `value`. Takes `currencies`, `min`, `max`, `onChanged`, `labelText`, `hintText`, `helperText`, `errorText` and 3 more.
- [Phone field](parts/phone-field.md), `MinimalPhoneField`: A phone field takes a phone number of any country and writes it as people there do. Use it where you call or text people, such as about a delivery. Needs `value`. Takes `initialCountry`, `onChanged`, `labelText`, `hintText`, `helperText`, `errorText`, `required`, `textInputAction`.
- [Select](parts/select.md), `MinimalSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `labelText`, `value`, `options`. Takes `label`, `onChanged`, `presentation`, `hintText`, `hint`, `icon`, `errorText`, `invalid`.
- [Combobox](parts/combobox.md), `MinimalCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Takes `options`, `search`, `debounceDuration`, `displayStringForOption`, `value`, `onSelected`, `requireSelection`, `labelText` and 7 more.
- [Multi-select](parts/multi-select.md), `MinimalMultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`. Takes `onChanged`, `options`, `search`, `debounceDuration`, `displayStringForOption`, `onCreate`, `maxTags`, `labelText` and 4 more.
- [Checkbox](parts/checkbox.md), `MinimalCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `size`, `invalid`, `mixed`.
- [Checkbox group](parts/checkbox-group.md), `MinimalCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `labelText`, `helperText`, `errorText`, `required`, `isEnabled` and 2 more.
- [Radio group](parts/radio-group.md), `MinimalRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`, `value`. Takes `onChanged`, `direction`, `errorText`, `invalid`.
- [Switch](parts/switch.md), `MinimalSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`. Takes `onChanged`, `label`, `showLabel`.
- [Slider](parts/slider.md), `MinimalSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`. Takes `label`, `onChanged`, `onChangeEnd`, `min`, `max`, `divisions`, `valueLabel`, `format` and 5 more.
- [Range slider](parts/range-slider.md), `MinimalRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `label`, `values`. Takes `min`, `max`, `onChanged`, `onChangeEnd`, `divisions`, `minGap`, `format`, `unit` and 1 more.
- [Segmented control](parts/segmented-control.md), `MinimalSegmentedButton`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`. Takes `onChanged`, `small`, `expand`.
- [Chips](parts/chips.md), `MinimalChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. First `label`, without its name. Takes `selected`, `onPressed`, `icon`, `leading`, `count`.
- [Filter editor](parts/filter-editor.md), `MinimalFilterEditor`: A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list. Use it above a list or a table with several facts about each item, where people look for something else each time. Needs `fields`, `filter`, `onChanged`. Takes `currentDate`, `words`.
- [Rating](parts/rating.md), `MinimalRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`. Takes `onChanged`, `max`, `size`, `allowClear`.
- [File upload](parts/file-upload.md), `MinimalFileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `title`. Takes `link`, `hint`, `onBrowse`, `dragOver`, `files`, `onRemove`, `errorText`, `invalid`.
- [Date picker](parts/date-picker.md), `MinimalDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `labelText`. Takes `value`, `hintText`, `onChanged`, `mode`, `presentation`, `firstDate`, `lastDate`, `selectable` and 6 more.
- [Date range picker](parts/date-range-picker.md), `MinimalDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `labelText`, `hintText`, `currentDate`, `firstWeekday`, `selectable`, `namedRanges` and 2 more.
- [Time picker](parts/time-picker.md), `MinimalTimePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `labelText`, `value`. Takes `onChanged`, `wheel`, `use24HourFormat`, `confirmSelection`, `icon`, `errorText`, `invalid`.
- [Date-time picker](parts/date-time-picker.md), `MinimalDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `labelText`, `value`, `onChanged`, `firstDate`, `lastDate`. Takes `initialTime`, `helperText`, `errorText`, `currentDate`, `selectable`, `use24HourFormat`.
- [Inline calendar](parts/calendar.md), `MinimalCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `currentDate`, `months`, `firstWeekday`, `selectable`.
- No wheel picker: A wheel picker is an iOS idiom; Minimal chooses from a MinimalSelect, a MinimalCombobox or a MinimalCommand, and a time from a MinimalTimePicker.
- [Ruler picker](parts/ruler-picker.md), `MinimalRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `label`, `valueFormat`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `MinimalDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `label`, `valueFormat`, `tickCount`, `size` and 2 more.
- [Colour picker](parts/color-picker.md), `MinimalColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `value`. Takes `onChanged`, `showAlpha`, `swatches`, `areaHeight`.
- [Form field](parts/form-field.md), `MinimalFormField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Needs `child`. Takes `labelText`, `helperText`, `errorText`, `required`, `enabled`, `group`.
- [Wizard](parts/wizard.md), `MinimalWizard`: A wizard is a form in steps. Each step has its own fields, and the steps stand above them. Use it for a form that is too long to look over at once, or whose questions depend on earlier answers. Needs `steps`, `onFinished`. Takes `finishLabel`, `step`, `onStepChanged`, `errorMessage`, `confirmLeave`, `onLeave`.

## Navigation

- [App bar](parts/app-bar.md), `MinimalAppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `subtitle`, `parent`, `leading`, `actions`, `large`, `titleTrailing`.
- [Bottom navigation bar](parts/navigation-bar.md), `MinimalNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `items`, `selectedIndex`. Takes `onDestinationSelected`, `action`, `onAction`, `actionLabel`, `actionAccent`, `actionKey`.
- [Navigation rail](parts/navigation-rail.md), `MinimalNavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `destinations`, `selectedIndex`. Takes `onDestinationSelected`, `leading`, `trailing`.
- [Navigation drawer](parts/navigation-drawer.md), `MinimalNavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `sections`, `selectedIndex`. Takes `onDestinationSelected`, `header`, `footer`, `width`.
- [Tabs](parts/tabs.md), `MinimalTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`. Takes `selectedIndex`, `onChanged`, `controller`, `icons`, `counts`, `padding`.
- [Breadcrumbs](parts/breadcrumbs.md), `MinimalBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `crumbs`.
- [Pagination](parts/pagination.md), `MinimalPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `page`, `pageCount`. Takes `onPageChanged`, `siblings`.
- [Step progress](parts/step-progress.md), `MinimalStepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `steps`, `current`. Takes `onStepPressed`, `labelBuilder`.
- [Page indicator dots](parts/page-dots.md), `MinimalPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `pageCount`, `page`. Takes `onPageChanged`, `position`.
- [Menu bar](parts/menu-bar.md), `MinimalMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- [Command palette](parts/command-palette.md), `MinimalCommand`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. Needs `actions`. Takes `onSelected`, `hintText`, `initialQuery`, `emptyTitle`.
- [App shell](parts/app-shell.md), `MinimalAppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `selectedIndex`, `onDestinationSelected`, `body`. Takes `action`, `header`, `sidebarWidth`, `extended`, `onExtendedChanged`.

## Containers

- [Card](parts/card.md), `MinimalCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `child`. Takes `padding`, `onPressed`, `treatment`, `selected`.
- [List row](parts/list-row.md), `MinimalListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `subtitle`, `below`, `icon`, `iconColor`, `leading`, `leadingWidth`, `trailing`, `meta` and 10 more.
- [Grouped list](parts/grouped-list.md), `MinimalListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`. Takes `dividers`, `gutter`, `inset`.
- [Section header](parts/section-header.md), `MinimalSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. First `label`, without its name. Takes `count`, `trailing`, `leading`, `expanded`, `onExpansionChanged`, `padding`.
- [Disclosure](parts/disclosure.md), `MinimalDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `subtitle`, `icon`, `initiallyExpanded`, `expanded`, `onExpansionChanged`, `padding`, `value`, `headingLevel` and 1 more.
- [Accordion](parts/accordion.md), `MinimalAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`, `headingLevel`.
- [Table](parts/table.md), `MinimalTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `onRowPressed`, `sortColumn`, `sortAscending`, `onSort`, `emptyLabel`, `minWidth`.
- [Data table](parts/data-table.md), `MinimalDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `rows`, `columns`. Takes `rowKey`, `pageSize`, `query`, `filter`, `selectable`, `onSelectionChanged`, `onRowActivated`, `detailBuilder`.
- [Data grid](parts/data-grid.md), `MinimalDataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`.
- [Divider](parts/divider.md), `MinimalDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `label`, `indent`, `endIndent`, `space`.
- [Scroll area](parts/scroll-area.md), `MinimalScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `child`. Takes `controller`, `axis`, `height`, `width`, `alwaysShown`, `shape`, `padding`.
- [Resizable panels](parts/resizable-panels.md), `MinimalResizable`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`, `handle`.
- [Carousel](parts/carousel.md), `MinimalCarouselView`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `children`. Takes `height`, `viewportFraction`, `loop`, `autoplay`, `initialPage`, `controller`, `onPageChanged`, `showControls`.
- [Reorderable list](parts/reorderable-list.md), `MinimalReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`, `itemBuilder`. Takes `keyOf`, `feedbackBuilder`, `dragWithMouse`, `shrinkWrap`, `controller`.
- [Board](parts/board.md), `MinimalBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `feedbackBuilder`, `onActivate`, `columnWidth`, `padding`, `controller`.
- [Schedule](parts/schedule.md), `MinimalSchedule`: A schedule shows events by days and hours, as a calendar app does. Use it for meetings, bookings or shifts, which have a start and an end. Needs `events`, `slotOf`, `labelOf`. Takes `eventBuilder`, `onEventPressed`, `onCreate`, `onDaysChanged`, `controller`, `views`, `view`, `onViewChanged` and 4 more.
- [Animated rows](parts/animated-rows.md), `MinimalAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `MinimalSwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `leading`, `trailing`, `allowsFullSwipe`, `initiallyOpen`.
- [Pull to refresh](parts/pull-to-refresh.md), `MinimalRefreshIndicator`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`.
- [Tree view](parts/tree-view.md), `MinimalTreeView`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `roots`, `childrenOf`, `labelOf`. Takes `iconBuilder`, `initiallyExpanded`, `selected`, `onSelected`, `onActivate`, `onMove`, `canMove`, `onAccept` and 2 more.
- [Timeline](parts/timeline.md), `MinimalTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`. Takes `emptyLabel`.
- [Chat bubble](parts/chat-bubble.md), `MinimalMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `text`. Takes `outgoing`, `position`, `sender`, `time`, `status`, `onRetry`, `alwaysUse24HourFormat`.
- [Followed list](parts/follow-end.md), `MinimalFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `MinimalArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `MinimalCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `copyable`, `onCopy`, `copiedMessage`, `wrap`, `textDirection`, `lineNumbers`.
- [Sound bars](parts/sound-bars.md), `MinimalSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- [Avatar](parts/avatar.md), `MinimalAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. First `name`, without its name. Takes `size`, `image`, `photo`.
- [Avatar group](parts/avatar-group.md), `MinimalAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. First `names`, without its name. Takes `size`, `max`.
- [Count badge](parts/badge.md), `MinimalBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. Takes `count`, `child`, `max`, `tone`.
- [Tag](parts/tag.md), `MinimalTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. First `label`, without its name. Takes `tone`, `icon`, `dot`.
- [Media with fallback](parts/media.md), `MinimalMedia`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. First `src`, without its name. Takes `width`, `height`, `radius`, `shape`, `fit`.
- [Empty state](parts/empty-state.md), `MinimalEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `icon`, `title`. Takes `body`, `actionLabel`, `onAction`.
- [Description list](parts/description-list.md), `MinimalDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `properties`.

## Overlays

- [Dialog](parts/dialog.md), `MinimalDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `message`, `confirmLabel`, `cancelLabel`, `destructive`, `onConfirm`, `onCancel`, `actions`, `elevated`.
- [Bottom sheet](parts/bottom-sheet.md), `showMinimalBottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. First `context`, without its name. Needs `builder`. Takes `title`, `subtitle`, `floating`, `leading`, `trailing`, `accessory`, `dialogFrom`.
- [Side sheet](parts/side-sheet.md), `showMinimalSheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. First `context`, without its name. Needs `builder`. Takes `title`, `subtitle`, `side`, `width`, `leading`, `trailing`.
- [Action sheet](parts/action-sheet.md), `showMinimalActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. First `context`, without its name. Needs `actions`. Takes `title`, `message`, `dialogFrom`.
- [Popover](parts/popover.md), `MinimalPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `anchor`, `content`. Takes `side`, `align`, `width`.
- [Hover card](parts/hover-card.md), `MinimalHoverCard`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `child`, `card`. Takes `side`, `width`.
- [Tooltip](parts/tooltip.md), `MinimalTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `waitDuration`.
- [Tour](parts/tour.md), `MinimalTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`, `width`.
- [Image viewer](parts/image-viewer.md), `MinimalThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `MinimalMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `child`. Takes `trigger`, `regionLabel`, `mergeSemantics`.
- [Toast or snackbar](parts/toast.md), `showMinimalSnackBar`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `icon`, `actionLabel`, `onAction`.
- [Banner](parts/banner.md), `MinimalBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `title`. Takes `message`, `tone`, `icon`, `actions`, `onDismissed`.

## Feedback

- [Linear progress](parts/linear-progress.md), `MinimalLinearProgressIndicator`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Takes `value`, `tone`, `height`.
- [Circular progress](parts/circular-progress.md), `MinimalCircularProgressIndicator`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `value`, `size`, `strokeWidth`, `tone`.
- [Skeleton](parts/skeleton.md), `MinimalSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Takes `width`, `height`, `shape`.
- [Status view](parts/status-view.md), `MinimalStatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Takes `title`.
- [Work mark](parts/work-mark.md), `MinimalStatusIcon`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. First `status`, without its name. Takes `size`, `onPressed`, `checked`.
- [Swap](parts/swap.md), `MinimalSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `MinimalMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `label`, `value`. Takes `max`, `valueLabel`, `warningAt`, `destructiveAt`.

## Charts

- [Line chart](parts/line-chart.md), `MinimalLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `labels`, `height`, `loading`, `emptyLabel`, `format`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `MinimalBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. First `values`, without its name. Takes `labels`, `height`, `highlight`, `onBarPressed`, `format`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `MinimalAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `labels`, `height`, `loading`, `emptyLabel`, `format`, `showTableToggle`, `labelHeader`.
- [Scatter chart](parts/scatter-chart.md), `MinimalScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `height`, `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged`, `onShowTable` and 1 more.
- [Pie or donut chart](parts/pie-chart.md), `MinimalPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `slices`. Takes `centerLabel`, `centerValue`, `size`, `thickness`, `legend`, `loading`, `emptyLabel`, `format` and 2 more.
- [Heatmap](parts/heatmap.md), `MinimalHeatmap.grid`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `formatValue`, `highlight`, `legend`, `semanticSummary`, `emptyLabel` and 3 more.
- [Gauge](parts/gauge.md), `MinimalGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `tickCount` and 2 more.
- [Sparkline](parts/sparkline.md), `MinimalSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. First `data`, without its name. Takes `height`, `color`, `area`, `endDot`.
- [Stat tile](parts/stat-tile.md), `MinimalStat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `delta`, `deltaUp`, `deltaGood`, `detail`, `icon`, `tone`, `spark`, `valueParts` and 6 more.
- [Counter](parts/counter.md), `MinimalCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. First `value`, without its name. Takes `textStyle`, `format`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
