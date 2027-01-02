# The parts of neumorphism_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `NeumorphicApp`: The app itself: the look in light and dark mode, page motion, toasts. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorObservers` and 23 more.
- `NeumorphicScaffold`: Every page: its bar, its scrolling body, its footer with the main act. Needs `body`. Takes `topBar`, `footer`, `scroll`, `fullBleed`, `scrollController`, `rail`, `railFoot`, `railAction` and 3 more.
- `NeumorphicPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `requestFocus`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`, `barrierDismissible`.
- `NeumorphicDestination`: One place of the app shell. Needs `label`, `icon`. Takes `selectedIcon`, `enabled`.
- `NeumorphicSections`: The parts of a page under each other, at the distance their shadows need. Needs `children`. Takes `gap`.
- `NeumorphicRow`: Parts beside each other on 12 columns; under each other on a phone. Needs `spans`, `children`. Takes `from`.
- `NeumorphicPageHead`: A page's title with a small line over and under it. Needs `title`. Takes `overline`, `subtitle`, `trailing`, `chips`.
- `NeumorphicWallSet`: A heading and its parts set straight on the wall, with no slab behind them. Needs `child`. Takes `title`, `subtitle`, `trailing`, `gap`.

## Surfaces

All in [surfaces.md](parts/surfaces.md).

- `NeumorphicSlab`: A slab raised out of the wall, for whatever you give it. Needs `child`. Takes `padding`, `merge`.
- `NeumorphicWell`: A well pressed in: a chart's bed, a list of times. Needs `child`. Takes `padding`, `small`, `merge`.
- `NeumorphicIconWell`: An icon in a small pressed round. First `icon`, without its name. Takes `live`, `size`, `square`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `NeumorphicTextFormField`: A text field that is checked in a form. Needs `labelText`. Takes `controller`, `initialValue`, `hintText`, `helperText`, `leading`, `trailing`, `keyboardType`, `textInputAction` and 13 more.
- `NeumorphicFormGroup`: Any control with its label over it and its help under it. Needs `labelText`, `child`. Takes `helperText`.
- `NeumorphicFieldset`: Controls that answer one question together. Needs `children`. Takes `labelText`, `helperText`, `errorText`, `required`, `enabled`, `direction`.
- `NeumorphicSwitchRow`: A setting with its switch. Needs `label`, `value`. Takes `subtitle`, `onChanged`, `leading`.
- `NeumorphicDateField`: A day in a form. Needs `labelText`, `value`, `onChanged`. Takes `firstDate`, `lastDate`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `hintText`, `helperText` and 1 more.
- `NeumorphicChoices`: One of a few options as tiles. Needs `options`. Takes `value`, `onChanged`.
- `NeumorphicList`: Rows with a crease between them, on a slab or a card. Needs `children`.
- `NeumorphicKvRow`: A label and its value on one line. Needs `label`, `value`. Takes `isFirst`, `live`.
- `NeumorphicTotalRow`: A list's last line: what it adds up to. Needs `label`, `value`.
- `NeumorphicTodoRow`: A thing to do: a round check and its text. Needs `title`. Takes `note`, `value`, `live`, `onChanged`, `isFirst`.
- `NeumorphicStepRow`: One timed step of a list. Needs `time`, `title`. Takes `value`, `state`, `isFirst`.
- `NeumorphicHoldToConfirm`: A key that goes in and fills while it is held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.

## Figures and dials

All in [figures-and-dials.md](parts/figures-and-dials.md).

- `NeumorphicFigure`: The one large number of a card. Needs `value`. Takes `unit`, `delta`, `icon`.
- `NeumorphicStats`: A few small figures, each in a well. First `items`, without its name. Takes `gap`, `side`.
- `NeumorphicDial`: The knob a page is about: something is set on it. Needs `value`, `figure`. Takes `min`, `max`, `now`, `step`, `major`, `label`, `labelIcon`, `sub` and 5 more.
- `NeumorphicSpanDial`: The same dial, counting time. Needs `start`, `end`, `elapsed`, `total`, `figure`. Takes `tag`, `unit`, `title`, `note`, `noteMark`, `compact`.
- `NeumorphicMiniDial`: The small dial, to show or set one value beside others. Needs `value`, `figure`. Takes `min`, `max`, `now`, `live`, `size`.
- `NeumorphicColumnBars`: A few periods as bars in a well, the current one in the accent. Needs `values`. Takes `labels`, `now`, `forecast`, `nowLabel`, `forecastLabel`, `format`, `semanticSummary`, `showTableToggle` and 1 more.
- `NeumorphicShareBars`: How a total splits, a bar for each part. Needs `rows`. Takes `title`, `semanticSummary`, `interaction`.
- `NeumorphicShapeMark`: Three shapes that tell kinds apart without a colour. First `shape`, without its name. Takes `size`.
- `NeumorphicMonogram`: Initials on a raised cap: a person. First `initials`, without its name. Takes `size`, `led`.
- `NeumorphicLed`: A small lit point: this is on. Takes `size`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showNeumorphicDialog`: Opens a dialog and waits for its answer. First `context`, without its name. Needs `builder`. Takes `barrierDismissible`, `useRootNavigator`, `closeLabel`.
- `NeumorphicActionSheet`: What can be done to one thing, from the foot of a phone. Needs `actions`, `onSelected`. Takes `title`, `message`, `onCancel`, `cancelLabel`.
- `NeumorphicSheet`: A panel at one side of the page. Needs `title`, `child`. Takes `actions`, `onClose`.
- `NeumorphicContextMenu`: Commands on a right click or a long press. Needs `menuChildren`, `child`. Takes `regionLabel`, `mergeSemantics`, `controller`, `onOpenChanged`.

## Actions

- [Button](parts/button.md), `NeumorphicButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `child`. Takes `icon`, `leading`, `onPressed`, `wide`, `busy`, `showBusy`, `alignment`, `size` and 1 more.
- [Icon button](parts/icon-button.md), `NeumorphicIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. First `icon`, without its name. Takes `onPressed`, `size`, `iconSize`, `badge`, `badgeLabel`, `selected`.
- No floating action button: a button floating over the page would stack one raised part on others; give the page's main action its own place instead, at the end of its column, the foot of the screen or the side bar
- [Button group](parts/button-group.md), `NeumorphicButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `items`.
- [Toolbar](parts/toolbar.md), `NeumorphicToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `direction`, `overflowBuilder`.
- [Toggle group](parts/toggle-group.md), `NeumorphicToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `items`, `selected`. Takes `onChanged`, `multiple`, `allowEmpty`.
- [Split button](parts/split-button.md), `NeumorphicSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `actions`. Takes `menuLabel`.
- [Slide to confirm](parts/slide-to-confirm.md), `NeumorphicSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `NeumorphicLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. Needs `child`. Takes `onPressed`, `alignment`, `busy`, `showBusy`, `leading`.
- [Keyboard key](parts/keyboard-key.md), `NeumorphicKbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `keys`, without its name.

## Inputs

- [Text field](parts/text-field.md), `NeumorphicTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `initialValue`, `label`, `labelText`, `hint`, `hintText`, `helper`, `helperText` and 22 more.
- [Text area](parts/text-area.md), `NeumorphicTextArea`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `initialValue`, `labelText`, `hintText`, `helperText`, `errorText`, `maxLines`, `suggestion` and 4 more.
- [Mentions](parts/mentions.md), `NeumorphicMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `NeumorphicSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Needs `hintText`. Takes `labelText`, `controller`, `enabled`, `onChanged`, `onSubmitted`, `clearLabel`, `onEditingComplete`, `errorText` and 3 more.
- [Password field](parts/password-field.md), `NeumorphicPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `labelText`, `hintText`, `helperText`, `errorText`, `onChanged`, `onSubmitted`, `textInputAction` and 2 more.
- [Input group](parts/input-group.md), `NeumorphicInputGroup`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `labelText`, `controller`, `hintText`, `prefix`, `suffix`, `leading`, `trailing`, `onChanged` and 5 more.
- [One-time code](parts/one-time-code.md), `NeumorphicInputOtp`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `length`, `controller`, `labelText`, `helperText`, `errorText`, `onChanged`, `onCompleted`, `onSubmitted` and 7 more.
- [Number field](parts/number-field.md), `NeumorphicNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `unit`, `helperText`, `labelText`, `errorText`.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `NeumorphicSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `options`. Takes `value`, `onChanged`, `labelText`, `hintText`, `helperText`, `errorText`.
- [Combobox](parts/combobox.md), `NeumorphicCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Needs `options`. Takes `search`, `debounceDuration`, `labelText`, `hintText`, `value`, `onSelected`, `displayStringForOption`, `isOptionEnabled` and 4 more.
- [Multi-select](parts/multi-select.md), `NeumorphicMultiSelect`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `options`, `search`, `debounceDuration`, `labelText`, `hintText`, `displayStringForOption`, `isOptionEnabled`, `onCreate` and 3 more.
- [Checkbox](parts/checkbox.md), `NeumorphicCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`. Takes `onChanged`, `tristate`, `isError`.
- [Checkbox group](parts/checkbox-group.md), `NeumorphicCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `labelText`, `helperText`, `errorText`, `required`, `isEnabled` and 2 more.
- [Radio group](parts/radio-group.md), `NeumorphicRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `options`. Takes `value`, `onChanged`, `errorText`.
- [Switch](parts/switch.md), `NeumorphicSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`. Takes `onChanged`.
- [Slider](parts/slider.md), `NeumorphicSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`. Takes `min`, `max`, `divisions`, `onChanged`, `onChangeEnd`, `valueLabel`, `mouseCursor`.
- [Range slider](parts/range-slider.md), `NeumorphicRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `label`, `labelText`, `min`, `max`, `divisions`, `minGap`, `valueLabel`.
- [Segmented control](parts/segmented-control.md), `NeumorphicSegmentedButton`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `segments`. Takes `value`, `onChanged`.
- [Chips](parts/chips.md), `NeumorphicChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. Needs `label`. Takes `icon`, `leading`, `trailingIcon`, `onPressed`, `onDeleted`, `deleteLabel`, `isEnabled`, `selected` and 2 more.
- No filter editor: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `NeumorphicRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`. Takes `count`, `onChanged`, `enabled`, `size`.
- [File upload](parts/file-upload.md), `NeumorphicFileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Takes `title`, `hint`, `buttonLabel`, `onPressed`, `active`, `acceptsDrops`, `files`, `onRemove` and 1 more.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `NeumorphicDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Takes `value`, `onChanged`, `firstDate`, `lastDate`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers` and 1 more.
- [Date range picker](parts/date-range-picker.md), `NeumorphicDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Takes `controller`, `firstDate`, `lastDate`, `initialDateRange`, `namedRanges`, `unit`, `currentDate`, `firstWeekday` and 4 more.
- [Month picker](parts/month-picker.md), `NeumorphicDateField`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `labelText`, `value`, `onChanged`. Takes `firstDate`, `lastDate`, `unit`, `currentDate`, `firstWeekday`, `showWeekNumbers`, `hintText`, `helperText` and 1 more.
- [Time picker](parts/time-picker.md), `NeumorphicTimePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Takes `value`, `onChanged`, `minuteStep`, `twentyFour`, `hourLabel`, `minuteLabel`, `periodLabel`, `errorText`.
- [Time range picker](parts/time-range-picker.md), `NeumorphicTimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `minuteStep`, `alwaysUse24HourFormat`.
- [Date-time picker](parts/date-time-picker.md), `NeumorphicDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `labelText`, `value`, `onChanged`, `firstDate`, `lastDate`. Takes `initialTime`, `helperText`, `errorText`, `currentDate`, `selectable`, `alwaysUse24HourFormat`.
- [Inline calendar](parts/calendar.md), `NeumorphicCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Takes `controller`, `firstDate`, `lastDate`, `initialDate`, `months`, `onChanged`, `unit`, `firstWeekday` and 1 more.
- [Wheel picker](parts/wheel-picker.md), `NeumorphicWheelPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `items`, `value`, `onChanged`. Takes `displayStringForOption`, `rows`, `looping`, `width`.
- [Ruler picker](parts/ruler-picker.md), `NeumorphicRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `label`, `valueFormat`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `NeumorphicKnob`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`. Takes `onChanged`, `divisions`, `semanticFormatter`, `onChangeStart`, `onChangeEnd`.
- [Colour picker](parts/color-picker.md), `NeumorphicColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Takes `controller`, `initialColor`, `onChanged`, `showAlpha`, `label`, `labelText`.
- [Form field](parts/form-field.md), `NeumorphicFormField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Needs `child`. Takes `label`, `labelText`, `helper`, `helperText`, `error`, `errorText`, `required`, `enabled` and 1 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `NeumorphicAppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `subtitle`, `leading`, `actions`.
- [Bottom navigation bar](parts/navigation-bar.md), `NeumorphicNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `action`, `header`.
- [Navigation rail](parts/navigation-rail.md), `NeumorphicNavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `leading`, `trailing`, `width`.
- [Navigation drawer](parts/navigation-drawer.md), `NeumorphicNavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`, `width`.
- [Tabs](parts/tabs.md), `NeumorphicTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`. Takes `selectedIndex`, `onChanged`, `badges`.
- [Breadcrumbs](parts/breadcrumbs.md), `NeumorphicBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `crumbs`.
- [Pagination](parts/pagination.md), `NeumorphicPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `count`, `page`. Takes `onChanged`.
- [Table of contents](parts/table-of-contents.md), `NeumorphicContents`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `NeumorphicStepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `count`, `currentStep`, `name`. Takes `phase`.
- [Page indicator dots](parts/page-dots.md), `NeumorphicPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `count`, `selectedIndex`. Takes `onChanged`, `individualTargets`.
- [Menu bar](parts/menu-bar.md), `NeumorphicMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`.
- [Command palette](parts/command-palette.md), `NeumorphicCommand`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. Needs `commands`. Takes `onRun`, `hintText`, `maxHeight`.
- [App shell](parts/app-shell.md), `NeumorphicAppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `branches`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`, `navigatorKeys`, `backBehavior`, `hideBarOnPush`, `sidebarWidth`.

## Containers

- [Card](parts/card.md), `NeumorphicCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Takes `title`, `subtitle`, `trailing`, `gap`, `children`, `merge`.
- [List row](parts/list-row.md), `NeumorphicListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `subtitle`, `note`, `leading`, `trailing`, `action`, `onPressed`, `selected`, `isFirst` and 2 more.
- [Grouped list](parts/grouped-list.md), `NeumorphicListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`. Takes `label`, `footer`.
- [Section header](parts/section-header.md), `NeumorphicSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. Needs `title`. Takes `subtitle`, `trailing`.
- [Disclosure](parts/disclosure.md), `NeumorphicDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `subtitle`, `initiallyExpanded`, `expanded`, `onExpansionChanged`, `enabled`, `isFirst`, `value`, `headingLevel`.
- [Accordion](parts/accordion.md), `NeumorphicAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`, `headingLevel`.
- [Table](parts/table.md), `NeumorphicTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `stackBelow`.
- [Data table](parts/data-table.md), `NeumorphicDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cell`. Takes `cellBuilder`, `selectable`, `onActivate`, `detailBuilder`.
- No data grid: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have one so far. A data table sorts and selects some dozens of rows.
- [Divider](parts/divider.md), `NeumorphicDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `space`, `indent`, `endIndent`.
- [Scroll area](parts/scroll-area.md), `NeumorphicScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `child`. Takes `controller`, `axis`, `thumbVisibility`.
- [Resizable panels](parts/resizable-panels.md), `NeumorphicResizable`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `initialFraction`, `minFirst`, `minSecond`, `onChanged`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- [Carousel](parts/carousel.md), `NeumorphicCarouselView`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `children`. Takes `height`, `initialPage`, `controller`, `onChanged`, `stepsBesideDots`.
- [Reorderable list](parts/reorderable-list.md), `NeumorphicReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`, `itemBuilder`. Takes `shrinkWrap`.
- [Board](parts/board.md), `NeumorphicBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- No schedule: only Fluent and Minimal have one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `NeumorphicAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- [Swipe actions](parts/swipe-actions.md), `NeumorphicSwipeActions`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `startActions`, `endActions`, `initiallyOpen`.
- No pull to refresh: its spinner sat over the list's first row, and a pull to refresh that opens a gap at the top of the list isn't built yet
- [Tree view](parts/tree-view.md), `NeumorphicTreeView`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `labelBuilder`, `onActivate`, `iconOf`.
- [Timeline](parts/timeline.md), `NeumorphicTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `stops`.
- [Chat bubble](parts/chat-bubble.md), `NeumorphicMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `text`. Takes `outgoing`, `position`, `sender`, `time`, `status`, `onRetry`, `alwaysUse24HourFormat`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `NeumorphicFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `NeumorphicArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `NeumorphicCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `NeumorphicSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `NeumorphicAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. First `initials`, without its name. Takes `image`, `size`, `selected`, `name`.
- [Avatar group](parts/avatar-group.md), `NeumorphicAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. First `faces`, without its name. Takes `most`, `total`, `size`, `onPressed`.
- [Count badge](parts/badge.md), `NeumorphicBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. First `count`, without its name. Takes `max`, `child`.
- [Tag](parts/tag.md), `NeumorphicTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. Needs `label`.
- [Media with fallback](parts/media.md), `NeumorphicMedia`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Takes `image`, `child`, `glyph`, `aspect`, `fit`, `alignment`, `width`.
- [Empty state](parts/empty-state.md), `NeumorphicEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `body`, `icon`.
- [Description list](parts/description-list.md), `NeumorphicDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. First `items`, without its name.

## Overlays

- [Dialog](parts/dialog.md), `NeumorphicDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `message`, `content`, `actions`, `mark`.
- [Bottom sheet](parts/bottom-sheet.md), `NeumorphicBottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Takes `title`, `child`, `slivers`, `controller`, `actions`, `onClose`, `closeLabel`, `showClose` and 1 more.
- [Side sheet](parts/side-sheet.md), `showNeumorphicSheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. First `context`, without its name. Needs `builder`. Takes `edge`, `width`, `useRootNavigator`.
- [Action sheet](parts/action-sheet.md), `showNeumorphicActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. First `context`, without its name. Needs `actions`. Takes `title`, `message`, `cancelLabel`, `useRootNavigator`.
- [Popover](parts/popover.md), `NeumorphicPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `trigger`, `content`. Takes `side`, `align`, `width`.
- [Hover card](parts/hover-card.md), `NeumorphicHoverCard`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `child`, `content`. Takes `width`, `openDelay`.
- [Tooltip](parts/tooltip.md), `NeumorphicTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `wait`.
- [Tour](parts/tour.md), `NeumorphicTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`, `width`.
- [Image viewer](parts/image-viewer.md), `NeumorphicThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `showNeumorphicMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. First `context`, without its name. Needs `anchor`, `items`. Takes `width`, `matchWidth`, `align`, `useRootNavigator`, `label`, `closeLabel`, `textStart`.
- [Toast or snackbar](parts/toast.md), `showNeumorphicSnackBar`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, without its name. Needs `message`. Takes `title`, `tone`, `actionLabel`, `onAction`, `duration`, `bottom`, `dismissLabel`.
- [Banner](parts/banner.md), `NeumorphicBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `message`. Takes `title`, `tone`, `mark`, `action`, `onDismiss`, `dismissLabel`, `live`.

## Feedback

- [Linear progress](parts/linear-progress.md), `NeumorphicLinearProgressIndicator`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `label`. Takes `value`, `note`, `quiet`.
- [Circular progress](parts/circular-progress.md), `NeumorphicCircularProgressIndicator`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `value`, `color`, `size`.
- [Skeleton](parts/skeleton.md), `NeumorphicSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. First `lines`, without its name.
- [Status view](parts/status-view.md), `NeumorphicStatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `status`. Takes `title`, `message`, `actionLabel`, `onAction`.
- [Work mark](parts/work-mark.md), `NeumorphicWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`.
- [Swap](parts/swap.md), `NeumorphicSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `NeumorphicMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `label`, `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `valueLabel`.

## Charts

- [Line chart](parts/line-chart.md), `NeumorphicLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `labels`, `band`, `summary`, `height`, `format`, `loading`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `NeumorphicBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `series`. Takes `labels`, `band`, `summary`, `height`, `format`, `loading`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `NeumorphicAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `labels`, `band`, `summary`, `height`, `format`, `loading`, `showTableToggle`, `labelHeader`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `NeumorphicScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `height`, `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged`, `onShowTable` and 1 more.
- [Pie or donut chart](parts/pie-chart.md), `NeumorphicPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `slices`. Takes `total`, `caption`, `summary`, `size`, `format`, `loading`, `showTableToggle`, `labelHeader`.
- [Heatmap](parts/heatmap.md), `NeumorphicHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `formatValue`, `highlight`, `legend`, `semanticSummary`, `emptyLabel` and 3 more.
- [Gauge](parts/gauge.md), `NeumorphicGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`, `figure`, `name`. Takes `min`, `max`, `now`, `note`, `noteIcon`, `live`, `onPressed`.
- [Sparkline](parts/sparkline.md), `NeumorphicSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `values`. Takes `summary`, `width`, `height`, `format`.
- [Stat tile](parts/stat-tile.md), `NeumorphicStatTile`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `valueParts`, `delta`, `deltaUp`, `deltaGood`, `detail`, `footnote`, `history`, `historySummary`.
- [Counter](parts/counter.md), `NeumorphicCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `textStyle`, `stagger`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
