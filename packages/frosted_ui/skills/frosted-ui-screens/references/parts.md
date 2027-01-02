# The parts of frosted_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `FrostedApp`: The app itself: theme, dark theme, background, toasts, page motion. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 23 more.
- `FrostedScaffold`: Every page: its bar, its scrolling body, its footer with the main act. Needs `body`. Takes `topBar`, `footer`, `scroll`, `padding`, `lights`, `maxWidth`.
- `FrostedPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`.
- `FrostedButtonRow`: Two or three buttons in a page's footer. Needs `children`. Takes `columns`.
- `FrostedActionBar`: A footer with a sum or a summary beside the one act (a checkout). Needs `label`, `onPressed`. Takes `summary`, `detail`, `busy`, `floating`.
- `FrostedWordmark`: The app's name at the head of the sidebar. First `name`, without its name. Takes `form`, `glyph`, `logo`.
- `FrostedErrorState`: A pane that says what couldn't be loaded, with a button to try again. Needs `title`. Takes `message`, `onRetry`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `FrostedSettingsGroup`: Settings of one subject in a pane, a line between each two. Needs `children`. Takes `title`.
- `FrostedSwitchRow`: A setting with its switch; the whole row turns it. Needs `label`, `value`, `onChanged`. Takes `note`, `readOnly`.
- `FrostedValueRow`: A setting that opens a page or a sheet; its answer in value, what the setting does in subtitle. Needs `title`, `onPressed`. Takes `subtitle`, `value`, `enabled`.
- `FrostedCheckRow`: A checkbox with its words as one row. Needs `label`, `value`. Takes `note`, `onChanged`, `enabled`, `tristate`.
- `FrostedFormSection`: The fields of a form in a pane, evenly spaced; bare on a sheet. Needs `children`. Takes `title`, `bare`.
- `FrostedFormField`: A label, a help text and an error round an input that has none. Needs `child`. Takes `labelText`, `label`, `helperText`, `helper`, `errorText`, `error`, `required`, `enabled` and 1 more.
- `FrostedTextFormField`: A text field that is checked in Flutter's Form. Takes `labelText`, `label`, `controller`, `initialValue`, `hintText`, `hint`, `helperText`, `helper` and 19 more.
- `FrostedDateField`: A day in a form, chosen from a calendar. Needs `value`, `onChanged`. Takes `labelText`, `label`, `firstDate`, `lastDate`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers` and 6 more.
- `FrostedDateRangeField`: A first and a last day in a form. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `label`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `namedRanges`, `hintText` and 5 more.
- `FrostedAmountField`: Money typed into a form. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `onEditingComplete`, `controller`, `inputFormatters` and 9 more.
- `FrostedFieldPair`: Two short fields on one line. First `first`, `second`, without their names.
- `FrostedFilterChipGroup`: One filter out of a row of chips over a list. Needs `options`, `value`, `onChanged`.
- `FrostedChoices`: One of a few short options as chips in a form. Needs `options`. Takes `value`, `onChanged`.
- `FrostedIconPicker`: One icon out of a grid. Needs `icons`, `value`, `onChanged`. Takes `label`, `labelled`.
- `FrostedPickerRow`: A choice with a mark and two lines that opens a list. Needs `label`, `title`, `onPressed`. Takes `leading`, `subtitle`, `trailing`.
- `FrostedRowGroup`: Rows without a pane, for a page that is one list. Needs `children`. Takes `timeline`, `hairlines`.
- `FrostedRowEnd`: An amount over a small note at a row's end. Needs `amount`. Takes `note`, `noteIcon`, `noteTone`.

## Marks and figures

All in [marks-and-figures.md](parts/marks-and-figures.md).

- `FrostedCardHeader`: A pane's title, with a note or a small control at its end. First `title`, without its name. Takes `trailing`.
- `FrostedMonogram`: A name's initials on a tinted square, before a row. First `name`, without its name. Takes `hue`, `size`, `label`.
- `FrostedIconMark`: An icon on a tinted square, before a row. First `icon`, without its name. Takes `hue`, `size`, `quiet`, `label`.
- `FrostedHueDot`: A dot in a category's colour. First `color`, without its name.
- `FrostedAmount`: Money in a row or a column, green with a plus when it comes in. First `amount`, without its name. Takes `signed`, `size`, `cents`, `color`, `textAlign`.
- `FrostedMoney`: The one large sum of a page; leave FrostedSpacing.s8 between it and a line under it. First `amount`, without its name. Takes `flow`, `size`, `sign`, `cents`, `fit`, `color`, `unsigned`, `tabular`.
- `FrostedStats`: Two or three small figures together in a pane, each a FrostedFigure. Needs `children`. Takes `variant`.
- `FrostedPercent`: A percentage as a figure. First `percent`, without its name. Takes `size`, `color`.
- `FrostedTrack`: One bar cut into parts of a whole. Needs `bands`. Takes `size`, `pace`, `paceLabel`, `scaleStart`, `scaleEnd`, `scaleGap`, `label`, `legend` and 2 more.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `FrostedSheet`: A sheet for a short form or a choice; it gives back what was chosen. Needs `title`, `children`. Takes `foot`, `edge`, `onClose`.
- `FrostedContextMenu`: Commands on a right click or a long press. Needs `items`, `child`.
- `FrostedNudge`: One line of advice inside a pane, with a small button. First `text`, without its name. Takes `icon`, `ok`, `action`.

## Actions

- [Button](parts/button.md), `FrostedButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `child`, `onPressed`. Takes `icon`, `expand`, `size`.
- [Icon button](parts/icon-button.md), `FrostedIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. First `icon`, without its name. Takes `onPressed`, `selected`, `size`, `badge`.
- No floating action button: Frosted's one act stands in the navigation bar's middle (FrostedNavAction) or at the page's foot, never floating over the content.
- [Button group](parts/button-group.md), `FrostedButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `items`.
- [Toolbar](parts/toolbar.md), `FrostedButtonGroup`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `items`.
- [Toggle group](parts/toggle-group.md), `FrostedToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `segments`, `selected`, `onSelectionChanged`. Takes `multiSelectionEnabled`, `emptySelectionAllowed`.
- [Split button](parts/split-button.md), `FrostedSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `actions`. Takes `menuLabel`, `glass`.
- [Slide to confirm](parts/slide-to-confirm.md), `FrostedSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `FrostedLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. First `text`, without its name. Needs `link`, `onPressed`. Takes `linkKey`, `textAlign`.
- [Keyboard key](parts/keyboard-key.md), `FrostedKbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `label`, without its name. Takes `semanticsLabel`.

## Inputs

- [Text field](parts/text-field.md), `FrostedTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `onEditingComplete`, `controller`, `hintText` and 18 more.
- [Text area](parts/text-area.md), `FrostedTextArea`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `labelText`, `label`, `value`, `onChanged`, `controller`, `hintText`, `hint`, `helperText` and 8 more.
- [Mentions](parts/mentions.md), `FrostedMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `hueOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `FrostedSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `hintText`, `value`, `onChanged`, `onSubmitted`, `controller`, `labelText`, `onClear`, `clearLabel` and 1 more.
- [Password field](parts/password-field.md), `FrostedPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `controller`, `hintText`, `hint` and 6 more.
- [Input group](parts/input-group.md), `FrostedInputGroup`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `labelText`, `label`, `prefix`, `suffix`, `value`, `onChanged`, `onSubmitted`, `controller` and 9 more.
- [One-time code](parts/one-time-code.md), `FrostedInputOtp`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `labelText`, `label`, `onChanged`, `onCompleted`, `onSubmitted`, `controller`, `errorText` and 8 more.
- [Number field](parts/number-field.md), `FrostedNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `labelText`, `label`, `step`, `min`, `max`, `note`, `unit`, `money` and 1 more.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `FrostedSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `options`. Takes `value`, `onChanged`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper` and 2 more.
- [Combobox](parts/combobox.md), `FrostedCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Takes `labelText`, `label`, `options`, `search`, `debounceDuration`, `value`, `onSelected`, `isOptionEnabled` and 10 more.
- [Multi-select](parts/multi-select.md), `FrostedMultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `labelText`, `label`, `options`, `search`, `debounceDuration`, `isOptionEnabled`, `displayStringForOption`, `onCreate` and 8 more.
- [Checkbox](parts/checkbox.md), `FrostedCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`. Takes `onChanged`, `error`, `tristate`.
- [Checkbox group](parts/checkbox-group.md), `FrostedCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `isEnabled`, `labelText`, `helperText`, `errorText`, `required` and 2 more.
- [Radio group](parts/radio-group.md), `FrostedRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`. Takes `labelText`, `label`, `value`, `onChanged`, `errorText`, `error`.
- [Switch](parts/switch.md), `FrostedSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `readOnly`.
- [Slider](parts/slider.md), `FrostedSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `min`, `max`, `divisions`, `semanticFormatterCallback`, `onChangeStart`, `onChangeEnd`, `mouseCursor`.
- [Range slider](parts/range-slider.md), `FrostedRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `semanticFormatterCallback`, `onChangeStart`, `onChangeEnd`, `startLabel` and 1 more.
- [Segmented control](parts/segmented-control.md), `FrostedSegmentedButton`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`, `value`, `onChanged`, `label`. Takes `fill`, `labelled`.
- [Chips](parts/chips.md), `FrostedChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. First `label`, without its name. Takes `onPressed`, `selected`, `onDeleted`, `deleteLabel`, `icon`, `isEnabled`.
- No filter editor: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `FrostedRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`. Takes `onChanged`, `max`, `allowHalf`, `size`.
- [File upload](parts/file-upload.md), `FrostedFileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Takes `labelText`, `label`, `onPressed`, `files`, `onRemoved`, `hintText`, `hint`, `dragging` and 3 more.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `FrostedDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Takes `value`, `onChanged`, `firstDate`, `lastDate`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers` and 2 more.
- [Date range picker](parts/date-range-picker.md), `FrostedDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `unit`, `currentDate`, `months`, `firstWeekday`, `showWeekNumbers`, `namedRanges` and 1 more.
- [Month picker](parts/month-picker.md), `FrostedDateField`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `value`, `onChanged`. Takes `labelText`, `label`, `firstDate`, `lastDate`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers` and 6 more.
- [Time picker](parts/time-picker.md), `FrostedTimePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Takes `value`, `onChanged`, `minuteInterval`, `errorText`.
- [Time range picker](parts/time-range-picker.md), `FrostedTimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `labelText`, `label`, `helperText`, `helper`, `errorText`, `error`, `alwaysUse24HourFormat`.
- [Date-time picker](parts/date-time-picker.md), `FrostedDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `label`, `helperText`, `helper`, `errorText`, `error`, `currentDate`, `initialTime` and 1 more.
- [Inline calendar](parts/calendar.md), `FrostedCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `unit`, `currentDate`, `months`, `firstWeekday`, `showWeekNumbers`, `selectableDayPredicate`.
- [Wheel picker](parts/wheel-picker.md), `FrostedWheelPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `options`, `value`. Takes `onChanged`, `looping`, `width`.
- [Ruler picker](parts/ruler-picker.md), `FrostedRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `format`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `FrostedDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `format`, `label`, `size`, `onChangeStart` and 1 more.
- [Colour picker](parts/color-picker.md), `FrostedColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `value`, `onChanged`. Takes `showAlpha`, `showHex`.
- [Form field](parts/form-field.md), `FrostedTextField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `onEditingComplete`, `controller`, `hintText` and 18 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `FrostedAppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `caption`, `leading`, `backLabel`, `actions`, `bellKey`, `avatarKey`.
- [Bottom navigation bar](parts/navigation-bar.md), `FrostedNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `accessory`, `solid`.
- [Navigation rail](parts/navigation-rail.md), `FrostedNavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `leading`, `trailing`.
- [Navigation drawer](parts/navigation-drawer.md), `FrostedNavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`, `brand`, `profileCurrent`, `noneCurrent`, `solid`.
- [Tabs](parts/tabs.md), `FrostedTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`. Takes `selectedIndex`, `onChanged`, `expand`, `badges`.
- [Breadcrumbs](parts/breadcrumbs.md), `FrostedBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`.
- [Pagination](parts/pagination.md), `FrostedPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `pageCount`, `selectedIndex`. Takes `onChanged`.
- [Table of contents](parts/table-of-contents.md), `FrostedContents`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `FrostedStepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `count`, `currentStep`, `name`. Takes `phase`.
- [Page indicator dots](parts/page-dots.md), `FrostedPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `pageCount`, `selectedIndex`. Takes `onChanged`, `position`.
- [Menu bar](parts/menu-bar.md), `FrostedMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- [Command palette](parts/command-palette.md), `FrostedCommand`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. Needs `commands`. Takes `onSelected`, `hintText`, `width`, `maxHeight`, `labelText`.
- [App shell](parts/app-shell.md), `FrostedAppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `branches`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`, `navigatorKeys`, `backBehavior`, `hideBarOnPush`, `sidebarWidth`.

## Containers

- [Card](parts/card.md), `FrostedCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `child`. Takes `padding`, `onPressed`.
- [List row](parts/list-row.md), `FrostedListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `leading`, `meta`, `trailing`, `mid`, `action`, `onPressed`, `opensInPlace`, `enabled` and 2 more.
- [Grouped list](parts/grouped-list.md), `FrostedListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `rows`. Takes `title`, `aside`, `trailing`, `tile`, `timeline`, `hairlines`, `label`.
- [Section header](parts/section-header.md), `FrostedSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. First `title`, without its name. Takes `aside`, `trailing`.
- [Disclosure](parts/disclosure.md), `FrostedDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `meta`, `leading`, `initiallyExpanded`, `expanded`, `onExpansionChanged`, `value`, `headingLevel`.
- [Accordion](parts/accordion.md), `FrostedAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`.
- [Table](parts/table.md), `FrostedTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `minColumnWidth`, `semanticsLabel`.
- [Data table](parts/data-table.md), `FrostedDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cellBuilder`. Takes `selectable`, `onActivate`, `detailBuilder`.
- [Data grid](parts/data-grid.md), `FrostedDataGrid`: A data grid is a table of thousands of rows whose cells people can select, copy and change. Use it for records people work through, such as the time entries of a year. Needs `controller`. Takes `layout`, `onLayoutChanged`, `onRowsChanged`, `cellBuilder`.
- [Divider](parts/divider.md), `FrostedDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `height`, `thickness`, `indent`, `endIndent`, `color`.
- [Scroll area](parts/scroll-area.md), `FrostedScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `axis`, `alwaysShown`, `focusable`.
- [Resizable panels](parts/resizable-panels.md), `FrostedResizable`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `FrostedCarouselView`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `children`. Takes `height`, `viewportFraction`, `loop`, `autoplay`, `controller`, `onPageChanged`, `stepsBesideDots`.
- [Reorderable list](parts/reorderable-list.md), `FrostedReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `itemBuilder`, `labelOf`. Takes `keyOf`, `shrinkWrap`, `controller`, `padding`.
- [Board](parts/board.md), `FrostedBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- No schedule: only Fluent and Minimal have one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `FrostedAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `FrostedSwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `leading`, `trailing`, `fullSwipe`, `initiallyOpen`.
- [Pull to refresh](parts/pull-to-refresh.md), `FrostedRefreshIndicator`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`.
- [Tree view](parts/tree-view.md), `FrostedTreeView`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `leadingOf`, `onActivate`.
- [Timeline](parts/timeline.md), `FrostedTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `FrostedMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `side`, `text`. Takes `child`, `position`, `sender`, `time`, `status`, `onRetry`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `FrostedFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `FrostedArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `FrostedCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `FrostedSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `FrostedAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. First `initials`, without its name. Takes `image`, `size`, `name`, `onPressed`, `selected`, `dimmed`.
- [Avatar group](parts/avatar-group.md), `FrostedAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. First `names`, without its name. Takes `size`, `max`, `total`.
- [Count badge](parts/badge.md), `FrostedBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. First `count`, without its name. Takes `child`, `label`, `max`, `isLabelVisible`.
- [Tag](parts/tag.md), `FrostedTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. First `label`, without its name. Takes `icon`, `tone`, `variant`, `figure`, `lead`.
- [Media with fallback](parts/media.md), `FrostedMedia`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Takes `image`, `seed`, `aspect`, `radius`, `fit`, `label`, `child`.
- [Empty state](parts/empty-state.md), `FrostedEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `body`, `actionLabel`, `actionIcon`, `onAction`, `actionKey`.
- [Description list](parts/description-list.md), `FrostedDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `children`. Takes `grid`.

## Overlays

- [Dialog](parts/dialog.md), `FrostedDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `message`, `content`, `actions`, `confirmLabel`, `cancelLabel`, `onConfirm`, `onCancel`, `isDestructiveAction`.
- [Bottom sheet](parts/bottom-sheet.md), `FrostedBottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `child`. Takes `title`, `actions`, `onClose`.
- [Side sheet](parts/side-sheet.md), `FrostedSheet.showSide`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. First `context`, without its name. Needs `title`, `builder`. Takes `foot`, `edge`, `width`.
- [Action sheet](parts/action-sheet.md), `FrostedActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. Needs `actions`. Takes `title`, `message`, `cancelLabel`.
- [Popover](parts/popover.md), `FrostedPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `builder`, `content`. Takes `child`, `width`, `placement`, `controller`, `onOpenChanged`.
- [Hover card](parts/hover-card.md), `FrostedHoverCard`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `child`, `content`. Takes `width`, `placement`, `controller`.
- [Tooltip](parts/tooltip.md), `FrostedTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `waitDuration`, `showDuration`.
- [Tour](parts/tour.md), `FrostedTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`.
- [Image viewer](parts/image-viewer.md), `FrostedThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `FrostedMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `onSelected`. Takes `title`, `width`.
- [Toast or snackbar](parts/toast.md), `showFrostedSnackBar`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `title`, `tone`, `icon`, `actionLabel`, `onAction`.
- [Banner](parts/banner.md), `FrostedBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `icon`, `title`, `body`. Takes `padding`.

## Feedback

- [Linear progress](parts/linear-progress.md), `FrostedLinearProgressIndicator`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `label`. Takes `value`, `valueLabel`, `minHeight`.
- [Circular progress](parts/circular-progress.md), `FrostedCircularProgressIndicator`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `value`, `label`, `valueLabel`, `size`, `strokeWidth`.
- [Skeleton](parts/skeleton.md), `FrostedSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Takes `width`, `height`, `shape`.
- [Status view](parts/status-view.md), `FrostedStatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Takes `message`.
- [Work mark](parts/work-mark.md), `FrostedWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`.
- [Swap](parts/swap.md), `FrostedSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `FrostedMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. First `fraction`, without its name. Needs `hue`. Takes `over`, `size`, `label`.

## Charts

- [Line chart](parts/line-chart.md), `FrostedLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `label`, `series`. Takes `labels`, `format`, `current`, `curved`, `height`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `FrostedBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `label`, `series`. Takes `labels`, `format`, `current`, `height`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `FrostedAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `label`, `series`. Takes `labels`, `format`, `current`, `curved`, `height`, `showTableToggle`, `labelHeader`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `FrostedScatter`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `height`, `onActivePointChanged`, `interaction`, `onShowTable`.
- [Pie or donut chart](parts/pie-chart.md), `FrostedPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `label`, `slices`. Takes `center`, `donut`, `size`, `showLegend`, `showTableToggle`, `labelHeader`.
- [Heatmap](parts/heatmap.md), `FrostedHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `semanticSummary`, `showLegend`, `onActiveCellChanged`, `interaction`, `onShowTable`.
- [Gauge](parts/gauge.md), `FrostedGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `semanticValue` and 1 more.
- [Sparkline](parts/sparkline.md), `FrostedSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. First `values`, without its name. Needs `label`. Takes `color`, `area`, `height`, `width`, `format`.
- [Stat tile](parts/stat-tile.md), `FrostedStat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `valueParts`, `change`, `trend`, `increaseIsPositive`, `comparison`, `history`, `historySummary`, `footnote` and 2 more.
- [Counter](parts/counter.md), `FrostedCounter.number`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. First `amount`, without its name. Takes `format`, `textStyle`, `duration`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
