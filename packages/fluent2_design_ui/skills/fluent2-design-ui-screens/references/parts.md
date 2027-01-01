# The parts of fluent2_design_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `Fluent2App`: The app itself: light, dark, density, toasts, page motion. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 24 more.
- `Fluent2Scaffold`: Every page: its bar, its scrolling body, its footer. Needs `body`. Takes `topBar`, `footer`, `scroll`, `padding`.
- `Fluent2PageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`, `barrierDismissible`.
- `Fluent2ShellAction`: The one act of an app, in its Fluent2AppShell. Needs `icon`, `onPressed`. Takes `labelWidget`, `label`, `accent`.
- `Fluent2IconTile`: An icon on a small coloured square. First `icon`, without its name. Takes `hue`, `size`.
- `Fluent2CardHeader`: The head of a Fluent2Card: a picture, a name, a line, an act. Needs `header`. Takes `description`, `image`, `action`.
- `Fluent2LabelBadge`: A word that says how something stands. Takes `label`, `icon`, `iconPosition`, `appearance`, `color`, `size`, `shape`.

## Forms

All in [forms.md](parts/forms.md).

- `Fluent2Form`: The fields of a form, checked together. Needs `child`. Takes `onSubmitted`.
- `Fluent2TextFormField`: A field with its name, checked by its form. Takes `controller`, `initialValue`, `validator`, `onSaved`, `onChanged`, `onFieldSubmitted`, `autovalidateMode`, `labelText` and 14 more.
- `Fluent2FormSection`: A titled group of fields. Needs `children`. Takes `title`, `description`, `footnote`.
- `Fluent2HoldToConfirm`: A button that has to be held, for a step that should never happen by accident. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showFluent2Dialog`: Shows a dialog and gives back its answer. First `context`, without its name. Needs `builder`. Takes `isAlert`.
- `showFluent2Sheet`: Shows a panel at the side of the window. First `context`, without its name. Needs `builder`. Takes `edge`, `width`.

## Actions

- [Button](parts/button.md), `Fluent2Button`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `child`, `onPressed`. Takes `appearance`, `size`, `shape`, `icon`, `iconPosition`, `expand`, `danger`.
- [Icon button](parts/icon-button.md), `Fluent2IconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. First `icon`, without its name. Needs `onPressed`. Takes `appearance`, `size`, `shape`, `selected`, `filled`, `color`, `badge`.
- [Floating action button](parts/floating-action-button.md), `Fluent2FloatingActionButton`: A floating action button stays within reach while the page scrolls. Use it for the one thing people most often start on this screen, such as a new note. Needs `icon`, `onPressed`. Takes `label`.
- [Button group](parts/button-group.md), `Fluent2ToolbarGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `items`. Takes `vertical`.
- [Toolbar](parts/toolbar.md), `Fluent2Toolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `items`. Takes `moreEntries`, `size`, `vertical`.
- [Toggle group](parts/toggle-group.md), `Fluent2ToolbarToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `toggles`, `selected`, `onSelectionChanged`. Takes `multiSelectionEnabled`, `emptySelectionAllowed`, `vertical`.
- [Split button](parts/split-button.md), `Fluent2SplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `child`, `onPressed`, `actions`. Takes `selected`, `menuLabel`, `appearance`, `size`, `icon`.
- [Slide to confirm](parts/slide-to-confirm.md), `Fluent2SlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `Fluent2Link`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. First `text`, without its name. Needs `onPressed`. Takes `appearance`, `inline`, `maxLines`.
- [Keyboard key](parts/keyboard-key.md), `Fluent2Kbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `keys`, without its name.

## Inputs

- [Text field](parts/text-field.md), `Fluent2TextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `value`, `onChanged`, `onSubmitted`, `controller`, `hintText`, `suggestion`, `hint`, `appearance` and 13 more.
- [Text area](parts/text-area.md), `Fluent2TextArea`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `value`, `onChanged`, `controller`, `hintText`, `suggestion`, `hint`, `appearance`, `size` and 2 more.
- [Mentions](parts/mentions.md), `Fluent2Mentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `Fluent2SearchBox`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `value`, `onChanged`, `onSubmitted`, `onClear`, `suggestions`, `debounceDuration`, `controller`, `hintText` and 3 more.
- [Password field](parts/password-field.md), `Fluent2TextField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `value`, `onChanged`, `onSubmitted`, `controller`, `hintText`, `suggestion`, `hint`, `appearance` and 13 more.
- [Input group](parts/input-group.md), `Fluent2InputGroup`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `prefix`, `suffix`, `leading`, `trailing`, `hintText`, `hint`, `controller`, `onChanged` and 4 more.
- No one-time code: No Fluent 2 platform has code boxes: Microsoft's sign-in asks for a code in one Input (Fluent2TextField with the number keyboard)
- [Number field](parts/number-field.md), `Fluent2SpinButton`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `onClear`, `hintText`, `min`, `max`, `step`, `format`, `size`, `appearance` and 2 more.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `Fluent2Select`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `options`, `value`, `onChanged`. Takes `prompt`, `appearance`, `size`, `invalid`.
- [Combobox](parts/combobox.md), `Fluent2Combobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Needs `options`, `value`, `onChanged`. Takes `onCreate`, `hintText`, `hint`, `appearance`, `size`, `invalid`, `empty`, `search` and 1 more.
- [Multi-select](parts/multi-select.md), `Fluent2MultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `options`, `selected`, `onChanged`. Takes `hintText`, `hint`, `appearance`, `size`, `invalid`, `search`, `debounceDuration`.
- [Checkbox](parts/checkbox.md), `Fluent2Checkbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `label`, `shape`, `size`, `labelPosition`, `invalid`.
- [Checkbox group](parts/checkbox-group.md), `Fluent2CheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `isEnabled`, `labelText`, `helperText`, `errorText`, `required` and 2 more.
- [Radio group](parts/radio-group.md), `Fluent2RadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`, `value`, `onChanged`. Takes `label`, `layout`, `invalid`.
- [Switch](parts/switch.md), `Fluent2Switch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `label`, `labelPosition`, `size`.
- [Slider](parts/slider.md), `Fluent2Slider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `axis`, `size`, `valueLabel`, `onChangeEnd`, `mouseCursor`.
- [Range slider](parts/range-slider.md), `Fluent2RangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `onChangeEnd`, `valueLabel`.
- [Segmented control](parts/segmented-control.md), `Fluent2SegmentedButton`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`, `onChanged`. Takes `size`, `expand`.
- [Chips](parts/chips.md), `Fluent2InteractionTag`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. First `label`, without its name. Needs `onPressed`. Takes `selected`, `onDeleted`, `secondary`, `icon`, `avatar`, `appearance`, `size`, `shape` and 1 more.
- No filter editor: only Minimal has it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `Fluent2Rating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`, `onChanged`. Takes `max`, `allowHalf`, `color`, `size`.
- [File upload](parts/file-upload.md), `Fluent2FileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `onPressed`. Takes `label`, `hint`, `browseLabel`, `invalid`, `dragging`.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `Fluent2DatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `value`, `onChanged`. Takes `hintText`, `hint`, `unit`, `firstDate`, `lastDate`, `selectable`, `today`, `firstDayOfWeek` and 5 more.
- [Date range picker](parts/date-range-picker.md), `Fluent2DateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `controller`. Takes `onChanged`, `months`, `namedRanges`, `firstDayOfWeek`, `showWeekNumbers`, `invalid`.
- [Month picker](parts/month-picker.md), `Fluent2DatePicker`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `value`, `onChanged`. Takes `hintText`, `hint`, `unit`, `firstDate`, `lastDate`, `selectable`, `today`, `firstDayOfWeek` and 5 more.
- [Time picker](parts/time-picker.md), `Fluent2TimePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `onChanged`. Takes `value`, `minuteStep`, `use24Hour`, `appearance`, `size`, `invalid`.
- [Time range picker](parts/time-range-picker.md), `Fluent2TimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `minuteStep`, `use24Hour`, `appearance`, `size`, `invalid`.
- [Date-time picker](parts/date-time-picker.md), `Fluent2DateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `today`, `initialTime`, `alwaysUse24HourFormat`, `appearance`, `invalid`.
- [Inline calendar](parts/calendar.md), `Fluent2Calendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `value`. Takes `onChanged`, `unit`, `month`, `today`, `firstDate`, `lastDate`, `selectable`, `marks` and 3 more.
- [Wheel picker](parts/wheel-picker.md), `Fluent2WheelPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `items`, `value`, `onChanged`. Takes `itemLabel`, `rows`, `looping`.
- [Ruler picker](parts/ruler-picker.md), `Fluent2RulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `format`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `Fluent2DialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `format`, `label`, `size`, `onChangeStart` and 1 more.
- [Colour picker](parts/color-picker.md), `Fluent2ColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `controller`. Takes `showAlpha`.
- [Form field](parts/form-field.md), `Fluent2FormField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Needs `child`. Takes `labelText`, `label`, `required`, `helperText`, `helper`, `validationMessage`, `validation`, `validationState` and 4 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `Fluent2AppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `caption`, `leading`, `backLabel`, `actions`, `bellKey`, `avatarKey`.
- [Bottom navigation bar](parts/navigation-bar.md), `Fluent2NavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `items`, `selectedIndex`, `onDestinationSelected`. Takes `accessory`, `action`, `solid`.
- [Navigation rail](parts/navigation-rail.md), `Fluent2NavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `items`, `selectedIndex`. Takes `onDestinationSelected`, `header`, `footer`.
- [Navigation drawer](parts/navigation-drawer.md), `Fluent2NavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `items`, `selectedIndex`, `onDestinationSelected`. Takes `footer`, `search`, `action`, `brand`, `collapsed`, `onToggle`, `profileCurrent`, `noneCurrent` and 1 more.
- [Tabs](parts/tabs.md), `Fluent2TabList`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`, `selectedIndex`. Takes `onChanged`, `appearance`, `size`, `vertical`.
- [Breadcrumbs](parts/breadcrumbs.md), `Fluent2Breadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`. Takes `size`, `maxDisplayedItems`.
- [Pagination](parts/pagination.md), `Fluent2Pagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `page`, `pages`. Takes `onChanged`.
- No table of contents: only Minimal has it so far. RawContents of ui_core finds the headings and goes to them; draw the list with your design system's text and colours.
- [Step progress](parts/step-progress.md), `Fluent2StepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `count`, `currentStep`, `name`. Takes `phase`.
- [Page indicator dots](parts/page-dots.md), `Fluent2PageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `count`, `selectedIndex`. Takes `onChanged`, `position`.
- [Menu bar](parts/menu-bar.md), `Fluent2MenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- No command palette: No Fluent 2 platform has a command palette (WinUI's CommandBar is a toolbar: Fluent2Toolbar); a search is its SearchBox (Fluent2SearchBox)
- [App shell](parts/app-shell.md), `Fluent2AppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `selectedIndex`, `onDestinationSelected`, `body`. Takes `footer`, `action`, `header`, `sidebarWidth`.

## Containers

- [Card](parts/card.md), `Fluent2Card`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `children`. Takes `appearance`, `size`, `orientation`, `onPressed`, `selected`, `onSelected`.
- [List row](parts/list-row.md), `Fluent2ListItem`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `subtitle`, `leading`, `icon`, `value`, `trailing`, `chevron`, `action`, `onTap` and 5 more.
- [Grouped list](parts/grouped-list.md), `Fluent2ListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `title`, `rows`. Takes `aside`, `action`, `selector`, `footer`, `asCard`, `dividers`.
- [Section header](parts/section-header.md), `Fluent2SectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. First `title`, without its name. Takes `aside`, `action`.
- [Disclosure](parts/disclosure.md), `Fluent2Accordion`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `items`. Takes `multiple`, `collapsible`, `expanded`, `initiallyExpanded`, `onExpansionChanged`, `size`, `expandIconPosition`, `headingLevel`.
- [Accordion](parts/accordion.md), `Fluent2Accordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `items`. Takes `multiple`, `collapsible`, `expanded`, `initiallyExpanded`, `onExpansionChanged`, `size`, `expandIconPosition`, `headingLevel`.
- [Table](parts/table.md), `Fluent2Table`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `sortColumn`, `sortDirection`, `onSort`, `selected`, `onSelectionChanged`, `size`, `selectionAppearance`.
- [Data table](parts/data-table.md), `Fluent2DataGrid`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cell`. Takes `selectable`, `onActivate`, `detailBuilder`.
- No data grid: only Ant Design and Minimal have one so far. Fluent2DataGrid is the table for some dozens of rows, under Data table.
- [Divider](parts/divider.md), `Fluent2Divider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `label`, `vertical`, `align`, `appearance`, `inset`.
- [Scroll area](parts/scroll-area.md), `Fluent2ScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `axis`, `thumbVisibility`.
- [Resizable panels](parts/resizable-panels.md), `Fluent2Resizable`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `initialFraction`, `minFirst`, `minSecond`, `onChanged`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `Fluent2CarouselView`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `children`. Takes `initialItem`, `looping`, `autoplay`, `controller`, `onChanged`, `aspect`.
- [Reorderable list](parts/reorderable-list.md), `Fluent2ReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`, `itemBuilder`. Takes `shrinkWrap`.
- [Board](parts/board.md), `Fluent2Board`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- No schedule: only Minimal has one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `Fluent2AnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `Fluent2SwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `leading`, `trailing`, `fullSwipe`, `initiallyOpen`.
- [Pull to refresh](parts/pull-to-refresh.md), `Fluent2RefreshIndicator`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`.
- [Tree view](parts/tree-view.md), `Fluent2Tree`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `items`. Takes `value`, `onChanged`, `selectsBranches`, `selected`, `onSelectionChanged`, `expanded`, `initiallyExpanded`, `onExpansionChanged` and 2 more.
- [Timeline](parts/timeline.md), `Fluent2Timeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `Fluent2MessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `side`, `text`. Takes `child`, `position`, `sender`, `time`, `status`, `onRetry`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `Fluent2FollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `Fluent2ArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `Fluent2CodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `Fluent2SoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `Fluent2Avatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Takes `name`, `initials`, `image`, `size`, `shape`, `color`, `presence`, `selected` and 2 more.
- [Avatar group](parts/avatar-group.md), `Fluent2AvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `people`. Takes `max`, `size`, `layout`, `onPressed`.
- [Count badge](parts/badge.md), `Fluent2Badge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. First `count`, without its name. Takes `child`, `overflowCount`, `showZero`, `color`, `appearance`, `size`, `shape`.
- [Tag](parts/tag.md), `Fluent2Tag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. First `label`, without its name. Takes `secondary`, `icon`, `avatar`, `appearance`, `size`, `shape`, `onDeleted`, `enabled` and 1 more.
- [Media with fallback](parts/media.md), `Fluent2Image`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Takes `image`, `width`, `height`, `aspectRatio`, `fit`, `shape`, `bordered`, `shadow` and 1 more.
- [Empty state](parts/empty-state.md), `Fluent2EmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `body`, `icon`, `actionLabel`, `actionIcon`, `onAction`, `actionKey`.
- [Description list](parts/description-list.md), `Fluent2DescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `properties`. Takes `title`, `layout`, `dividers`, `labelWidth`.

## Overlays

- [Dialog](parts/dialog.md), `Fluent2Dialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `message`, `content`, `actions`.
- [Bottom sheet](parts/bottom-sheet.md), `Fluent2BottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `child`. Takes `title`, `actions`, `onClose`.
- [Side sheet](parts/side-sheet.md), `Fluent2Sheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. Needs `title`, `child`. Takes `actions`, `onClose`.
- [Action sheet](parts/action-sheet.md), `showFluent2ActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. First `context`, without its name. Needs `actions`. Takes `title`, `message`, `cancelLabel`, `dialogFrom`.
- [Popover](parts/popover.md), `Fluent2Popover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `trigger`, `content`. Takes `side`, `align`, `width`, `appearance`, `size`, `openOnHover`, `mouseLeaveDelay`.
- [Hover card](parts/hover-card.md), `Fluent2Popover`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `trigger`, `content`. Takes `side`, `align`, `width`, `appearance`, `size`, `openOnHover`, `mouseLeaveDelay`.
- [Tooltip](parts/tooltip.md), `Fluent2Tooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `appearance`, `position`, `withArrow`, `excludeFromSemantics`.
- [Tour](parts/tour.md), `Fluent2Tour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`.
- [Image viewer](parts/image-viewer.md), `Fluent2Thumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `Fluent2Menu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `onSelected`. Takes `title`.
- [Toast or snackbar](parts/toast.md), `showFluent2Toast`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `title`, `tone`, `actionLabel`, `onAction`, `duration`.
- [Banner](parts/banner.md), `Fluent2MessageBar`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `body`. Takes `title`, `intent`, `actions`, `onDismiss`, `layout`, `square`, `icon`, `dismissLabel`.

## Feedback

- [Linear progress](parts/linear-progress.md), `Fluent2ProgressBar`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Takes `value`, `max`, `thickness`, `shape`, `color`, `label`, `hint`.
- [Circular progress](parts/circular-progress.md), `Fluent2Spinner`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `size`, `label`, `below`, `inverted`, `value`.
- [Skeleton](parts/skeleton.md), `Fluent2Skeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Needs `child`. Takes `appearance`, `animation`.
- [Status view](parts/status-view.md), `Fluent2StatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `kind`. Takes `title`, `message`, `actionLabel`, `onAction`.
- [Work mark](parts/work-mark.md), `Fluent2StatusGlyph`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. First `status`, without its name. Takes `label`, `size`.
- [Swap](parts/swap.md), `Fluent2Swap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `Fluent2Spinner`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Takes `size`, `label`, `below`, `inverted`, `value`.

## Charts

- [Line chart](parts/line-chart.md), `Fluent2LineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`, `labels`. Takes `height`, `valueLabel`, `background`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `Fluent2BarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `bars`. Takes `highlight`, `onHighlight`, `hue`, `height`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `Fluent2AreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`, `labels`. Takes `height`, `valueLabel`, `background`, `showTableToggle`, `labelHeader`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `Fluent2Scatter`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `height`, `onActivePointChanged`, `interaction`, `onShowTable`.
- [Pie or donut chart](parts/pie-chart.md), `Fluent2PieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `slices`. Takes `size`, `thickness`, `center`, `background`, `showTableToggle`, `labelHeader`.
- [Heatmap](parts/heatmap.md), `Fluent2Heatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `semanticSummary`, `showLegend`, `onActiveCellChanged`, `interaction`, `onShowTable`.
- [Gauge](parts/gauge.md), `Fluent2Gauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `semanticValue` and 1 more.
- [Sparkline](parts/sparkline.md), `Fluent2Sparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `values`. Takes `hue`, `area`, `height`, `width`, `background`.
- [Stat tile](parts/stat-tile.md), `Fluent2Stat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `unit`, `delta`, `caption`, `icon`, `trend`, `size`, `framed`, `onPressed`.
- [Counter](parts/counter.md), `Fluent2Counter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `from`, `format`, `style`, `color`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
