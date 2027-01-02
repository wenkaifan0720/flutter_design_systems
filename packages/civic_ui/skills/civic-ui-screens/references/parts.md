# The parts of civic_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `CivicApp`: The app itself: theme, dark theme, toasts, page motion. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 22 more.
- `CivicScaffold`: A page's frame: its top bar and its body. Needs `body`. Takes `topBar`, `navigationBar`, `sideNavigation`, `skipLinkLabel`, `pageWidth`.
- `CivicPageBody`: A page that asks or tells one thing. Needs `children`. Takes `backLink`, `errorSummary`, `caption`, `title`, `action`, `maxWidth`, `controller`.
- `CivicPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `fullscreenDialog`, `maintainState`.
- `CivicTopBar`: The service's name over every page. Needs `title`. Takes `emblem`, `leading`, `actions`, `onTitlePressed`.
- `CivicBackLink`: The way back, above a page's heading. Needs `onPressed`. Takes `label`.

## Questions

All in [questions.md](parts/questions.md).

- `CivicErrorSummary`: What has to be put right, over the page's heading. Needs `title`, `errors`. Takes `submission`.
- `CivicFieldset`: Several controls under one question. Needs `children`. Takes `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `isPageHeading`, `direction`.
- `CivicDateInput`: A date in three boxes. Needs `dayLabel`, `monthLabel`, `yearLabel`. Takes `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `errorParts`, `isPageHeading` and 8 more.
- `CivicConfirmationPanel`: Says that it is done. Needs `title`. Takes `child`.

## Text

All in [text.md](parts/text.md).

- `CivicPageHeading`: A page's name, with a caption over it. First `title`, without its name. Takes `caption`.
- `CivicWarning`: What must not be missed. Needs `child`, `assistiveLabel`.
- `CivicInset`: A line set apart from the text. Needs `child`.
- `CivicNotificationBanner`: News over a page. Needs `title`, `child`. Takes `tone`, `announce`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showCivicDialog`: Shows a dialog and gives back its answer. Needs `context`, `builder`. Takes `barrierDismissible`, `useRootNavigator`.
- `CivicContextMenu`: Commands on a right click or a long press. Needs `entries`, `child`.

## Actions

- [Button](parts/button.md), `CivicButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `onPressed`, `child`. Takes `isDestructiveAction`, `icon`, `expand`, `statesController`, `busy`, `busyLabel`.
- [Icon button](parts/icon-button.md), `CivicIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. Needs `icon`, `onPressed`. Takes `statesController`, `tooltip`, `isSelected`, `semanticValue`.
- No floating action button: A floating button is Material vocabulary: a page's action is a button where the page ends (CivicButton), after what it acts on
- [Button group](parts/button-group.md), `CivicButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `children`.
- [Toolbar](parts/toolbar.md), `CivicToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `direction`.
- [Toggle group](parts/toggle-group.md), `CivicToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `segments`, `selected`, `onSelectionChanged`. Takes `labelText`, `helperText`, `errorText`, `isQuestion`, `emptySelectionAllowed`.
- [Split button](parts/split-button.md), `CivicSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `actions`. Takes `menuLabel`, `expand`, `controller`.
- [Slide to confirm](parts/slide-to-confirm.md), `CivicSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `CivicLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. Needs `child`. Takes `onPressed`, `url`, `textStyle`, `statesController`.
- [Keyboard key](parts/keyboard-key.md), `CivicKbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `label`, without its name.

## Inputs

- [Text field](parts/text-field.md), `CivicTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `hint` and 22 more.
- [Text area](parts/text-area.md), `CivicTextField`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `hint` and 22 more.
- [Mentions](parts/mentions.md), `CivicMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `CivicSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `controller`, `labelText`, `helperText`, `hintText`, `buttonLabel`, `enabled`, `onChanged`, `onSubmitted` and 1 more.
- [Password field](parts/password-field.md), `CivicPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `labelText`, `helperText`, `errorText`, `isNewPassword`, `enabled`, `onChanged`, `onSubmitted`.
- [Input group](parts/input-group.md), `CivicTextField`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `hint` and 22 more.
- [One-time code](parts/one-time-code.md), `CivicCodeField`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `controller`, `labelText`, `helperText`, `errorText`, `onChanged`, `onCompleted`, `onSubmitted` and 4 more.
- [Number field](parts/number-field.md), `CivicNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `fractionDigits`, `labelText`, `helperText`, `errorText`, `widthInCharacters` and 1 more.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `CivicSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `value`, `onChanged`, `items`. Takes `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `hint`, `hintText`.
- [Combobox](parts/combobox.md), `CivicCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Takes `options`, `search`, `displayStringForOption`, `value`, `onSelected`, `labelText`, `helperText`, `errorText` and 3 more.
- [Multi-select](parts/multi-select.md), `CivicMultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `options`, `search`, `displayStringForOption`, `labelText`, `helperText`, `errorText`, `hintText`, `maxTags` and 3 more.
- [Checkbox](parts/checkbox.md), `CivicCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `tristate`.
- [Checkbox group](parts/checkbox-group.md), `CivicCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `helperOf`, `value`, `initialValue`, `onChanged`, `isEnabled`, `labelText`, `helperText`, `errorText` and 3 more.
- [Radio group](parts/radio-group.md), `CivicRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `groupValue`, `onChanged`, `children`. Takes `labelText`, `helperText`, `errorText`, `isPageHeading`, `isQuestion`.
- [Switch](parts/switch.md), `CivicSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `labelText`, `helperText`.
- [Slider](parts/slider.md), `CivicSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `min`, `max`, `divisions`, `labelText`, `helperText`, `errorText`, `isQuestion`, `valueLabel` and 4 more.
- [Range slider](parts/range-slider.md), `CivicRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `labelText`, `helperText`, `errorText`, `isQuestion` and 7 more.
- [Segmented control](parts/segmented-control.md), `CivicSegmentedControl`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `isQuestion`.
- [Chips](parts/chips.md), `CivicChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. Needs `label`, `selected`, `onSelected`. Takes `icon`.
- No filter editor: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `CivicRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`, `onChanged`. Takes `itemCount`, `allowHalf`, `readOnly`, `labels`, `labelText`, `helperText`, `errorText`, `valueLabel`.
- [File upload](parts/file-upload.md), `CivicFileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `chooseLabel`, `emptyLabel`, `onChoose`. Takes `removeLabel`, `onRemoved`, `fileName`, `labelText`, `helperText`, `errorText`, `label`, `helper` and 3 more.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `CivicDateInput`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `dayLabel`, `monthLabel`, `yearLabel`. Takes `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `errorParts`, `isPageHeading` and 8 more.
- [Date range picker](parts/date-range-picker.md), `CivicDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `namedRanges`, `labelText`, `helperText`, `errorText` and 4 more.
- [Month picker](parts/month-picker.md), `CivicDatePicker`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `labelText`, `helperText`, `errorText`, `chooseLabel`.
- [Time picker](parts/time-picker.md), `CivicTimeInput`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `alwaysUse24HourFormat`.
- [Time range picker](parts/time-range-picker.md), `CivicTimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `startLabel`, `endLabel`, `alwaysUse24HourFormat`, `isQuestion`.
- [Date-time picker](parts/date-time-picker.md), `CivicDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `helperText`, `errorText`, `chooseLabel`, `currentDate`, `initialTime`, `alwaysUse24HourFormat`.
- [Inline calendar](parts/calendar.md), `CivicCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `controller`. Takes `onChanged`, `months`, `firstWeekday`, `showWeekNumbers`, `namedRanges`.
- [Wheel picker](parts/wheel-picker.md), `CivicWheelPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `columns`, `selection`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `visibleItemCount`.
- [Ruler picker](parts/ruler-picker.md), `CivicRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `format`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `CivicDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `format`, `label`, `size`, `onChangeStart` and 1 more.
- [Colour picker](parts/color-picker.md), `CivicColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Takes `value`, `onChanged`, `controller`, `swatches`, `showCustom`, `showAlpha`, `labelText`, `helperText` and 2 more.
- [Form field](parts/form-field.md), `CivicTextField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Takes `controller`, `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `hint` and 22 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `CivicTopBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Needs `title`. Takes `emblem`, `leading`, `actions`, `onTitlePressed`.
- [Bottom navigation bar](parts/navigation-bar.md), `CivicNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `destinations`, `selectedIndex`, `onDestinationSelected`.
- [Navigation rail](parts/navigation-rail.md), `CivicNavigationBar`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `destinations`, `selectedIndex`, `onDestinationSelected`.
- [Navigation drawer](parts/navigation-drawer.md), `CivicSideNavigation`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Takes `header`, `footer`.
- [Tabs](parts/tabs.md), `CivicTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`, `selectedIndex`, `onTap`.
- [Breadcrumbs](parts/breadcrumbs.md), `CivicBreadcrumbs`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`.
- [Pagination](parts/pagination.md), `CivicPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `pageCount`, `selectedIndex`, `onPageChanged`. Takes `urlOf`, `previousLabel`, `nextLabel`.
- [Table of contents](parts/table-of-contents.md), `CivicInPageNavigation`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `CivicStepIndicator`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `steps`, `currentStep`. Takes `countLabel`.
- [Page indicator dots](parts/page-dots.md), `CivicPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `pageCount`, `selectedIndex`. Takes `onPageChanged`, `pageLabel`.
- No menu bar: A public service has no menus: its places are its navigation (CivicNavigationBar, CivicSideNavigation), its acts are buttons
- [Command palette](parts/command-palette.md), `showCivicCommandPalette`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. Needs `context`, `commands`. Takes `labelText`, `hintText`.
- [App shell](parts/app-shell.md), `CivicAppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `selectedIndex`, `onDestinationSelected`, `child`. Takes `action`, `brand`, `showPlaces`.

## Containers

- [Card](parts/card.md), `CivicSummaryCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `title`, `child`. Takes `actions`.
- [List row](parts/list-row.md), `CivicListRow`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `subtitle`, `leading`, `trailing`, `onTap`, `opensInPlace`, `showRule`, `showChevron`, `endIcon` and 2 more.
- [Grouped list](parts/grouped-list.md), `CivicSummaryCard`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `title`, `child`. Takes `actions`.
- [Section header](parts/section-header.md), `CivicSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. Needs `title`. Takes `action`, `isLarge`.
- [Disclosure](parts/disclosure.md), `CivicDetails`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `initiallyExpanded`, `onExpansionChanged`.
- [Accordion](parts/accordion.md), `CivicAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `sections`. Takes `expanded`, `onExpandedChanged`, `initiallyExpanded`, `showAllLabel`, `hideAllLabel`, `showLabel`, `hideLabel`, `headingLevel`.
- [Table](parts/table.md), `CivicTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `controller`, `cellBuilder`. Takes `detailBuilder`, `caption`, `selectable`, `onActivate`.
- [Data table](parts/data-table.md), `CivicTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cellBuilder`. Takes `detailBuilder`, `caption`, `selectable`, `onActivate`.
- [Data grid](parts/data-grid.md), `CivicDataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`.
- [Divider](parts/divider.md), `CivicSectionBreak`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `size`.
- [Scroll area](parts/scroll-area.md), `CivicScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `axis`, `focusable`.
- [Resizable panels](parts/resizable-panels.md), `CivicSplitView`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`, `showSecond`, `onBack` and 1 more.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `CivicCarousel`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `itemCount`, `itemBuilder`. Takes `height`, `viewportFraction`, `initialPage`, `controller`, `onPageChanged`, `previousLabel`, `nextLabel`.
- [Reorderable list](parts/reorderable-list.md), `CivicReorderableList`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`. Takes `itemBuilder`, `keyOf`, `moveUpLabel`, `moveDownLabel`.
- [Board](parts/board.md), `CivicBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- No schedule: only Fluent and Minimal have one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `CivicAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `CivicSwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`, `menuLabel`. Takes `startActions`, `endActions`, `inSight`, `fullSwipe`, `initiallyOpen`, `onOpenChanged`, `controller`.
- [Pull to refresh](parts/pull-to-refresh.md), `CivicPullToRefresh`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`. Takes `refreshLabel`, `refreshingMessage`, `doneMessage`.
- [Tree view](parts/tree-view.md), `CivicTree`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `iconOf`, `onActivate`.
- [Timeline](parts/timeline.md), `CivicTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `CivicMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `side`, `text`. Takes `child`, `position`, `sender`, `time`, `status`, `onRetry`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `CivicFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `CivicArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `CivicCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `CivicSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `CivicAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Needs `name`. Takes `image`, `size`.
- [Avatar group](parts/avatar-group.md), `CivicAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `names`. Takes `images`, `max`, `total`, `size`, `othersLabel`.
- [Count badge](parts/badge.md), `CivicBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. Needs `count`, `noun`, `nouns`. Takes `child`, `needsAction`, `maxCount`.
- [Tag](parts/tag.md), `CivicTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. Needs `label`. Takes `tone`.
- [Media with fallback](parts/media.md), `CivicImage`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Needs `image`, `description`. Takes `caption`, `aspectRatio`, `alignment`, `missingLabel`.
- [Empty state](parts/empty-state.md), `CivicEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `children`, `actions`, `announce`, `isPageHeading`.
- [Description list](parts/description-list.md), `CivicSummaryList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `rows`.

## Overlays

- [Dialog](parts/dialog.md), `CivicDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `content`, `actions`.
- [Bottom sheet](parts/bottom-sheet.md), `showCivicBottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `context`, `builder`. Takes `title`, `actions`, `snapSizes`, `initialSize`, `isDismissible`, `enableDrag`, `showClose`, `useRootNavigator` and 1 more.
- [Side sheet](parts/side-sheet.md), `showCivicSideSheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. Needs `context`, `builder`. Takes `title`, `actions`, `edge`, `width`, `isDismissible`, `useRootNavigator`.
- [Action sheet](parts/action-sheet.md), `showCivicActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. Needs `context`, `actions`. Takes `title`, `message`, `cancelLabel`, `useRootNavigator`, `dialogFrom`.
- [Popover](parts/popover.md), `CivicPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `builder`, `content`. Takes `title`, `width`, `controller`, `onOpenChanged`, `side`, `align`.
- No hover card: A hover is out of reach of a finger, the keys and a screen reader: what more there is to know is in sight or folded (CivicDetails)
- [Tooltip](parts/tooltip.md), `CivicTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `side`, `triggerMode`, `excludeFromSemantics`.
- [Tour](parts/tour.md), `CivicTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`.
- [Image viewer](parts/image-viewer.md), `CivicThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `CivicMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `onSelected`, `builder`. Takes `controller`, `onOpenChanged`, `align`.
- [Toast or snackbar](parts/toast.md), `CivicToast.show`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `actionLabel`, `onActionPressed`, `duration`.
- [Banner](parts/banner.md), `CivicNotificationBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `title`, `child`. Takes `tone`, `announce`.

## Feedback

- [Linear progress](parts/linear-progress.md), `CivicProgressBar`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `label`. Takes `value`, `valueLabel`.
- [Circular progress](parts/circular-progress.md), `CivicSpinner`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `label`, `size`.
- [Skeleton](parts/skeleton.md), `CivicSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Needs `child`.
- [Status view](parts/status-view.md), `CivicEmptyState`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `title`. Takes `children`, `actions`, `announce`, `isPageHeading`.
- [Work mark](parts/work-mark.md), `CivicWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`.
- [Swap](parts/swap.md), `CivicSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `CivicMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `label`, `value`, `max`. Takes `min`, `high`, `valueLabel`, `highLabel`.

## Charts

- [Line chart](parts/line-chart.md), `CivicLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `title`, `labels`, `series`. Takes `summary`, `valueLabel`, `labelHeader`, `missingLabel`, `height`.
- [Bar chart](parts/bar-chart.md), `CivicBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `title`, `labels`, `series`. Takes `summary`, `valueLabel`, `labelHeader`, `missingLabel`, `height`.
- [Area chart](parts/area-chart.md), `CivicAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `title`, `labels`, `series`. Takes `summary`, `valueLabel`, `labelHeader`, `missingLabel`, `height`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `CivicScatter`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `height`, `onActivePointChanged`, `interaction`, `onShowTable`.
- [Pie or donut chart](parts/pie-chart.md), `CivicPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `title`, `slices`. Takes `summary`, `valueLabel`, `labelHeader`, `valueHeader`, `shareHeader`, `size`.
- [Heatmap](parts/heatmap.md), `CivicHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `semanticSummary`, `showLegend`, `onActiveCellChanged`, `interaction`, `onShowTable`.
- [Gauge](parts/gauge.md), `CivicGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `semanticValue` and 1 more.
- [Sparkline](parts/sparkline.md), `CivicSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `label`, `values`. Takes `valueLabel`, `width`, `height`.
- [Stat tile](parts/stat-tile.md), `CivicKeyFigure`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `detail`, `semanticValue`, `change`, `trend`, `increaseIsPositive`, `comparison`, `history`, `historySummary` and 1 more.
- [Counter](parts/counter.md), `CivicCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `textStyle`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
