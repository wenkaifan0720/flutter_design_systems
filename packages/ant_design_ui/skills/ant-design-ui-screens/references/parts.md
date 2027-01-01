# The parts of ant_design_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `AntApp`: The app itself: theme, dark theme, page motion, messages. AntApp.router takes a router. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 21 more.
- `AntHost`: Round every page of an app that stands on another app widget. Needs `child`. Takes `theme`, `darkTheme`, `device`, `brightness`, `scrollBehavior`.
- `AntPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`, `requestFocus`.
- `AntPage`: A page in a router's list of pages. Needs `child`. Takes `maintainState`, `fullscreenDialog`, `allowSnapshotting`, `canPop`, `onPopInvoked`, `name`, `arguments`.
- `AntMenu`: The app's places in an AntSider, or along the top. Needs `items`, `value`, `onChanged`. Takes `mode`, `collapsed`, `dark`, `initiallyOpen`.
- `AntNavBarAction`: An icon to press in an AntNavBar. Needs `icon`, `onPressed`. Takes `label`.
- `showAntConfirm`: Asks before something is done that can't be undone; gives true, false or null. Needs `context`, `title`. Takes `content`, `okLabel`, `cancelLabel`, `type`, `danger`.
- `AntActionBar`: What can be done with the rows that are chosen, at the foot of a table. Needs `count`, `label`, `onClear`, `child`. Takes `actions`, `clearLabel`.

## Forms

All in [forms.md](parts/forms.md).

- `AntForm`: The fields of a form, evenly spaced and of one size. Needs `children`. Takes `size`, `variant`, `labelPosition`, `labelWidth`.
- `AntField`: A name and a line of help round a control that has none of its own. Needs `child`. Takes `labelText`, `helperText`, `errorText`, `required`, `enabled`, `mergeSemantics`.
- `AntUploadList`: The files that were taken, on their way or there. Needs `files`.
- `AntUploadPictures`: The pictures that were taken, in small squares. Needs `files`. Takes `onAdd`, `addLabel`, `maxCount`.
- `AntHoldToConfirm`: A button that has to be held, for a step that should never happen by accident. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- `AntColorPanel`: All colours, open on the page. Needs `value`, `onChanged`. Takes `showAlpha`, `presets`.

## People and agents

All in [people-and-agents.md](parts/people-and-agents.md).

- `AntSender`: The field where someone writes to a person or an agent. Needs `onSubmitted`, `sendLabel`. Takes `isGenerating`, `onStop`, `stopLabel`, `controller`, `hintText`, `leading`, `attachments`, `actions` and 2 more.
- `AntContextMenu`: Commands on a right click or a long press. Needs `items`, `child`.

## Actions

- [Button](parts/button.md), `AntButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `onPressed`, `child`. Takes `onLongPress`, `icon`, `iconAtEnd`, `type`, `danger`, `ghost`, `shape`, `size` and 3 more.
- [Icon button](parts/icon-button.md), `AntButton.icon`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. Needs `onPressed`, `icon`. Takes `onLongPress`, `type`, `danger`, `ghost`, `shape`, `size`, `loading`, `statesController`.
- [Floating action button](parts/floating-action-button.md), `AntFloatButton`: A floating action button stays within reach while the page scrolls. Use it for the one thing people most often start on this screen, such as a new note. Needs `icon`, `onPressed`. Takes `label`, `primary`, `square`, `statesController`.
- [Button group](parts/button-group.md), `AntCompact`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `children`.
- [Toolbar](parts/toolbar.md), `AntToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `direction`, `overflowBuilder`, `framed`.
- [Toggle group](parts/toggle-group.md), `AntRadioGroup.buttons`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `options`, `groupValue`, `labelOf`, `onChanged`. Takes `itemBuilder`, `isEnabled`, `solid`, `size`, `required`, `labelText`, `helperText`, `errorText`.
- [Split button](parts/split-button.md), `AntCompact`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `children`.
- [Slide to confirm](parts/slide-to-confirm.md), `AntSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `AntLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. Needs `onPressed`, `child`. Takes `danger`, `statesController`.
- [Keyboard key](parts/keyboard-key.md), `AntKbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `label`, without its name.

## Inputs

- [Text field](parts/text-field.md), `AntInput`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `prefix`, `suffix`, `allowClear` and 24 more.
- [Text area](parts/text-area.md), `AntInput`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `prefix`, `suffix`, `allowClear` and 24 more.
- [Mentions](parts/mentions.md), `AntMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `AntSearch`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `controller`, `labelText`, `hintText`, `size`, `allowClear`, `showButton`, `enterButton`, `onChanged` and 2 more.
- [Password field](parts/password-field.md), `AntPassword`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `prefix`, `onChanged`, `onSubmitted` and 7 more.
- [Input group](parts/input-group.md), `AntInput`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `prefix`, `suffix`, `allowClear` and 24 more.
- [One-time code](parts/one-time-code.md), `AntOtp`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `controller`, `onChanged`, `onCompleted`, `labelText`, `helperText`, `errorText`, `obscureText` and 3 more.
- [Number field](parts/number-field.md), `AntInputNumber`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `fractionDigits`, `prefix`, `suffix`, `controls` and 9 more.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `AntSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `options`, `value`, `onChanged`. Takes `labelText`, `hintText`, `helperText`, `errorText`, `required`, `prefix`, `size`, `variant` and 3 more.
- [Combobox](parts/combobox.md), `AntAutoComplete`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Needs `onSelected`. Takes `options`, `search`, `debounceDuration`, `displayStringForOption`, `descriptionOf`, `iconOf`, `value`, `labelText` and 13 more.
- [Multi-select](parts/multi-select.md), `AntMultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `options`, `search`, `debounceDuration`, `displayStringForOption`, `isOptionEnabled`, `onCreate`, `maxCount`, `separators` and 9 more.
- [Checkbox](parts/checkbox.md), `AntCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `tristate`, `isError`, `label`, `statesController`.
- [Checkbox group](parts/checkbox-group.md), `AntCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`, `value`, `onChanged`. Takes `isEnabled`, `direction`, `labelText`, `helperText`, `errorText`, `required`, `selectAllLabel`.
- [Radio group](parts/radio-group.md), `AntRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`, `groupValue`, `labelOf`, `onChanged`. Takes `itemBuilder`, `isEnabled`, `direction`, `required`, `labelText`, `helperText`, `errorText`.
- [Switch](parts/switch.md), `AntSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `checkedChild`, `uncheckedChild`, `size`, `loading`, `statesController`.
- [Slider](parts/slider.md), `AntSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `min`, `max`, `divisions`, `marks`, `showTicks`, `fillFrom`, `tooltip`, `showTooltip` and 4 more.
- [Range slider](parts/range-slider.md), `AntRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `marks`, `showTicks`, `tooltip`, `showTooltip` and 5 more.
- [Segmented control](parts/segmented-control.md), `AntSegmented`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`, `onChanged`. Takes `size`, `block`.
- [Chips](parts/chips.md), `AntCheckableTag`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. Needs `checked`, `onChanged`, `child`. Takes `icon`, `statesController`.
- No filter editor: only Minimal has it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `AntRate`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`, `onChanged`. Takes `count`, `allowHalf`, `size`, `icon`.
- [File upload](parts/file-upload.md), `AntUploadZone`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `title`, `onPressed`. Takes `hint`, `icon`, `isDropTarget`.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `AntDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `showTime`, `alwaysUse24HourFormat`, `currentDate`, `selectableDayPredicate`, `labelText`, `hintText`, `helperText`, `errorText` and 4 more.
- [Date range picker](parts/date-range-picker.md), `AntDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `currentDate`, `selectableDayPredicate`, `namedRanges`, `labelText`, `hintText`, `helperText`, `errorText`, `required` and 3 more.
- No month picker: only Minimal has it so far; a select takes a month from a list.
- [Time picker](parts/time-picker.md), `AntTimePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `value`, `onChanged`. Takes `showSeconds`, `minuteStep`, `alwaysUse24HourFormat`, `labelText`, `hintText`, `helperText`, `errorText`, `required` and 3 more.
- No time range picker: only Minimal has it so far; two time pickers take the start and the end.
- [Date-time picker](parts/date-time-picker.md), `AntDatePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `showTime`, `alwaysUse24HourFormat`, `currentDate`, `selectableDayPredicate`, `labelText`, `hintText`, `helperText`, `errorText` and 4 more.
- [Inline calendar](parts/calendar.md), `AntCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `firstDate`, `lastDate`, `onDateChanged`. Takes `selectedDate`, `currentDate`, `selectableDayPredicate`, `months`.
- [Wheel picker](parts/wheel-picker.md), `AntPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `columns`, `selection`, `onChanged`. Takes `visibleItemCount`.
- [Ruler picker](parts/ruler-picker.md), `AntRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `format`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `AntDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `tickCount`, `size`, `format`, `onChangeStart`, `onChangeEnd`.
- [Colour picker](parts/color-picker.md), `AntColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `value`, `onChanged`. Takes `showAlpha`, `showText`, `presets`, `size`.
- [Form field](parts/form-field.md), `AntInput`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `prefix`, `suffix`, `allowClear` and 24 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `AntNavBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `subtitle`, `leading`, `actions`, `automaticallyImplyLeading`, `backLabel`, `line`.
- [Bottom navigation bar](parts/navigation-bar.md), `AntTabBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `items`, `selectedIndex`, `onChanged`. Takes `line`.
- [Navigation rail](parts/navigation-rail.md), `AntSider`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `child`. Takes `collapsed`, `onCollapsed`, `width`, `collapsedWidth`, `dark`, `header`, `footer`.
- [Navigation drawer](parts/navigation-drawer.md), `AntSider`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `child`. Takes `collapsed`, `onCollapsed`, `width`, `collapsedWidth`, `dark`, `header`, `footer`.
- [Tabs](parts/tabs.md), `AntTabs`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`, `selectedIndex`, `onChanged`. Takes `type`, `size`, `centered`, `extra`.
- [Breadcrumbs](parts/breadcrumbs.md), `AntBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`. Takes `separator`.
- [Pagination](parts/pagination.md), `AntPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `page`, `pageCount`, `onChanged`. Takes `size`.
- No table of contents: only Minimal has it so far. RawContents of ui_core finds the headings and goes to them; draw the list with your design system's text and colours.
- [Step progress](parts/step-progress.md), `AntSteps`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `steps`, `current`. Takes `onChanged`, `direction`, `titleBelow`, `small`.
- [Page indicator dots](parts/page-dots.md), `AntPageIndicator`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `pageCount`, `page`. Takes `onPageChanged`, `onPicture`, `pageLabel`.
- [Menu bar](parts/menu-bar.md), `AntMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- [Command palette](parts/command-palette.md), `showAntCommandPalette`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. Needs `context`, `commands`. Takes `hintText`.
- [App shell](parts/app-shell.md), `AntLayout`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `child`. Takes `header`, `sider`, `footer`, `navBar`, `tabBar`.

## Containers

- [Card](parts/card.md), `AntCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Takes `title`, `extra`, `cover`, `actions`, `size`, `bordered`, `onPressed`, `statesController` and 1 more.
- [List row](parts/list-row.md), `AntListItem`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `description`, `leading`, `extra`, `arrow`, `onPressed`, `onLongPress`, `isSelected`, `enabled` and 1 more.
- [Grouped list](parts/grouped-list.md), `AntList`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`. Takes `header`, `footer`, `bordered`, `inset`, `split`, `size`.
- [Section header](parts/section-header.md), `AntDivider`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. Takes `align`, `dashed`, `plain`, `size`, `child`.
- [Disclosure](parts/disclosure.md), `AntCollapse`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `panels`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `accordion`, `bordered`, `ghost`, `arrowAtEnd`, `size` and 1 more.
- [Accordion](parts/accordion.md), `AntCollapse`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `panels`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `accordion`, `bordered`, `ghost`, `arrowAtEnd`, `size` and 1 more.
- [Table](parts/table.md), `AntTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `size`, `bordered`.
- [Data table](parts/data-table.md), `AntDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cellBuilder`. Takes `selectable`, `onActivate`, `detailBuilder`, `flexOf`, `size`, `bordered`, `selectAllLabel`.
- [Data grid](parts/data-grid.md), `AntDataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`, `size`, `bordered`.
- [Divider](parts/divider.md), `AntDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `align`, `dashed`, `plain`, `size`, `child`.
- [Scroll area](parts/scroll-area.md), `AntScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `axis`, `alwaysShown`, `focusable`.
- [Resizable panels](parts/resizable-panels.md), `AntSplitter`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `AntCarousel`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `itemCount`, `itemBuilder`. Takes `controller`, `initialPage`, `viewportFraction`, `loop`, `autoplayInterval`, `onPageChanged`, `showIndicator`, `showArrows` and 1 more.
- [Reorderable list](parts/reorderable-list.md), `AntReorderableList`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`. Takes `itemBuilder`, `keyOf`, `longPressToDrag`, `shrinkWrap`, `controller`.
- [Board](parts/board.md), `AntBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- No schedule: only Minimal has one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `AntAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `AntSwipeAction`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `startActions`, `endActions`, `fullSwipe`, `controller`, `onOpenChanged`.
- [Pull to refresh](parts/pull-to-refresh.md), `AntRefreshIndicator`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`. Takes `pullText`, `releaseText`, `refreshLabel`.
- [Tree view](parts/tree-view.md), `AntTree`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `iconOf`, `showLine`, `checked`, `onCheckedChanged`, `onActivate`.
- [Timeline](parts/timeline.md), `AntTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `items`.
- [Chat bubble](parts/chat-bubble.md), `AntChatBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `side`, `text`. Takes `position`, `sender`, `time`, `status`, `onRetry`, `alwaysUse24HourFormat`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `AntFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `AntArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `AntCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `AntSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `AntAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Takes `child`, `initials`, `icon`, `hue`, `square`, `size`, `dimension`.
- [Avatar group](parts/avatar-group.md), `AntAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `children`. Takes `max`, `size`, `dimension`, `square`.
- [Count badge](parts/badge.md), `AntBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. Needs `count`. Takes `overflowCount`, `showZero`, `size`, `hue`, `child`.
- [Tag](parts/tag.md), `AntTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. Needs `child`. Takes `icon`, `hue`, `status`, `variant`, `onClose`, `closeLabel`.
- [Media with fallback](parts/media.md), `AntImage`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Needs `images`. Takes `index`, `child`, `coverText`, `onPressed`.
- [Empty state](parts/empty-state.md), `AntEmpty`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Takes `description`, `image`, `picture`, `child`.
- [Description list](parts/description-list.md), `AntDescriptions`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `items`. Takes `title`, `extra`, `bordered`, `vertical`, `columns`, `size`.

## Overlays

- [Dialog](parts/dialog.md), `showAntModal`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `context`, `builder`. Takes `barrierDismissible`.
- [Bottom sheet](parts/bottom-sheet.md), `showAntPopup`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `context`, `builder`. Takes `barrierDismissible`, `showCloseButton`.
- [Side sheet](parts/side-sheet.md), `showAntDrawer`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. Needs `context`, `builder`. Takes `title`, `extra`, `footer`, `edge`, `width`, `barrierDismissible`, `showCloseButton`.
- [Action sheet](parts/action-sheet.md), `showAntActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. Needs `context`, `actions`. Takes `extra`, `cancelLabel`, `dialogFrom`.
- [Popover](parts/popover.md), `AntPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `builder`, `content`. Takes `title`, `placement`, `width`, `arrow`.
- [Hover card](parts/hover-card.md), `AntPopover.hover`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `child`, `content`. Takes `title`, `placement`, `width`, `arrow`.
- [Tooltip](parts/tooltip.md), `AntTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `child`. Takes `message`, `richMessage`, `placement`, `hue`, `wait`.
- [Tour](parts/tour.md), `AntTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`.
- [Image viewer](parts/image-viewer.md), `AntImage`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`. Takes `index`, `child`, `coverText`, `onPressed`.
- [Menu](parts/menu.md), `AntDropdown`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `builder`. Takes `alignEnd`.
- [Toast or snackbar](parts/toast.md), `showAntMessage`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `type`, `actionLabel`, `onAction`, `duration`, `persist`.
- [Banner](parts/banner.md), `AntAlert`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `title`. Takes `description`, `status`, `showIcon`, `icon`, `banner`, `action`, `onClose`.

## Feedback

- [Linear progress](parts/linear-progress.md), `AntProgress`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `value`. Takes `success`, `status`, `showInfo`, `size`, `thickness`, `steps`, `info`.
- [Circular progress](parts/circular-progress.md), `AntSpin`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `size`, `spinning`, `description`, `child`.
- [Skeleton](parts/skeleton.md), `AntSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Takes `avatar`, `title`, `rows`, `round`, `active`.
- [Status view](parts/status-view.md), `AntResult`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `title`. Takes `status`, `icon`, `subtitle`, `actions`, `child`.
- [Work mark](parts/work-mark.md), `AntWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`.
- [Swap](parts/swap.md), `AntSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `AntMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. First `parts`, without its name. Takes `total`, `freeLabel`, `formatValue`, `legend`, `onActivePartChanged`, `labelText`, `thickness`.

## Charts

- [Line chart](parts/line-chart.md), `AntLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `categories`, `xAxis`, `formatX`, `yIncludesZero`, `height`, `valueFormat`, `highlighted`, `semanticSummary` and 4 more.
- [Bar chart](parts/bar-chart.md), `AntBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `series`, `categories`. Takes `horizontal`, `showValues`, `height`, `valueFormat`, `highlighted`, `semanticSummary`, `interaction`, `emptyLabel` and 2 more.
- [Area chart](parts/area-chart.md), `AntAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `categories`, `xAxis`, `formatX`, `height`, `valueFormat`, `highlighted`, `semanticSummary`, `interaction` and 3 more.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `AntScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `formatX`, `yIncludesZero`, `height`, `valueFormat`, `highlighted`, `semanticSummary`, `interaction`, `emptyLabel` and 2 more.
- [Pie or donut chart](parts/pie-chart.md), `AntPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `slices`. Takes `size`, `innerRadius`, `center`, `legend`, `valueFormat`, `highlighted`, `semanticSummary`, `interaction` and 2 more.
- [Heatmap](parts/heatmap.md), `AntHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `cellHeight`, `valueFormat`, `highlighted`, `showLegend`, `semanticSummary`, `interaction` and 2 more.
- [Gauge](parts/gauge.md), `AntGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `size`, `valueFormat` and 1 more.
- [Sparkline](parts/sparkline.md), `AntSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `values`. Takes `width`, `height`, `filled`.
- [Stat tile](parts/stat-tile.md), `AntStatistic`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `title`, `value`. Takes `prefix`, `suffix`, `change`, `trend`, `increaseIsPositive`, `comparison`, `child`.
- [Counter](parts/counter.md), `AntCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `textStyle`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
