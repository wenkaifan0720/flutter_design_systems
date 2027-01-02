# The parts of mac_os_9_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `MacOs9App`: The whole app, with light and dark mode and toasts. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 21 more.
- `MacOs9PageRoute`: Opens a page with the `Navigator`. Needs `builder`. Takes `settings`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`, `requestFocus`.
- `MacOs9Destination`: One of the main places of the app. Needs `icon`, `label`. Takes `badge`.
- `MacOs9Window`: A window that moves, collapses and changes its size. Needs `title`, `child`. Takes `icon`, `info`, `isActive`, `onActivate`, `onClose`, `onZoom`, `zoomLabel`, `isCollapsed` and 6 more.
- `MacOs9Icon`: An icon, drawn in whole pixels. First `icon`, without its name. Takes `color`.
- `MacOs9Grid`: Turns a size in Mac OS 9's pixels into logical ones. Needs `devicePixelRatio`. Takes `pixelSize`.

## Buttons

All in [buttons.md](parts/buttons.md).

- `MacOs9BevelButton`: A square button, for a tool or a picture. Needs `onPressed`, `child`. Takes `isSelected`, `statesController`.
- `MacOs9HelpButton`: A round button with a question mark. Needs `onPressed`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `MacOs9GroupBox`: A frame with a name around controls. Needs `child`. Takes `label`, `padding`.
- `MacOs9Defaults`: Has Return and Escape press the buttons of a form. Needs `child`. Takes `isDialog`.
- `MacOs9ListBox`: A list to choose one or several rows from, with a scroll bar of its own. Needs `items`, `labelOf`, `selected`, `onSelected`. Takes `multiple`, `onActivate`, `hasFrame`.
- `MacOs9DateField`: A field for a day. Needs `value`, `onChanged`. Takes `firstDate`, `lastDate`, `currentDate`, `onEditingComplete`, `labelText`, `helperText`, `errorText`.
- `MacOs9HoldToConfirm`: A button that is held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `isDestructiveAction`, `onError`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showMacOs9Dialog`: Opens a dialog and returns what it was closed with. Needs `context`, `builder`. Takes `isAlert`.
- `MacOs9Alert`: A question with a sign and its buttons. Needs `message`, `actions`. Takes `title`, `icon`, `detail`.
- `MacOs9ContextMenu`: Commands with the right button or a long press. Needs `entries`, `child`. Takes `regionLabel`.

## Actions

- [Button](parts/button.md), `MacOs9Button`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `onPressed`, `child`. Takes `icon`, `isDefault`, `isCancel`, `onLongPress`, `statesController`.
- [Icon button](parts/icon-button.md), `MacOs9IconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. Needs `onPressed`, `icon`. Takes `isSelected`, `statesController`.
- No floating action button: Nothing floats over a window's contents here: a page's main action is its default button, or a button in the app bar.
- [Button group](parts/button-group.md), `MacOs9ButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `children`.
- [Toolbar](parts/toolbar.md), `MacOs9Toolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `direction`, `overflowBuilder`, `framed`.
- [Toggle group](parts/toggle-group.md), `MacOs9ToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `options`, `selected`, `onSelectionChanged`. Takes `multiSelectionEnabled`, `emptySelectionAllowed`, `expand`.
- [Split button](parts/split-button.md), `MacOs9SplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `actions`. Takes `icon`, `menuLabel`, `menuStyle`.
- [Slide to confirm](parts/slide-to-confirm.md), `MacOs9SlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `MacOs9Link`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. Needs `onPressed`, `child`. Takes `statesController`.
- [Keyboard key](parts/keyboard-key.md), `MacOs9Kbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `label`, without its name.

## Inputs

- [Text field](parts/text-field.md), `MacOs9TextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `leading`, `trailing`, `onChanged` and 16 more.
- [Text area](parts/text-area.md), `MacOs9TextField`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `leading`, `trailing`, `onChanged` and 16 more.
- [Mentions](parts/mentions.md), `MacOs9Mentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `MacOs9SearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `controller`, `labelText`, `hintText`, `onChanged`, `onSubmitted`, `enabled`.
- [Password field](parts/password-field.md), `MacOs9PasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `onChanged`, `onSubmitted`, `textInputAction` and 3 more.
- [Input group](parts/input-group.md), `MacOs9TextField`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `leading`, `trailing`, `onChanged` and 16 more.
- [One-time code](parts/one-time-code.md), `MacOs9OtpField`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `controller`, `onChanged`, `onCompleted`, `labelText`, `helperText`, `errorText`, `obscureText` and 1 more.
- [Number field](parts/number-field.md), `MacOs9NumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `fractionDigits`, `controller`, `labelText`, `helperText` and 2 more.
- [Money field](parts/money-field.md), `MacOs9MoneyField`: A money field takes an amount in a currency, such as €1,250.00. Use it for a price, a rate or a budget. Needs `value`, `onChanged`. Takes `currencies`, `min`, `max`, `controller`, `textInputAction`, `labelText`, `hintText`, `helperText` and 1 more.
- [Phone field](parts/phone-field.md), `MacOs9PhoneField`: A phone field takes a phone number of any country and writes it as people there do. Use it where you call or text people, such as about a delivery. Needs `value`, `onChanged`. Takes `initialCountry`, `textInputAction`, `labelText`, `hintText`, `helperText`, `errorText`.
- [Select](parts/select.md), `MacOs9Select`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `items`, `value`, `onChanged`. Takes `labelText`, `labelWidth`, `helperText`, `errorText`, `statesController`, `menuStyle`.
- [Combobox](parts/combobox.md), `MacOs9Combobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Takes `options`, `onSelected`, `value`, `displayStringForOption`, `search`, `debounceDuration`, `hintText`, `helperText` and 6 more.
- [Multi-select](parts/multi-select.md), `MacOs9TagInput`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `options`, `search`, `debounceDuration`, `displayStringForOption`, `onCreate`, `maxTags`, `separators`, `controller` and 7 more.
- [Checkbox](parts/checkbox.md), `MacOs9Checkbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `tristate`, `statesController`, `label`.
- [Checkbox group](parts/checkbox-group.md), `MacOs9CheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`, `value`, `onChanged`. Takes `isEnabled`, `direction`, `labelText`, `helperText`, `errorText`, `selectAllLabel`.
- [Radio group](parts/radio-group.md), `MacOs9RadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`, `groupValue`, `labelOf`, `onChanged`. Takes `isEnabled`, `direction`.
- [Switch](parts/switch.md), `MacOs9Switch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `label`, `onText`, `offText`, `statesController`.
- [Slider](parts/slider.md), `MacOs9Slider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `min`, `max`, `divisions`, `onChangeStart`, `onChangeEnd`, `semanticFormatterCallback`, `statesController`.
- [Range slider](parts/range-slider.md), `MacOs9RangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `onChangeStart`, `onChangeEnd`, `startLabel`, `endLabel` and 1 more.
- [Segmented control](parts/segmented-control.md), `MacOs9SegmentedControl`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`, `onChanged`. Takes `expand`.
- [Chips](parts/chips.md), `MacOs9Chip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. Needs `label`. Takes `selected`, `onSelected`, `onPressed`, `onDeleted`, `deleteLabel`, `icon`, `enabled`, `statesController`.
- [Filter editor](parts/filter-editor.md), `MacOs9FilterEditor`: A filter editor is a row of conditions, such as “Due date: before Friday”, that people put together to see only a part of a list. Use it above a list or a table with several facts about each item, where people look for something else each time. Needs `fields`, `filter`, `onChanged`. Takes `currentDate`, `words`.
- [Rating](parts/rating.md), `MacOs9Rating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`, `onChanged`. Takes `count`, `allowHalf`, `readOnly`.
- [File upload](parts/file-upload.md), `MacOs9DropZone`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `child`. Takes `isDropTarget`.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `MacOs9DatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `unit`, `showTime`, `alwaysUse24HourFormat`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `selectableDayPredicate`, `labelText` and 3 more.
- [Date range picker](parts/date-range-picker.md), `MacOs9DateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `unit`, `namedRanges`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `selectableDayPredicate`, `labelText`, `helperText` and 2 more.
- [Month picker](parts/month-picker.md), `MacOs9DatePicker`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `unit`, `showTime`, `alwaysUse24HourFormat`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `selectableDayPredicate`, `labelText` and 3 more.
- [Time picker](parts/time-picker.md), `MacOs9TimeField`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `value`, `onChanged`. Takes `showSeconds`, `alwaysUse24HourFormat`, `onEditingComplete`, `labelText`, `helperText`, `errorText`.
- [Time range picker](parts/time-range-picker.md), `MacOs9TimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `alwaysUse24HourFormat`, `onEditingComplete`, `labelText`, `helperText`, `errorText`.
- [Date-time picker](parts/date-time-picker.md), `MacOs9DatePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `unit`, `showTime`, `alwaysUse24HourFormat`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `selectableDayPredicate`, `labelText` and 3 more.
- [Inline calendar](parts/calendar.md), `MacOs9Calendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `selectedDate`, `onDateChanged`. Takes `unit`, `firstDate`, `lastDate`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `selectableDayPredicate`.
- [Wheel picker](parts/wheel-picker.md), `MacOs9WheelPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `columns`, `selection`, `onChanged`. Takes `visibleItemCount`.
- [Ruler picker](parts/ruler-picker.md), `MacOs9RulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `format`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `MacOs9DialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `tickCount`, `size`, `format`, `onChangeStart`, `onChangeEnd`.
- [Colour picker](parts/color-picker.md), `MacOs9ColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `value`, `onChanged`. Takes `showAlpha`.
- [Form field](parts/form-field.md), `MacOs9TextField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `leading`, `trailing`, `onChanged` and 16 more.
- [Wizard](parts/wizard.md), `MacOs9Wizard`: A wizard is a form in steps. Each step has its own fields, and the steps stand above them. Use it for a form that is too long to look over at once, or whose questions depend on earlier answers. Needs `steps`, `onFinished`. Takes `finishLabel`, `step`, `onStepChanged`, `errorMessage`, `confirmLeave`, `onLeave`.

## Navigation

- [App bar](parts/app-bar.md), `MacOs9AppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Needs `title`. Takes `icon`, `leading`, `actions`, `automaticallyImplyLeading`.
- [Bottom navigation bar](parts/navigation-bar.md), `MacOs9NavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `destinations`, `selectedIndex`, `onDestinationSelected`.
- [Navigation rail](parts/navigation-rail.md), `MacOs9NavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Takes `leading`, `trailing`, `width`.
- [Navigation drawer](parts/navigation-drawer.md), `MacOs9NavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `sections`, `selectedIndex`, `onDestinationSelected`. Takes `header`, `footer`, `width`.
- [Tabs](parts/tabs.md), `MacOs9Tabs`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`, `selectedIndex`, `onChanged`, `child`.
- [Breadcrumbs](parts/breadcrumbs.md), `MacOs9Breadcrumbs`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `crumbs`.
- [Pagination](parts/pagination.md), `MacOs9Pagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `page`, `pageCount`, `onChanged`.
- [Table of contents](parts/table-of-contents.md), `MacOs9Contents`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `MacOs9StepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `steps`, `currentStep`.
- [Page indicator dots](parts/page-dots.md), `MacOs9PageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `pageCount`, `page`. Takes `onPageChanged`, `pageLabel`.
- [Menu bar](parts/menu-bar.md), `MacOs9MenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`. Takes `trailing`.
- [Command palette](parts/command-palette.md), `showMacOs9CommandPalette`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. First `context`, without its name. Needs `commands`. Takes `hintText`.
- [App shell](parts/app-shell.md), `MacOs9Scaffold.branches`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `selectedIndex`, `onDestinationSelected`, `branches`. Takes `navigatorKeys`, `backBehavior`, `hideBarOnPush`, `showNavigation`, `header`, `footer`, `modeForWidth`.

## Containers

- [Card](parts/card.md), `MacOs9Card`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `title`, `child`. Takes `icon`.
- [List row](parts/list-row.md), `MacOs9ListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `description`, `leading`, `trailing`, `onPressed`, `onLongPress`, `isSelected`, `onSelectedChanged`, `enabled` and 1 more.
- [Grouped list](parts/grouped-list.md), `MacOs9List`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`.
- [Section header](parts/section-header.md), `MacOs9SectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. Needs `title`. Takes `trailing`.
- [Disclosure](parts/disclosure.md), `MacOs9Disclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `label`, `child`. Takes `value`, `isExpanded`, `initiallyExpanded`, `onChanged`.
- [Accordion](parts/accordion.md), `MacOs9Accordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `multiple`, `collapsible`, `expanded`, `initiallyExpanded`, `onExpansionChanged`.
- [Table](parts/table.md), `MacOs9Table`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`, `selected`, `onSelected`. Takes `multiple`, `onActivate`, `sortColumnIndex`, `sortAscending`, `onSort`, `iconOf`, `isChecked`, `onChecked` and 1 more.
- [Data table](parts/data-table.md), `MacOs9Table`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `columns`, `rows`, `selected`, `onSelected`. Takes `multiple`, `onActivate`, `sortColumnIndex`, `sortAscending`, `onSort`, `iconOf`, `isChecked`, `onChecked` and 1 more.
- [Data grid](parts/data-grid.md), `MacOs9DataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`.
- [Divider](parts/divider.md), `MacOs9Divider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `axis`.
- [Scroll area](parts/scroll-area.md), `MacOs9ScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `child`. Takes `controller`, `horizontalController`, `alwaysShown`, `step`.
- [Resizable panels](parts/resizable-panels.md), `MacOs9SplitView`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `MacOs9CarouselView`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `children`. Takes `height`, `viewportFraction`, `loop`, `autoplay`, `initialPage`, `onPageChanged`, `controller`, `showControls`.
- [Reorderable list](parts/reorderable-list.md), `MacOs9ReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`. Takes `itemBuilder`, `keyOf`, `dragWithMouse`, `shrinkWrap`, `controller`.
- [Board](parts/board.md), `MacOs9Board`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- [Schedule](parts/schedule.md), `MacOs9Schedule`: A schedule shows events by days and hours, as a calendar app does. Use it for meetings, bookings or shifts, which have a start and an end. Needs `events`, `slotOf`, `labelOf`. Takes `eventBuilder`, `onEventPressed`, `onCreate`, `onMove`, `canMove`, `onDaysChanged`, `controller`, `views` and 6 more.
- [Animated rows](parts/animated-rows.md), `MacOs9AnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `MacOs9SwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `startActions`, `endActions`, `fullSwipe`, `initiallyOpen`, `controller`, `onOpenChanged`.
- [Pull to refresh](parts/pull-to-refresh.md), `MacOs9RefreshIndicator`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`. Takes `refreshLabel`.
- [Tree view](parts/tree-view.md), `MacOs9Tree`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `onSelected`, `onActivate`, `iconOf`, `hasFrame`.
- [Timeline](parts/timeline.md), `MacOs9Timeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `MacOs9ChatBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `side`, `text`. Takes `position`, `sender`, `avatar`, `time`, `status`, `onRetry`, `alwaysUse24HourFormat`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `MacOs9FollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `newLabel`, `onFollowingChanged`.
- [Arriving text](parts/arriving-text.md), `MacOs9ArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `MacOs9CodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`.
- [Sound bars](parts/sound-bars.md), `MacOs9SoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `MacOs9Avatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Needs `initials`. Takes `image`, `size`.
- [Avatar group](parts/avatar-group.md), `MacOs9AvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `children`. Takes `max`.
- [Count badge](parts/badge.md), `MacOs9Badge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. First `text`, without its name.
- [Tag](parts/tag.md), `MacOs9Tag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. Needs `child`. Takes `tone`, `icon`.
- [Media with fallback](parts/media.md), `MacOs9Media`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Takes `aspectRatio`, `caption`, `child`.
- [Empty state](parts/empty-state.md), `MacOs9StatusView`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `picture`, `message`, `actions`.
- [Description list](parts/description-list.md), `MacOs9DescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `entries`.

## Overlays

- [Dialog](parts/dialog.md), `showMacOs9Dialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `context`, `builder`. Takes `isAlert`.
- [Bottom sheet](parts/bottom-sheet.md), `showMacOs9BottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `context`, `builder`. Takes `title`, `actions`, `leadingActions`, `snapSizes`, `barrierDismissible`.
- [Side sheet](parts/side-sheet.md), `showMacOs9SideSheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. Needs `context`, `builder`. Takes `title`, `actions`, `edge`, `width`, `barrierDismissible`.
- [Action sheet](parts/action-sheet.md), `showMacOs9ActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. Needs `context`, `actions`. Takes `title`, `message`.
- [Popover](parts/popover.md), `MacOs9Popover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `builder`, `content`. Takes `side`, `alignEnd`, `width`.
- [Hover card](parts/hover-card.md), `MacOs9HoverCard`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `card`, `child`. Takes `width`.
- [Tooltip](parts/tooltip.md), `MacOs9Tooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`.
- [Tour](parts/tour.md), `MacOs9Tour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`, `width`.
- [Image viewer](parts/image-viewer.md), `MacOs9Thumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `MacOs9Menu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `entries`, `builder`. Takes `onOpenChanged`.
- [Toast or snackbar](parts/toast.md), `showMacOs9Toast`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `title`, `actionLabel`, `onAction`, `duration`, `persist`.
- [Banner](parts/banner.md), `MacOs9Banner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `message`. Takes `tone`, `title`, `icon`, `actions`, `onDismiss`.

## Feedback

- [Linear progress](parts/linear-progress.md), `MacOs9ProgressBar`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `value`.
- [Circular progress](parts/circular-progress.md), `MacOs9CircularProgressIndicator`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `value`, `size`.
- [Skeleton](parts/skeleton.md), `MacOs9Skeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Takes `width`, `height`.
- [Status view](parts/status-view.md), `MacOs9StatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `title`. Takes `picture`, `message`, `actions`.
- [Work mark](parts/work-mark.md), `MacOs9WorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `color`.
- [Swap](parts/swap.md), `MacOs9Swap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `MacOs9Meter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueLabel`.

## Charts

- [Line chart](parts/line-chart.md), `MacOs9LineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `categories`, `xAxis`, `formatX`, `yIncludesZero`, `height`, `valueFormat`, `semanticSummary`, `emptyLabel` and 2 more.
- [Bar chart](parts/bar-chart.md), `MacOs9BarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `values`, `categories`. Takes `highlighted`, `valueFormat`, `height`, `semanticSummary`, `onActiveChanged`, `onShowTable`.
- [Area chart](parts/area-chart.md), `MacOs9AreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `categories`, `xAxis`, `formatX`, `height`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged` and 1 more.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `MacOs9ScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `formatX`, `yIncludesZero`, `height`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged`, `onShowTable`.
- [Pie or donut chart](parts/pie-chart.md), `MacOs9PieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `slices`. Takes `size`, `legend`, `valueFormat`, `semanticSummary`, `onActiveSliceChanged`, `onShowTable`.
- [Heatmap](parts/heatmap.md), `MacOs9Heatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `cellHeight`, `legend`, `valueFormat`, `highlighted`, `semanticSummary`, `onActiveCellChanged` and 1 more.
- [Gauge](parts/gauge.md), `MacOs9Gauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `size`, `valueFormat`.
- [Sparkline](parts/sparkline.md), `MacOs9Sparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `data`. Takes `width`, `height`, `area`.
- [Stat tile](parts/stat-tile.md), `MacOs9Stat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `change`, `trend`, `increaseIsPositive`, `comparison`, `footnote`, `history`, `historySummary`.
- [Counter](parts/counter.md), `MacOs9Counter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `textStyle`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
