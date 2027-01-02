# The parts of retro_desktop_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## Page

All in [page.md](parts/page.md).

- `RetroDesktopApp`: The whole app, with light and dark mode, the desktop and toasts. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 25 more.
- `RetroDesktopScaffold`: A page with its bar and its windows. Needs `body`. Takes `appBar`, `footer`, `scroll`, `fullBleed`, `scrollController`, `initials`, `utility`.
- `RetroDesktopDesktop`: A page of several windows. Needs `tiles`. Takes `active`, `whole`, `marks`, `strip`, `phoneOrder`.
- `RetroDesktopWindow`: A window with a title bar; each section of a page is one. Needs `title`, `child`. Takes `icon`, `info`, `infoEnd`, `infoFlag`, `toolbar`, `status`, `statusAction`, `padding` and 2 more.
- `RetroDesktopWindowColumn`: Windows below each other in a column of the desktop. Needs `span`, `windows`. Takes `under`.
- `RetroDesktopWell`: The white panel for what is read and written. Needs `child`. Takes `padding`.
- `RetroDesktopPageRoute`: Opens a page with the `Navigator`. Needs `builder`. Takes `settings`, `fullscreenDialog`, `maintainState`.
- `RetroDesktopNavItem`: A page of the app's navigation. Needs `label`, `short`, `icon`. Takes `onPressed`, `badgeLabel`.
- `RetroDesktopDeskIcon`: An icon on the desktop that opens something. First `name`, without its name. Needs `art`. Takes `selected`, `onPressed`, `onOpen`.
- `RetroDesktopSurface`: A raised panel, for something of your own that can be pressed. Needs `child`. Takes `padding`, `selected`, `pressed`, `floating`, `onPressed`.
- `RetroDesktopFlag`: A black label for what can't wait. First `label`, without its name. Takes `icon`.
- `RetroDesktopDeskStrip`: Small facts at the bottom of a desktop. Needs `items`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `RetroDesktopGroupBox`: A frame with a title around controls in a window. Needs `title`, `child`. Takes `icon`, `count`.
- `RetroDesktopFieldset`: Several fields with one title, one help text and one error. Needs `children`. Takes `labelText`, `helperText`, `errorText`, `required`, `enabled`, `direction`.
- `RetroDesktopSwitchRow`: A switch with its label. Needs `label`, `value`. Takes `subtitle`, `onChanged`.
- `RetroDesktopCheckRow`: A checkbox with its label. Needs `label`, `value`. Takes `subtitle`, `onChanged`, `isError`, `errorText`, `mixed`.
- `RetroDesktopPopupButton`: A button that shows what is chosen, and opens a list of your own. First `value`, without its name. Takes `icon`, `onPressed`.
- `RetroDesktopDateField`: A field for a day. Needs `value`. Takes `onChanged`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `errorText` and 10 more.
- `RetroDesktopList`: Rows below each other, with lines between them. Needs `children`. Takes `share`.
- `RetroDesktopListTable`: A list with columns, such as the files of a folder. Needs `columns`, `rows`. Takes `total`, `selected`, `onSelected`, `onOpen`, `onSort`, `ascending`, `label`.
- `RetroDesktopTaskRow`: A task with a checkbox and when it is due. Needs `title`. Takes `subtitle`, `overdue`, `time`, `flexibleTime`, `bell`, `priority`, `value`, `selected` and 3 more.
- `RetroDesktopSections`: What is in a window, with the same space between. Needs `children`. Takes `gap`.
- `RetroDesktopHoldToConfirm`: A button that is held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.

## Numbers and files

All in [numbers-and-files.md](parts/numbers-and-files.md).

- `RetroDesktopStats`: Three or four large numbers beside each other. First `stats`, without its name. Takes `etched`.
- `RetroDesktopFigureHero`: The one number a page is about, with what it means. Needs `value`, `title`. Takes `unit`, `subtitle`, `reads`, `summary`.
- `RetroDesktopDayBars`: A bar for each of a few days, with its number above it. Needs `values`, `labels`. Takes `limit`, `max`, `semanticSummary`, `showTableToggle`, `labelHeader`.
- `RetroDesktopThumbGauge`: A bar that shows how much of something is used. Needs `share`.
- `RetroDesktopFolderGrid`: Folders as icons. Needs `items`.
- `RetroDesktopFileGrid`: Files as icons. Needs `items`.
- `RetroDesktopTreeBars`: Names with a bar for the share of each. Needs `rows`. Takes `totalName`, `total`, `interaction`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showRetroDesktopDialog`: Opens a dialog and returns what it was closed with. First `context`, without its name. Needs `builder`. Takes `barrierDismissible`, `escapeDismissible`, `useRootNavigator`, `closeLabel`.
- `RetroDesktopDialogAction`: A button of a dialog, with what it returns. First `label`, without its name. Takes `value`, `onPressed`, `enabled`, `isDefaultAction`, `isDestructiveAction`.
- `RetroDesktopAlert`: A message in a page with an icon and buttons. Needs `title`. Takes `body`, `icon`, `meta`, `actions`, `liveRegion`, `mark`, `floating`.
- `showRetroDesktopBottomSheet`: Opens a sheet. First `context`, without its name. Needs `builder`. Takes `barrierDismissible`, `escapeDismissible`, `useRootNavigator`, `closeLabel`.

## Actions

- [Button](parts/button.md), `RetroDesktopButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. First `label`, without its name. Takes `onPressed`, `isDefaultAction`, `isDestructiveAction`, `size`, `wide`, `busy`, `showBusy`, `icon` and 2 more.
- [Icon button](parts/icon-button.md), `RetroDesktopIconButton`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. First `icon`, without its name. Takes `onPressed`, `selected`, `badgeLabel`, `size`.
- No floating action button: A button floating over the content isn't of the period; the window's default button, in its toolbar, does its job.
- [Button group](parts/button-group.md), `RetroDesktopButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `items`.
- [Toolbar](parts/toolbar.md), `RetroDesktopToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`. Takes `gap`, `padding`.
- [Toggle group](parts/toggle-group.md), `RetroDesktopToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `values`, `selected`, `onChanged`, `labelOf`. Takes `labelBuilder`, `iconOf`, `showLabels`, `multiple`, `allowEmpty`, `isEnabled`.
- [Split button](parts/split-button.md), `RetroDesktopSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `actions`. Takes `icon`, `menuLabel`.
- [Slide to confirm](parts/slide-to-confirm.md), `RetroDesktopSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`.
- [Link](parts/link.md), `RetroDesktopLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. First `label`, without its name. Takes `onPressed`, `inSentence`, `busy`.
- [Keyboard key](parts/keyboard-key.md), `RetroDesktopKbd`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. First `keys`, without its name.

## Inputs

- [Text field](parts/text-field.md), `RetroDesktopTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `initialValue`, `hintText`, `hint`, `onChanged`, `onSubmitted`, `leading`, `trailing` and 19 more.
- [Text area](parts/text-area.md), `RetroDesktopTextArea`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `initialValue`, `hintText`, `hint`, `labelText`, `label`, `helperText`, `helper` and 7 more.
- [Mentions](parts/mentions.md), `RetroDesktopMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `colorOf`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `RetroDesktopSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Needs `hintText`. Takes `hint`, `controller`, `onChanged`, `onSubmitted`, `clearLabel`, `name`, `onEditingComplete`, `errorText` and 7 more.
- [Password field](parts/password-field.md), `RetroDesktopPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `errorText` and 5 more.
- [Input group](parts/input-group.md), `RetroDesktopInputGroup`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `errorText` and 9 more.
- [One-time code](parts/one-time-code.md), `RetroDesktopInputOtp`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Needs `labelText`. Takes `label`, `length`, `controller`, `onChanged`, `onSubmitted`, `helperText`, `helper`, `errorText` and 8 more.
- [Number field](parts/number-field.md), `RetroDesktopNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`. Takes `onChanged`, `min`, `max`, `step`, `unit`, `labelText`, `helperText`, `helper` and 1 more.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `RetroDesktopSelect`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `options`. Takes `value`, `onChanged`, `labelText`, `label`, `prompt`, `hint`, `helperText`, `helper` and 2 more.
- [Combobox](parts/combobox.md), `RetroDesktopCombobox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Takes `options`, `search`, `debounceDuration`, `displayString`, `optionBuilder`, `value`, `onSelected`, `labelText` and 10 more.
- No multi-select: Tags with close boxes inside a field aren't of the period; several choices are check rows in a sunken list.
- [Checkbox](parts/checkbox.md), `RetroDesktopCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`. Takes `onChanged`, `isError`.
- [Checkbox group](parts/checkbox-group.md), `RetroDesktopCheckboxGroup`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `labelText`, `helperText`, `errorText`, `required`, `isEnabled` and 2 more.
- [Radio group](parts/radio-group.md), `RetroDesktopRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `labelText`, `options`. Takes `label`, `value`, `onChanged`, `errorText`, `error`, `showLabel`.
- [Switch](parts/switch.md), `RetroDesktopSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`. Takes `onChanged`.
- [Slider](parts/slider.md), `RetroDesktopSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `label`, `value`. Takes `min`, `max`, `divisions`, `onChanged`, `onChangeEnd`, `valueLabel`, `showLabel`, `rowWidth` and 1 more.
- [Range slider](parts/range-slider.md), `RetroDesktopRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `label`, `valueLabel`, `startLabel`, `endLabel`.
- [Segmented control](parts/segmented-control.md), `RetroDesktopSegmentedButton`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `label`, `segments`. Takes `value`, `onChanged`, `showLabel`, `rowSegmentWidth`.
- [Chips](parts/chips.md), `RetroDesktopChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. First `label`, without its name. Takes `onPressed`, `selected`, `leading`, `icon`, `size`, `isEnabled`, `filter`, `onDeleted` and 1 more.
- No filter editor: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `RetroDesktopRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`. Takes `max`, `onChanged`, `enabled`.
- [File upload](parts/file-upload.md), `RetroDesktopFileUpload`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Takes `hint`, `onChoose`, `active`, `files`, `onRemove`, `errorText`.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `RetroDesktopDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Takes `value`, `onChanged`, `firstDate`, `lastDate`, `unit`, `today`, `firstWeekday`, `showWeekNumbers` and 1 more.
- [Date range picker](parts/date-range-picker.md), `RetroDesktopDateRangePicker`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `labelText`, `label`, `initialMonth`, `currentDate`, `unit`, `firstWeekday` and 3 more.
- [Month picker](parts/month-picker.md), `RetroDesktopDateField`: A month picker takes a whole month, without a day. It also takes a quarter, a year or a week. Use it for the month of an invoice, the quarter of a report or the week of a timesheet. Needs `value`. Takes `onChanged`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper`, `errorText` and 10 more.
- [Time picker](parts/time-picker.md), `RetroDesktopTimeField`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `value`. Takes `onChanged`, `use24Hour`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper` and 5 more.
- [Time range picker](parts/time-range-picker.md), `RetroDesktopTimeRangePicker`: A time range picker takes a start and an end within a day. Use it for opening hours, a shift or the hours when notifications are silent. Needs `value`, `onChanged`. Takes `labelText`, `helperText`, `errorText`, `alwaysUse24HourFormat`.
- [Date-time picker](parts/date-time-picker.md), `RetroDesktopDateTimePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `initialTime`, `labelText`, `helperText`, `errorText`, `currentDate`, `selectable`, `alwaysUse24HourFormat`.
- [Inline calendar](parts/calendar.md), `RetroDesktopCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Takes `controller`, `firstDate`, `lastDate`, `value`, `months`, `onChanged`, `unit`, `firstWeekday` and 2 more.
- No wheel picker: A wheel picker is a phone's; the period chose from a pop-up button.
- [Ruler picker](parts/ruler-picker.md), `RetroDesktopRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `label`, `valueFormat`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `RetroDesktopDialPicker`: A dial picker sets a number by turning a knob, as on a thermostat. Use it where people know the value from a real dial, such as the temperature of a room. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `label`, `valueFormat`, `tickCount`, `size` and 2 more.
- [Colour picker](parts/color-picker.md), `RetroDesktopColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Takes `controller`, `value`, `onChanged`, `showAlpha`, `areaHeight`.
- [Form field](parts/form-field.md), `RetroDesktopFormField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Needs `child`. Takes `labelText`, `label`, `helperText`, `helper`, `errorText`, `error`, `required`, `enabled` and 2 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `RetroDesktopAppBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `subtitle`, `leading`, `actions`.
- [Bottom navigation bar](parts/navigation-bar.md), `RetroDesktopNavigationBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `items`. Takes `selectedIndex`, `action`, `onDestinationSelected`.
- [Navigation rail](parts/navigation-rail.md), `RetroDesktopNavigationRail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`.
- [Navigation drawer](parts/navigation-drawer.md), `RetroDesktopNavigationDrawer`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`.
- [Tabs](parts/tabs.md), `RetroDesktopTabBar`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `tabs`. Takes `child`, `selectedIndex`, `onChanged`, `counts`.
- [Breadcrumbs](parts/breadcrumbs.md), `RetroDesktopBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`.
- [Pagination](parts/pagination.md), `RetroDesktopPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `count`, `page`. Takes `onChanged`.
- [Table of contents](parts/table-of-contents.md), `RetroDesktopContents`: A table of contents lists the headings of a long page, marks the one that is read and goes to any of them. In a wide window the list stands at the side of the page, and in a narrow one a button above it opens the list. Use it for a guide, an article or a page of settings that is several screens long. Needs `child`. Takes `controller`, `onChanged`, `maxPageWidth`.
- [Step progress](parts/step-progress.md), `RetroDesktopStepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `count`, `currentStep`, `name`. Takes `phase`.
- [Page indicator dots](parts/page-dots.md), `RetroDesktopPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `count`, `selectedIndex`. Takes `onChanged`.
- [Menu bar](parts/menu-bar.md), `RetroDesktopMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`. Takes `leading`, `trailing`.
- No command palette: A command palette came later; a 1990s desktop ran commands from its menu bar and their keys.
- [App shell](parts/app-shell.md), `RetroDesktopAppShell`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `destinations`, `selectedIndex`, `onDestinationSelected`, `body`. Takes `brand`, `action`, `utility`, `initials`, `modeForWidth`, `showNavigation`.

## Containers

- [Card](parts/card.md), `RetroDesktopCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Takes `title`, `child`, `children`.
- [List row](parts/list-row.md), `RetroDesktopListTile`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `subtitle`, `note`, `leading`, `trailing`, `figure`, `action`, `onPressed`, `isFirst` and 2 more.
- [Grouped list](parts/grouped-list.md), `RetroDesktopListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`. Takes `title`, `footer`.
- [Section header](parts/section-header.md), `RetroDesktopSectionHeader`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. First `title`, without its name. Takes `subtitle`, `trailing`, `leading`.
- [Disclosure](parts/disclosure.md), `RetroDesktopDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `child`. Takes `subtitle`, `initiallyExpanded`, `expanded`, `onExpansionChanged`, `enabled`, `value`, `headingLevel`.
- [Accordion](parts/accordion.md), `RetroDesktopAccordion`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`, `headingLevel`.
- [Table](parts/table.md), `RetroDesktopTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `cellBuilder`, `total`, `due`.
- [Data table](parts/data-table.md), `RetroDesktopDataTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `controller`, `cellText`. Takes `cellBuilder`, `selectable`, `detailBuilder`, `onActivate`, `selectLabel`, `selectAllLabel`.
- No data grid: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have one so far. A data table sorts and selects some dozens of rows.
- [Divider](parts/divider.md), `RetroDesktopDivider`: A divider is a line between two parts of a page. Use it where space alone doesn’t keep them apart. Takes `indent`, `endIndent`.
- [Scroll area](parts/scroll-area.md), `RetroDesktopScrollArea`: A scroll area keeps long content in a part of the page that scrolls by itself. Use it when what is around it has to stay in view. Needs `controller`, `child`. Takes `trackStyle`, `axis`.
- [Resizable panels](parts/resizable-panels.md), `RetroDesktopResizable`: Resizable panels are two panes with an edge between them that people can move. Use them on a wide window, for two views used together, such as a list and a message. Needs `first`, `second`. Takes `axis`, `initialFraction`, `minFirst`, `minSecond`, `onChanged`.
- No docked panels: only Minimal has them so far. Resizable panels put two views beside each other.
- No carousel: Slides that move and play on their own aren't of the period; show one picture with Previous and Next and where you are.
- [Reorderable list](parts/reorderable-list.md), `RetroDesktopReorderableListView`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `labelOf`, `itemBuilder`. Takes `keyOf`, `shrinkWrap`, `gripLabel`, `mouseCursor`.
- [Board](parts/board.md), `RetroDesktopBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `columnWidth`, `padding`, `controller`.
- No schedule: only Fluent and Minimal have one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `RetroDesktopAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`.
- No swipe actions: Swiping a row aside isn't of the period, and nothing here slides; a row's actions go in its contextual menu or a menu button.
- No pull to refresh: Pull to refresh is a phone's gesture the desktop never had; a Refresh command (a button or a menu item) shows the busy pointer while it works.
- [Tree view](parts/tree-view.md), `RetroDesktopTreeView`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `labelBuilder`, `iconOf`, `onActivate`.
- [Timeline](parts/timeline.md), `RetroDesktopTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `RetroDesktopMessageBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `text`. Takes `outgoing`, `position`, `sender`, `time`, `status`, `onRetry`, `alwaysUse24HourFormat`.
- [Go to a row](parts/go-to-row.md), `RawSliverList`: A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built. Use it for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough. Needs `delegate`. Takes `controller`, `indexLabels`, `headings`.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `RetroDesktopFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `keepInView`, `alignment`, `newCount`, `onFollowingChanged`, `newLabel`.
- [Arriving text](parts/arriving-text.md), `RetroDesktopArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textStyle`.
- [Code block](parts/code-block.md), `RetroDesktopCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `copyLabel`, `copiedLabel`.
- [Sound bars](parts/sound-bars.md), `RetroDesktopSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `RetroDesktopAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. First `initials`, without its name. Takes `image`, `size`, `selected`, `name`.
- [Avatar group](parts/avatar-group.md), `RetroDesktopAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `children`. Takes `spacing`.
- [Count badge](parts/badge.md), `RetroDesktopBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. First `count`, without its name. Takes `child`.
- [Tag](parts/tag.md), `RetroDesktopTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. First `label`, without its name. Takes `icon`.
- [Media with fallback](parts/media.md), `RetroDesktopMedia`: Media with fallback keeps the place of a picture, and fills it when the picture is missing. Use it for covers and photos that may load late or not at all. Takes `image`, `placeholder`, `aspect`, `fit`, `width`, `bare`.
- [Empty state](parts/empty-state.md), `RetroDesktopEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `message`, `art`, `action`.
- [Description list](parts/description-list.md), `RetroDesktopDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. First `facts`, without its name. Takes `leaders`.

## Overlays

- [Dialog](parts/dialog.md), `RetroDesktopDialog`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. Needs `title`. Takes `message`, `content`, `actions`, `tone`, `constraints`.
- [Bottom sheet](parts/bottom-sheet.md), `RetroDesktopBottomSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Takes `title`, `child`, `slivers`, `controller`, `actions`, `onClose`, `closeLabel`, `inPlace`.
- [Side sheet](parts/side-sheet.md), `showRetroDesktopSheet`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. First `context`, without its name. Needs `title`, `builder`. Takes `edge`, `width`, `icon`.
- [Action sheet](parts/action-sheet.md), `showRetroDesktopActionSheet`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. First `context`, without its name. Needs `actions`. Takes `title`, `message`, `cancelLabel`.
- [Popover](parts/popover.md), `RetroDesktopPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `content`. Takes `label`, `icon`, `anchorBuilder`, `width`, `align`.
- No hover card: A card that opens on hover isn't of the period: Balloon Help showed words, which is the tooltip; for more, a popover on a press.
- [Tooltip](parts/tooltip.md), `RetroDesktopTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `content`, `waitDuration`.
- [Tour](parts/tour.md), `RetroDesktopTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`, `width`.
- [Image viewer](parts/image-viewer.md), `RetroDesktopThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`.
- [Menu](parts/menu.md), `RetroDesktopMenuAnchor`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `builder`. Takes `onSelected`.
- [Toast or snackbar](parts/toast.md), `showRetroDesktopSnackBar`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `message`, without their names. Takes `title`, `tone`, `actionLabel`, `onAction`, `dismissLabel`, `duration`.
- [Banner](parts/banner.md), `RetroDesktopBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `title`. Takes `message`, `tone`, `actions`, `onDismissed`, `dismissLabel`, `live`, `mark`.

## Feedback

- [Linear progress](parts/linear-progress.md), `RetroDesktopLinearProgressIndicator`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `label`. Takes `value`, `quiet`.
- [Circular progress](parts/circular-progress.md), `RetroDesktopCircularProgressIndicator`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `value`, `size`.
- [Skeleton](parts/skeleton.md), `RetroDesktopSkeleton`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Takes `lines`, `width`.
- [Status view](parts/status-view.md), `RetroDesktopStatusView`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `status`. Takes `title`, `message`, `onRetry`, `action`.
- [Work mark](parts/work-mark.md), `RetroDesktopWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`.
- [Swap](parts/swap.md), `RetroDesktopSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `alignment`.
- [Meter](parts/meter.md), `RetroDesktopMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `label`, `value`. Takes `min`, `max`.

## Charts

- [Line chart](parts/line-chart.md), `RetroDesktopLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `labels`, `height`, `format`, `summary`, `loading`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `RetroDesktopBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `series`. Takes `labels`, `height`, `format`, `summary`, `loading`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `RetroDesktopAreaChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `labels`, `height`, `format`, `summary`, `loading`, `showTableToggle`, `labelHeader`.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `RetroDesktopScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `height`, `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `emptyLabel`, `onActivePointChanged`, `onShowTable` and 1 more.
- [Pie or donut chart](parts/pie-chart.md), `RetroDesktopPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `series`. Takes `labels`, `height`, `format`, `summary`, `loading`, `showTableToggle`, `labelHeader`.
- [Heatmap](parts/heatmap.md), `RetroDesktopHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `formatValue`, `highlight`, `legend`, `semanticSummary`, `emptyLabel` and 3 more.
- [Gauge](parts/gauge.md), `RetroDesktopGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `tickCount` and 2 more.
- [Sparkline](parts/sparkline.md), `RetroDesktopSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `values`. Takes `width`, `height`, `format`.
- [Stat tile](parts/stat-tile.md), `RetroDesktopStat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `valueParts`, `delta`, `deltaUp`, `detail`, `footnote`, `history`, `historySummary`.
- [Counter](parts/counter.md), `RetroDesktopCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `stagger`, `textStyle`.

## A component of your own

A press area, a surface and what moves it, for what no part does: [a-component-of-your-own.md](parts/a-component-of-your-own.md).

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
