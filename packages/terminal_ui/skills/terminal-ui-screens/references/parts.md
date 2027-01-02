# The parts of terminal_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Screen

All in [screen.md](parts/screen.md).

- `TermApp`: The app itself: light and dark theme, page transitions, toasts. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 22 more.
- `TermScreen`: Every page: its top bar and its scrolling body. Needs `title`, `body`. Takes `subtitle`, `leading`, `automaticallyImplyLeading`, `actions`, `maxCols`, `alignment`.
- `TermPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `maintainState`, `fullscreenDialog`.
- `TermNavigationDestination`: A page of the app in a TermScaffold, with its shortcut. Needs `label`. Takes `glyph`, `shortcut`, `badge`.
- `TermStatusLine`: The line at the bottom: what is going on, and the shortcuts. Takes `mode`, `segments`, `keys`.
- `TermStatusSegment`: A text in the status line. First `text`, without its name. Takes `color`.
- `TermGrid`: The size of a cell, for all widths and heights. Takes `fontSize`, `lineHeight`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `TermFieldset`: Controls that belong together, under one label. Needs `children`. Takes `labelText`, `helperText`, `errorText`, `required`, `enabled`, `direction`.
- `TermTimeField`: A field to type a time. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `label`, `helper`, `step`, `errorText`.
- `TermHoldToConfirm`: A button that has to be held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showTermConfirmDialog`: Asks a yes or no question and waits for the answer. Needs `context`, `title`, `message`, `confirmLabel`. Takes `cancelLabel`, `isDestructiveAction`, `typedConfirmation`, `sheet`.
- `showTermDialog`: Opens a dialog of your own. Needs `context`, `builder`. Takes `barrierDismissible`, `isAlert`, `useRootNavigator`.
- `showTermSheet`: Opens a sheet at the bottom. Needs `context`, `builder`. Takes `barrierDismissible`, `isAlert`, `useRootNavigator`, `dialogFrom`.
- `showTermActionSheet`: A few actions for one thing. Needs `context`, `actions`. Takes `title`, `message`, `cancelLabel`, `dialogFrom`.
- `TermContextMenu`: A menu on a right click or a long press. Needs `menuChildren`, `child`. Takes `regionLabel`, `mergeSemantics`.

## Drawing

All in [drawing.md](parts/drawing.md).

- `TermBracketSet`: The brackets around buttons, checkboxes and chips, for the whole app. Takes `button`, `checkbox`, `radio`, `chip`, `toggle`, `cell`.
- `TermSpinnerFrames`: The characters of the loading animation. First `frames`, without its name. Takes `interval`.
- `TermBarGlyphs`: The characters of progress bars and meters. Needs `full`, `empty`. Takes `partials`.
- `TermCrt`: The effects of an old screen; none by default. Takes `glow`, `glowRadius`, `scanlines`, `scanlinePitch`, `tint`, `vignette`.
- `TermPagePattern`: Bars across the background of the page; none by default. Needs `color`. Takes `lines`, `gap`.
- `TermPageGround`: The background of a page with its bars, for a page that is no TermScreen or TermScaffold. Needs `child`.

## Actions

- [Button](parts/button.md), `TermButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `label`. Takes `onPressed`, `shortcut`, `isDestructiveAction`.
- [Icon button](parts/icon-button.md), `TermIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. Needs `glyph`. Takes `onPressed`, `selected`.
- No floating action button: a terminal floats nothing over its text: the screen's main action is the filled [ button ] in its top bar or at its foot, with its key in the status line
- [Button group](parts/button-group.md), `TermButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `children`.
- [Toolbar](parts/toolbar.md), `TermToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `direction`, `overflowBuilder`.
- [Toggle group](parts/toggle-group.md), `TermToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `options`, `selected`, `onSelectionChanged`, `labelOf`. Takes `labelBuilder`, `multiSelectionEnabled`, `emptySelectionAllowed`, `isEnabled`.
- [Split button](parts/split-button.md), `TermSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `actions`. Takes `filled`, `menuLabel`.
- [Slide to confirm](parts/slide-to-confirm.md), `TermSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `TermLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. Needs `label`. Takes `onPressed`.
- [Keyboard key](parts/keyboard-key.md), `TermKey`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `keys`, without its name.

## Inputs

- [Text field](parts/text-field.md), `TermTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper` and 21 more.
- [Text area](parts/text-area.md), `TermTextField`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper` and 21 more.
- [Mentions](parts/mentions.md), `TermMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `TermTextField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper` and 21 more.
- [Password field](parts/password-field.md), `TermPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper` and 3 more.
- [Input group](parts/input-group.md), `TermTextField`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper` and 21 more.
- [One-time code](parts/one-time-code.md), `TermOtpField`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `controller`, `onChanged`, `onCompleted`, `enabled`, `errorText`, `obscureText`.
- [Number field](parts/number-field.md), `TermNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `unit`, `errorText`.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `TermSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `items`, `value`, `onChanged`. Takes `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper`, `error`.
- [Combobox](parts/combobox.md), `TermCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Needs `options`. Takes `displayStringForOption`, `onSelected`, `value`, `isOptionEnabled`, `labelText`, `hintText`, `helperText`, `label` and 11 more.
- [Multi-select](parts/multi-select.md), `TermTagInput`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `options`, `displayStringForOption`, `isOptionEnabled`, `onCreate`, `labelText`, `hintText`, `helperText`, `label` and 9 more.
- [Checkbox](parts/checkbox.md), `TermCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `label`, `tristate`, `isError`.
- [Checkbox group](parts/checkbox-group.md), `TermCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `labelText`, `helperText`, `errorText`, `required`, `isEnabled` and 2 more.
- [Radio group](parts/radio-group.md), `TermRadio`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `value`. Takes `groupValue`, `onChanged`, `enabled`, `label`, `trailing`, `isError`.
- [Switch](parts/switch.md), `TermSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `label`.
- [Slider](parts/slider.md), `TermSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `divisions`, `semanticFormatterCallback`.
- [Range slider](parts/range-slider.md), `TermRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `startLabel`, `endLabel`, `semanticFormatterCallback`.
- [Segmented control](parts/segmented-control.md), `TermToggleGroup`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `options`, `selected`, `onSelectionChanged`, `labelOf`. Takes `labelBuilder`, `multiSelectionEnabled`, `emptySelectionAllowed`, `isEnabled`.
- [Chips](parts/chips.md), `TermChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. Needs `label`, `selected`, `onSelected`.
- No filter editor: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `TermRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`, `onChanged`. Takes `max`, `showCount`.
- [File upload](parts/file-upload.md), `TermFileField`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `files`, `onBrowse`. Takes `onRemoved`, `labelText`, `hintText`, `helperText`, `label`, `hint`, `helper`, `errorText` and 1 more.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `TermDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `hintText`, `helperText`, `errorText`, `label`, `helper`, `error`, `unit` and 3 more.
- [Date range picker](parts/date-range-picker.md), `TermDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `hintText`, `helperText`, `errorText`, `label`, `helper`, `error`, `unit` and 4 more.
- [Month picker](parts/month-picker.md), `TermDatePicker`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `hintText`, `helperText`, `errorText`, `label`, `helper`, `error`, `unit` and 3 more.
- [Time picker](parts/time-picker.md), `TermTimeField`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `label`, `helper`, `step`, `errorText`.
- [Time range picker](parts/time-range-picker.md), `TermTimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `label`, `helper`, `error`, `alwaysUse24HourFormat`.
- [Date-time picker](parts/date-time-picker.md), `TermDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `initialTime`, `labelText`, `helperText`, `errorText`, `currentDate`, `alwaysUse24HourFormat`.
- [Inline calendar](parts/calendar.md), `TermCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `controller`. Takes `onChanged`, `months`, `firstWeekday`, `showWeekNumbers`, `namedRanges`.
- No wheel picker: a wheel spins values past a lens, which a grid of fixed cells cannot draw: a value is typed (a time steps with the arrows) or chosen from a list
- [Ruler picker](parts/ruler-picker.md), `TermRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `label`, `valueFormat`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `TermDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `label`, `valueFormat`, `tickCount`, `size` and 2 more.
- [Colour picker](parts/color-picker.md), `TermColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `controller`. Takes `lines`.
- [Form field](parts/form-field.md), `TermTextField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `label`, `hint`, `helper` and 21 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `TermTopBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Needs `title`. Takes `leading`, `subtitle`, `actions`.
- [Bottom navigation bar](parts/navigation-bar.md), `TermNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `destinations`, `selectedIndex`, `onDestinationSelected`.
- [Navigation rail](parts/navigation-rail.md), `TermNavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `destinations`, `selectedIndex`, `onDestinationSelected`.
- [Navigation drawer](parts/navigation-drawer.md), `TermSideBar`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Takes `title`, `children`.
- [Tabs](parts/tabs.md), `TermTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`, `selectedIndex`, `onTap`. Takes `showNumbers`.
- [Breadcrumbs](parts/breadcrumbs.md), `TermBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `crumbs`.
- [Pagination](parts/pagination.md), `TermPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `page`, `pageCount`, `onChanged`.
- [Table of contents](parts/table-of-contents.md), `TermContents`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `TermSteps`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `steps`.
- [Page indicator dots](parts/page-dots.md), `TermPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `count`, `index`. Takes `onChanged`.
- [Menu bar](parts/menu-bar.md), `TermMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- [Command palette](parts/command-palette.md), `TermCommandPalette`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. Needs `commands`. Takes `onSelected`, `hintText`, `emptyText`, `title`, `maxLines`, `controller`, `raised`.
- [App shell](parts/app-shell.md), `TermScaffold`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `body`. Takes `topBar`, `statusLine`, `destinations`, `selectedIndex`, `onDestinationSelected`, `title`.

## Containers

- [Card](parts/card.md), `TermPane`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `child`. Takes `title`, `trailing`, `trailingColor`, `footer`, `focused`, `raised`, `padding`.
- [List row](parts/list-row.md), `TermListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `leading`, `subtitle`, `trailing`, `onTap`, `selected`, `enabled`, `titleCols`, `stacked` and 2 more.
- [Grouped list](parts/grouped-list.md), `TermPane`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `child`. Takes `title`, `trailing`, `trailingColor`, `footer`, `focused`, `raised`, `padding`.
- [Section header](parts/section-header.md), `TermSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. Needs `title`. Takes `trailing`.
- [Disclosure](parts/disclosure.md), `TermDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `initiallyExpanded`, `onExpansionChanged`, `value`, `headingLevel`.
- [Accordion](parts/accordion.md), `TermAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`, `headingLevel`.
- [Table](parts/table.md), `TermTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`.
- [Data table](parts/data-table.md), `TermDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cellBuilder`. Takes `widths`, `selectable`, `onActivate`, `detailBuilder`.
- [Data grid](parts/data-grid.md), `TermDataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`.
- [Divider](parts/divider.md), `TermDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `label`.
- [Scroll area](parts/scroll-area.md), `TermScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `axis`, `visibility`.
- [Resizable panels](parts/resizable-panels.md), `TermSplitView`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- No carousel: a carousel slides cards sideways under a finger, and Terminal's structure never travels: a set of pages is a list, or tabs with page dots
- [Reorderable list](parts/reorderable-list.md), `TermReorderableList`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`. Takes `itemBuilder`, `keyOf`, `shrinkWrap`.
- [Board](parts/board.md), `TermBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnCols`, `padding`, `controller`.
- No schedule: only Fluent and Minimal have one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `TermAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- No swipe actions: swiping a row aside moves the structure, which Terminal never does: a row's actions are its keys and a menu on the row
- [Pull to refresh](parts/pull-to-refresh.md), `TermPullToRefresh`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`.
- [Tree view](parts/tree-view.md), `TermTree`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `labelBuilder`, `onActivate`.
- [Timeline](parts/timeline.md), `TermTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `TermMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `text`. Takes `outgoing`, `position`, `sender`, `time`, `status`, `onRetry`, `alwaysUse24HourFormat`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `TermFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `TermArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `TermCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `TermSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `TermAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Needs `name`. Takes `lines`.
- [Avatar group](parts/avatar-group.md), `TermAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `names`. Takes `max`.
- [Count badge](parts/badge.md), `TermBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. Needs `count`. Takes `tone`, `max`.
- [Tag](parts/tag.md), `TermTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. Needs `label`. Takes `tone`, `onDeleted`, `focused`.
- [Media with fallback](parts/media.md), `TermMedia`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Needs `alt`. Takes `image`, `caption`, `lines`, `fit`.
- [Empty state](parts/empty-state.md), `TermEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `message`, `glyph`, `action`.
- [Description list](parts/description-list.md), `TermDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `items`.

## Overlays

- [Dialog](parts/dialog.md), `TermDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `content`, `actions`, `footer`, `cols`.
- [Bottom sheet](parts/bottom-sheet.md), `TermSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `child`. Takes `title`, `actions`, `footer`, `cols`.
- [Side sheet](parts/side-sheet.md), `TermSideSheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. Needs `child`. Takes `title`, `footer`.
- [Action sheet](parts/action-sheet.md), `showTermActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. Needs `context`, `actions`. Takes `title`, `message`, `cancelLabel`, `dialogFrom`.
- [Popover](parts/popover.md), `TermPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `anchorBuilder`, `builder`. Takes `title`, `cols`, `align`.
- [Hover card](parts/hover-card.md), `TermHoverCard`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `child`, `builder`. Takes `title`, `cols`, `controller`.
- [Tooltip](parts/tooltip.md), `TermTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `content`.
- [Tour](parts/tour.md), `TermTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`, `width`.
- [Image viewer](parts/image-viewer.md), `TermThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `TermMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `anchorBuilder`, `items`. Takes `cols`, `align`.
- [Toast or snackbar](parts/toast.md), `showTermToast`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, without its name. Needs `message`. Takes `title`, `tone`, `actionLabel`, `onAction`, `duration`.
- [Banner](parts/banner.md), `TermBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `message`. Takes `tone`, `title`, `action`.

## Feedback

- [Linear progress](parts/linear-progress.md), `TermProgressBar`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `value`. Takes `cols`, `showPercent`, `color`.
- [Circular progress](parts/circular-progress.md), `TermSpinner`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `color`.
- [Skeleton](parts/skeleton.md), `TermSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Takes `lines`, `cols`.
- [Status view](parts/status-view.md), `TermStatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `status`, `title`. Takes `message`, `action`.
- [Work mark](parts/work-mark.md), `TermWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`.
- [Swap](parts/swap.md), `TermSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `TermMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `value`, `label`. Takes `reading`, `cols`, `high`, `full`.

## Charts

- [Line chart](parts/line-chart.md), `TermLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `lines`, `min`, `max`, `xLabels`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `TermBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `bars`. Takes `max`, `unit`, `showTableToggle`, `labelHeader`, `interaction`.
- [Area chart](parts/area-chart.md), `TermAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `lines`, `min`, `max`, `xLabels`, `showTableToggle`, `labelHeader`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `TermScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `height`, `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged`, `onShowTable` and 1 more.
- No pie or donut chart: slices are angles, and a text grid draws lengths: a share is a bar of blocks, which reads to the eighth of a cell
- [Heatmap](parts/heatmap.md), `TermHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `formatValue`, `highlight`, `legend`, `semanticSummary`, `emptyLabel` and 3 more.
- [Gauge](parts/gauge.md), `TermGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `cols` and 1 more.
- [Sparkline](parts/sparkline.md), `TermSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `values`. Takes `cols`.
- [Stat tile](parts/stat-tile.md), `TermStat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `valueParts`, `delta`, `deltaUp`, `deltaGood`, `detail`, `footnote`, `history`, `historySummary`.
- [Counter](parts/counter.md), `TermCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `textStyle`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
