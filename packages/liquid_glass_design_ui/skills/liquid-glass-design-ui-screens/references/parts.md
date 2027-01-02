# The parts of liquid_glass_design_ui

Find the part, then read its file: how it is made, what each parameter does and, for most, code that runs.

## App and page

All in [app-and-page.md](parts/app-and-page.md).

- `GlassApp`: The app itself: the page's colour under the glass, page motion, toasts. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 24 more.
- `GlassPageRoute`: Pushes a page. Needs `builder`. Takes `from`, `pageColor`, `settings`, `maintainState`, `fullscreenDialog`, `requestFocus`.
- `GlassBarRoom`: A page under a bar, told how far down it starts. Needs `bar`, `builder`.
- `GlassTabBar`: The app's places at a phone's foot. Needs `tabs`, `index`, `onChanged`. Takes `onChosenAgain`, `kind`, `brightness`, `color`, `tint`, `controller`, `shrinksOnScroll`, `backOnScrollUp` and 3 more.
- `GlassSplitView`: A sidebar, a list and a page beside each other, for a wide window. Needs `sidebar`, `detail`. Takes `content`, `columns`, `onColumnsChanged`, `showSidebarLabel`, `hideSidebarLabel`, `backLabel`, `sidebarWidth`, `minSidebarWidth` and 2 more.
- `GlassSidebar`: The app's places down the side of a wide window. Needs `sections`, `value`. Takes `title`, `onChanged`, `actions`, `brightness`.
- `GlassList`: Groups one under another, scrolling, on the grouped page colour. Needs `children`. Takes `style`, `background`, `controller`, `padding`, `shrinkWrap`, `brightness`.
- `GlassDeviceScope`: A phone's design or a Mac's, for a part of the app; `device:` of `GlassApp` is for all of it. Needs `device`, `child`.
- `GlassSource`: Marks a card, a picture or a row that a page or a sheet grows out of. Needs `key`, `child`. Takes `shape`.

## Glass

All in [glass.md](parts/glass.md).

- `Glass`: One pane, for a control of your own that floats over the page. Takes `kind`, `shape`, `brightness`, `tint`, `touch`, `shown`, `from`, `union` and 2 more.
- `GlassGroup`: Lets panes near each other flow together. Takes `spacing`, `child`.
- `GlassText`: Large, bold words or a clock of glass over a picture. Tabular figures in the text `style` keep the digits in place. First `data`, without its name. Takes `textAlign`, `textDirection`, `locale`, `softWrap`, `overflow`, `textScaler`, `maxLines`, `semanticsLabel` and 7 more.
- `GlassSilhouette`: A symbol, logo or drawing of glass. Change `value` with the drawing to let play flow into pause. Needs `child`. Takes `value`, `kind`, `brightness`, `tint`, `change`, `duration`, `curve`, `legibility` and 1 more.
- `GlassStyle`: How all glass of an app looks and moves. Takes `optics`, `feel`.
- `GlassAccent`: The app's own accent, for light and dark. Needs `light`, `dark`, `highContrastLight`, `highContrastDark`.
- `GlassSettings`: Another style, or no glass at all, for a part of the app. Needs `child`. Takes `tintAmount`, `glass`.
- `DefaultGlassTextTone`: Words and icons on glass in a first, second or third strength. Needs `tone`, `child`. Takes `opacity`.
- `GlassTextStyles`: Sizes, weights and line heights for words, a phone's or a computer's.
- `GlassUnfold`: A button that opens into glass with anything on it. `GlassUnfold.pane` is a pill that opens while the page stays in use. Needs `open`, `content`, `child`. Takes `onOpenChanged`, `kind`, `shape`, `openShape`, `brightness`, `touch`, `margin`.
- `RawHoldRegion`: What is held, slid and let go, as a button that records. Needs `onHoldStart`, `onHoldEnd`, `onHoldCancel`, `child`. Takes `onHoldUpdate`, `delay`, `enabled`.

## Boxes, pictures and gradients of your own

All in [boxes-pictures-and-gradients-of-your-own.md](parts/boxes-pictures-and-gradients-of-your-own.md).

- `GlassRoundedSuperellipseBorder`: The shape of a box of your own. In an iPhone's browser it is faster than Flutter's. Takes `side`, `borderRadius`.
- `GlassClipRSuperellipse`: Cuts a picture to that shape. In an iPhone's browser it is faster than Flutter's. Takes `borderRadius`, `clipper`, `clipBehavior`, `child`.
- `GlassLinearGradient`: A gradient of your own. An iPhone's browser pauses as it first draws one of Flutter's. Needs `colors`. Takes `begin`, `end`, `stops`, `tileMode`, `transform`.
- `GlassRadialGradient`: The same, from a middle outwards. Needs `colors`. Takes `center`, `radius`, `stops`, `tileMode`, `focal`, `focalRadius`, `transform`.
- `GlassSweepGradient`: The same, round a middle. Needs `colors`. Takes `center`, `startAngle`, `endAngle`, `stops`, `tileMode`, `transform`.

## Bars

All in [bars.md](parts/bars.md).

- `GlassBarItem`: One button of a bar. Needs `onPressed`. Takes `icon`, `label`, `selected`, `tag`, `isDefaultAction`, `priority`.
- `GlassToolbar`: The bar at the foot of an opened page. Needs `children`.
- `GlassBarSpacer`: Pushes the groups of a bar apart.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `GlassRowAccessory`: The arrow or the tick at the end of a row.
- `GlassSliverListSection`: A group for hundreds of rows. Needs `items`, `itemBuilder`. Takes `header`, `footer`, `keyOf`, `indexLabel`, `style`, `margin`, `brightness`.
- `GlassListIndex`: The letters at the side of a long list, which go to its groups. A GlassList has them by itself once its groups have an indexLabel. Needs `child`. Takes `padding`, `brightness`.
- `RawListSelection`: Lets people choose rows of a list or cards of a grid: with the arrow keys, several by drawing along the circles of rows while `editing`, or with a frame. Needs `values`, `selected`, `onChanged`, `child`. Takes `multiple`, `editing`, `onEditingChanged`, `arrowsSelect`, `grid`, `frameBuilder`, `labelOf`, `onActivate`.
- `RawListSelectionItem`: One row or card of a RawListSelection. Needs `value`, `builder`.
- `GlassStepper`: A count to step up and down. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `semanticFormatterCallback`, `brightness`.
- `GlassHoldToConfirm`: A button that fills while it is held, for what can't be undone. Needs `label`, `onConfirm`. Takes `duration`, `workingLabel`, `doneLabel`, `icon`, `size`, `isDestructiveAction`, `onError`, `brightness`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `showGlassAlert`: Asks a question in the middle of the screen. First `context`, without its name. Needs `title`, `actions`. Takes `message`, `content`, `onDontAskAgainChanged`, `dontAskAgainLabel`, `onHelp`, `brightness`.
- `GlassAlertAction`: One answer of an alert. Needs `label`, `onPressed`. Takes `isDestructiveAction`, `cancel`, `isDefaultAction`, `value`.
- `showGlassSheet`: Brings a sheet up from code and hands back its answer. First `context`, without its name. Needs `builder`. Takes `from`, `heights`, `cardSize`, `margin`, `barrierColor`, `anchorPoint`, `dismissible`, `grabber` and 3 more.
- `GlassSheet`: What rises from the foot of a phone, and stands in the middle of a computer's window. Needs `open`, `content`, `child`. Takes `onOpenChanged`, `from`, `kind`, `shape`, `brightness`, `touch`, `margin`, `cardSize` and 10 more.
- `showGlassMenu`: Opens a menu out of the widget that asks, as from a row's own key. First `context`, without its name. Takes `items`, `itemBuilder`, `fixedOrder`, `brightness`.
- `GlassMenuItem`: One row of a menu, a submenu, a heading, a line between groups, or a few acts side by side. Needs `label`, `onPressed`. Takes `subtitle`, `icon`, `isDestructiveAction`, `checked`, `mixed`, `shortcut`, `closeOnActivate`, `alternate`.
- `GlassToastAnchor`: The button a toast comes out of. Needs `tag`, `child`.
- `GlassContextMenu`: Commands on a right click or a long press. Needs `items`, `child`. Takes `preview`, `previewShape`, `onPreviewTap`, `brightness`.
- `GlassSelectionArea`: Words on a page that can be marked and copied, across several texts. Needs `child`. Takes `onSelectionChanged`, `brightness`.
- `GlassDraggable`: A thing a finger holds and carries off, by itself or out of its GlassContextMenu. Needs `data`, `child`. Takes `axis`, `feedback`, `childWhenDragging`, `feedbackOffset`, `shape`, `dragAnchorStrategy`, `enabled`, `onDragStarted` and 4 more.

## Actions

- [Button](parts/button.md), `GlassButton`: A button runs an action on the current screen. Use it for what people do here, named with a verb, such as Save a draft. Needs `onPressed`, `child`. Takes `onLongPress`, `repeats`, `size`, `kind`, `shape`, `brightness`, `tint`, `color` and 6 more.
- [Icon button](parts/icon-button.md), `GlassButton.round`: An icon button is a button with a symbol in place of words. Use it for a familiar action in a bar or beside an item, such as search, close or delete. Needs `onPressed`, `icon`. Takes `onLongPress`, `repeats`, `diameter`, `kind`, `brightness`, `tint`, `color`, `shown` and 4 more.
- [Floating action button](parts/floating-action-button.md), `GlassFab`: A floating action button stays within reach while the page scrolls. Use it for the one thing people most often start on this screen, such as a new note. Needs `icon`, `actions`. Takes `openIcon`, `open`, `onOpenChanged`, `direction`, `diameter`, `actionDiameter`, `spacing`, `tint` and 3 more.
- [Button group](parts/button-group.md), `GlassButtonGroup`: A button group joins a few buttons that act on the same thing. Use it for two to four actions that belong together, such as zooming in and out. Needs `items`. Takes `place`, `kind`, `brightness`, `tint`, `overflow`, `shown`, `from`, `union`.
- [Toolbar](parts/toolbar.md), `GlassToolbar`: A toolbar gathers the tools that work on one thing in a single strip. Use it for commands people need again and again, such as formatting a note. Needs `children`.
- [Toggle group](parts/toggle-group.md), `GlassToggleGroup`: A toggle group is a row of buttons that stay pressed to show what is on. Use it for a few options of a view, one or several of them on. Needs `values`, `onChanged`, `children`. Takes `semanticLabels`, `color`, `trackColor`, `brightness`.
- [Split button](parts/split-button.md), `GlassSplitButton`: A split button joins an action with a menu of its variants. Use it when most people want one variant, such as Save, and a few want another, such as Save a copy. Needs `label`, `onPressed`, `items`. Takes `icon`, `size`, `kind`, `brightness`, `menuLabel`.
- [Slide to confirm](parts/slide-to-confirm.md), `GlassSlideToConfirm`: Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down. Use it for a step that must not happen by accident, such as paying or deleting. Needs `label`, `onConfirm`. Takes `workingLabel`, `doneLabel`, `icon`, `isDestructiveAction`, `onError`, `brightness`.
- [Link](parts/link.md), `GlassLink`: A link is text that takes people somewhere else. Use it for a page, a file or a place, named in the words of the link. Needs `onPressed`, `child`. Takes `brightness`.
- [Keyboard key](parts/keyboard-key.md), `GlassKeyCap`: A keyboard key label shows which key runs a command. Use it beside the name of a command that has a shortcut. Needs `child`. Takes `held`, `brightness`.

## Inputs

- [Text field](parts/text-field.md), `GlassTextField`: A text field takes an answer of a few words on one line. Use it for a name, a title or another short answer in people’s own words. Takes `controller`, `hintText`, `fieldStyle`, `enabled`, `readOnly`, `obscureText`, `keyboardType`, `textInputAction` and 15 more.
- [Text area](parts/text-area.md), `GlassTextField`: A text area takes an answer of several lines. Use it for a note, a message or a description. Takes `controller`, `hintText`, `fieldStyle`, `enabled`, `readOnly`, `obscureText`, `keyboardType`, `textInputAction` and 15 more.
- [Mentions](parts/mentions.md), `GlassMentions`: Mentions let people name someone, or run a command, by typing a sign such as @ or / in a text field. Use them in comments, messages and notes that should link to people, dates or files. Needs `triggers`, `child`. Takes `brightness`.
- No text editor: only Minimal has an example so far. A text area takes text without formats.
- [Search field](parts/search-field.md), `GlassSearchField`: A search field narrows a list to what matches the words typed into it. Use it for a list too long to look through. Takes `controller`, `hintText`, `onChanged`, `onSubmitted`, `onClose`, `closeLabel`, `clearLabel`, `enabled` and 3 more.
- [Password field](parts/password-field.md), `GlassPasswordField`: A password field hides what is typed into it, and shows it when asked. Use it for a password or another secret people keep. Takes `controller`, `passwordController`, `hintText`, `fieldStyle`, `enabled`, `hideOnBlur`, `textInputAction`, `autofillHints` and 5 more.
- [Input group](parts/input-group.md), `GlassTextField`: An input group is a field with something fixed beside the answer, such as a unit. Use it when every answer has the same unit, sign or ending, such as a weight in grams. Takes `controller`, `hintText`, `fieldStyle`, `enabled`, `readOnly`, `obscureText`, `keyboardType`, `textInputAction` and 15 more.
- [One-time code](parts/one-time-code.md), `GlassOtpField`: A one-time code field takes a code of a known length, with a place for each character. Use it for a code from a message or an app that confirms who is signing in. Takes `controller`, `length`, `onChanged`, `onCompleted`, `verified`, `verifiedLabel`, `errorText`, `enabled` and 3 more.
- [Number field](parts/number-field.md), `GlassNumberField`: A number field takes a number, typed or changed in steps. Use it for a quantity, such as the number of copies. Needs `value`, `onChanged`. Takes `label`, `width`, `min`, `max`, `step`, `pageStep`, `fractionDigits`, `controller` and 5 more.
- No money field: only Minimal has it so far; a text field with the number keyboard takes the amount.
- No phone field: only Minimal has it so far; a text field with the phone keyboard takes the number.
- [Select](parts/select.md), `GlassMenuPicker`: A select holds one answer from a fixed list that opens when it is pressed. Use it for more answers than there is room to show, such as paper sizes. Needs `value`, `options`, `onChanged`. Takes `labelOf`, `glass`, `kind`, `errorText`, `brightness`.
- [Combobox](parts/combobox.md), `GlassComboBox`: A combobox is a field that suggests matching items from a list as people type. Use it for one answer from a long list, such as a city. Needs `options`. Takes `value`, `onSelected`, `labelOf`, `iconOf`, `hintText`, `requireSelection`, `fieldStyle`, `errorText` and 1 more.
- [Multi-select](parts/multi-select.md), `GlassTagInput`: A multi-select is a field that holds several answers from a list. Use it for labels, people or other items from a list too long to show. Needs `values`, `onChanged`. Takes `options`, `labelOf`, `iconOf`, `onCreate`, `hintText`, `maxTags`, `fieldStyle`, `errorText` and 1 more.
- [Checkbox](parts/checkbox.md), `GlassCheckbox`: A checkbox answers one question with yes or no. Use it in a form, for a choice that counts once the form is sent, such as asking for a receipt. Needs `value`, `onChanged`. Takes `tristate`, `label`, `size`, `brightness`.
- [Checkbox group](parts/checkbox-group.md), `GlassCheckbox`: A checkbox group is one question with several answers, any number of which can be chosen. Use it for a short list of answers that can all be in view. Needs `value`, `onChanged`. Takes `tristate`, `label`, `size`, `brightness`.
- [Radio group](parts/radio-group.md), `GlassRadioGroup`: A radio group is one question with a few answers, one of which can be chosen. Use it for two to five answers people compare before they choose. Needs `groupValue`, `onChanged`, `children`. Takes `label`, `axis`, `size`, `brightness`.
- [Switch](parts/switch.md), `GlassSwitch`: A switch turns one setting on or off, at once. Use it for a setting that needs no Save button, such as reminders. Needs `value`, `onChanged`. Takes `color`, `brightness`.
- [Slider](parts/slider.md), `GlassSlider`: A slider sets a value by moving a handle along a track. Use it for a value people judge by its effect, such as sound or brightness. Needs `value`, `onChanged`. Takes `onChangeStart`, `onChangeEnd`, `min`, `max`, `minIcon`, `maxIcon`, `step`, `altStep` and 7 more.
- [Range slider](parts/range-slider.md), `GlassRangeSlider`: A range slider sets a lowest and a highest value on one track. Use it for a filter with two ends, such as a price range. Needs `values`, `onChanged`. Takes `onChangeStart`, `onChangeEnd`, `min`, `max`, `minGap`, `step`, `ticks`, `color` and 5 more.
- [Segmented control](parts/segmented-control.md), `GlassSegmentedControl`: A segmented control is a row of short options, one of which is always on. Use it for two to five options that take effect at once, such as day, week or month. Needs `value`, `onChanged`, `children`. Takes `color`, `trackColor`, `brightness`, `tabs`, `disabledChildren`, `tooltips`, `menus`.
- [Chips](parts/chips.md), `GlassChip`: Chips are small labels that each turn a filter on or off. Use them above a list, for a few filters people switch often. Needs `label`, `selected`, `onSelected`. Takes `icon`, `tint`, `color`, `brightness`.
- No filter editor: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have it so far; chips above a list turn a few filters on and off.
- [Rating](parts/rating.md), `GlassRating`: A rating gives a mark on a short scale, such as one to five stars. Use it for what people think of something, such as a guide or a stay. Needs `value`, `onChanged`. Takes `count`, `allowHalf`, `readOnly`, `labels`, `size`, `color`, `brightness`, `onChangeStart` and 2 more.
- [File upload](parts/file-upload.md), `GlassFileDrop`: A file upload takes a file from someone’s device. Use it for a document or a picture that goes with a form. Needs `onChoose`. Takes `dragging`, `label`, `buttonLabel`, `brightness`.
- No image cropper: only Minimal has it so far.
- [Date picker](parts/date-picker.md), `GlassDatePicker`: A date picker takes one day, chosen from a calendar or typed. Use it for a due date, a birthday or another single day. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `mode`, `currentDate`, `selectableDayPredicate`, `alwaysUse24HourFormat`, `fieldStyle`, `errorText`, `brightness`.
- [Date range picker](parts/date-range-picker.md), `GlassCalendar.range`: A date range picker takes a first and a last day. Use it for a stay, a holiday or any other days in a row. Needs `range`, `onRangeChanged`, `firstDate`, `lastDate`. Takes `currentDate`, `selectableDayPredicate`, `namedRanges`, `brightness`.
- No month picker: only Minimal has it so far; a select takes a month from a list.
- [Time picker](parts/time-picker.md), `GlassDatePicker`: A time picker takes a time of day. Use it for a time without a date, such as a daily reminder. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `mode`, `currentDate`, `selectableDayPredicate`, `alwaysUse24HourFormat`, `fieldStyle`, `errorText`, `brightness`.
- No time range picker: only Minimal has it so far; two time pickers take the start and the end.
- [Date-time picker](parts/date-time-picker.md), `GlassDatePicker`: A date-time picker takes a day and a time as one answer. Use it for one moment, such as the start of a call. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `mode`, `currentDate`, `selectableDayPredicate`, `alwaysUse24HourFormat`, `fieldStyle`, `errorText`, `brightness`.
- [Inline calendar](parts/calendar.md), `GlassCalendar`: An inline calendar keeps a month on the page, where people choose a day. Use it when people look at the days again and again, such as beside a schedule. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `currentDate`, `selectableDayPredicate`, `showTime`, `timeLabel`, `alwaysUse24HourFormat`, `brightness`.
- [Wheel picker](parts/wheel-picker.md), `GlassPicker`: A wheel picker turns through a list of values, one step at a time. Use it for a short list with an order people know, such as the days of the week. Needs `items`, `value`, `onChanged`. Takes `looping`, `brightness`.
- [Ruler picker](parts/ruler-picker.md), `GlassRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Use it for a long range with small steps, such as a weight or a length. Needs `value`, `onChanged`, `min`, `max`. Takes `onChangeStart`, `onChangeEnd`, `interval`, `majorEvery`, `step`, `origin`, `axis`, `color` and 2 more.
- No dial picker: Liquid Glass has no dial; a slider or a stepper sets a value (see Slider).
- [Colour picker](parts/color-picker.md), `GlassColorPicker`: A colour picker takes a colour and shows its hex code. Use it for a colour people mix or match themselves, such as the colour of a label. Needs `value`, `onChanged`. Takes `title`, `onClose`, `onEyedropper`, `supportsOpacity`, `mode`, `onModeChanged`, `saved`, `onSavedChanged` and 2 more.
- [Form field](parts/form-field.md), `GlassTextField`: A form field puts a label, a hint and an error message around one input. Use it around each input in a form. Takes `controller`, `hintText`, `fieldStyle`, `enabled`, `readOnly`, `obscureText`, `keyboardType`, `textInputAction` and 15 more.
- No wizard: only Minimal has one so far. Put step progress above a form of your own.

## Navigation

- [App bar](parts/app-bar.md), `GlassNavigationBar`: An app bar names the current page and holds its main actions. Use it at the top of a page, for its title and one or two actions, such as Save. Takes `title`, `subtitle`, `titleMenu`, `rename`, `leading`, `trailing`, `large`, `titleInRow` and 12 more.
- [Bottom navigation bar](parts/navigation-bar.md), `GlassTabBar`: A bottom navigation bar keeps the main places of an app within reach of the thumb. Use it on a phone, for three to five places. Needs `tabs`, `index`, `onChanged`. Takes `onChosenAgain`, `kind`, `brightness`, `color`, `tint`, `controller`, `shrinksOnScroll`, `backOnScrollUp` and 3 more.
- [Navigation rail](parts/navigation-rail.md), `GlassTabBar.rail`: A navigation rail keeps the main places of an app in a narrow column at the side. Use it on a wide window, for three to seven places with short names. Needs `tabs`, `index`, `onChanged`. Takes `onChosenAgain`, `kind`, `brightness`, `color`, `tint`, `leading`, `trailing`, `shape`.
- [Navigation drawer](parts/navigation-drawer.md), `GlassSidebar`: A navigation drawer lists the places of an app at the side, with room for full names. Use it for many places, or places in groups. Needs `sections`, `value`. Takes `title`, `onChanged`, `actions`, `brightness`.
- [Tabs](parts/tabs.md), `GlassSegmentedControl`: Tabs switch between the sections of one page. Use them for sections people look at one at a time, each with content of its own. Needs `value`, `onChanged`, `children`. Takes `color`, `trackColor`, `brightness`, `tabs`, `disabledChildren`, `tooltips`, `menus`.
- [Breadcrumbs](parts/breadcrumbs.md), `GlassBreadcrumb`: Breadcrumbs show where a page lies and lead back to the levels above it. Use them for a page several levels deep, such as a folder within folders. Needs `items`. Takes `onSelected`, `brightness`.
- [Pagination](parts/pagination.md), `GlassPagination`: Pagination divides a long list into numbered pages. Use it for results people go through in order, or come back to. Needs `index`, `count`, `onChanged`. Takes `window`, `brightness`.
- No table of contents: only Minimal has it so far. RawContents of ui_core finds the headings and goes to them; draw the list with your design system's text and colours.
- [Step progress](parts/step-progress.md), `GlassStepProgress`: Step progress shows the steps of a task and which one people are at. Use it for a task of three to six steps in a fixed order, such as a checkout. Needs `steps`, `index`. Takes `onStepPressed`, `enabled`, `brightness`.
- [Page indicator dots](parts/page-dots.md), `GlassPageDots`: Page dots show how many pages a short series has, and which is in view. Use them below a few pages people swipe through. Needs `count`, `index`. Takes `onChanged`, `background`, `color`, `currentColor`, `brightness`.
- [Menu bar](parts/menu-bar.md), `GlassMenuBar`: A menu bar holds all the commands of an app in a row of named menus. Use it on a desktop, for an app with many commands, such as an editor. Needs `menus`, `child`. Takes `appName`, `brightness`.
- [Command palette](parts/command-palette.md), `showGlassCommandPalette`: A command palette finds a command by its name and runs it. Use it for people who use an app every day and keep their hands on the keyboard. First `context`, without its name. Needs `commands`. Takes `hintText`, `emptyText`, `textCapitalization`, `brightness`.
- [App shell](parts/app-shell.md), `GlassTabBar`: An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one. Use it around the whole app, so that each place keeps its page while people move between them. Needs `tabs`, `index`, `onChanged`. Takes `onChosenAgain`, `kind`, `brightness`, `color`, `tint`, `controller`, `shrinksOnScroll`, `backOnScrollUp` and 3 more.

## Containers

- [Card](parts/card.md), `GlassCard`: A card holds one subject and its actions, apart from the rest of the page. Use it for a subject that makes sense by itself, such as a note. Needs `child`. Takes `onPressed`, `enabled`, `padding`, `shape`, `shadow`, `brightness`.
- [List row](parts/list-row.md), `GlassListRow`: A list row shows one item of a list: its name, and a second line where needed. Use it for items of the same kind, one below the other, such as messages. Needs `title`. Takes `leading`, `subtitle`, `additionalInfo`, `badge`, `trailing`, `accessory`, `role`, `onTap` and 3 more.
- [Grouped list](parts/grouped-list.md), `GlassListSection`: A grouped list puts rows that belong together under one name. Use it for settings and other short lists. Needs `children`. Takes `header`, `footer`, `expanded`, `onExpansionChanged`, `indexLabel`, `margin`, `brightness`.
- [Section header](parts/section-header.md), `GlassListSection`: A section header names the part of the page below it. Use it where a page has several parts, such as the days of an agenda. Needs `children`. Takes `header`, `footer`, `expanded`, `onExpansionChanged`, `indexLabel`, `margin`, `brightness`.
- [Disclosure](parts/disclosure.md), `GlassDisclosure`: A disclosure hides a detail under a line that opens it. Use it for something only some people need, such as pickup instructions. Needs `title`, `children`. Takes `initiallyExpanded`, `onExpansionChanged`, `controller`, `enabled`, `brightness`.
- [Accordion](parts/accordion.md), `GlassDisclosure`: An accordion is a stack of headings that each open their own text. Use it for questions and answers, or groups of settings. Needs `title`, `children`. Takes `initiallyExpanded`, `onExpansionChanged`, `controller`, `enabled`, `brightness`.
- [Table](parts/table.md), `GlassTable`: A table sets the same facts of several items side by side. Use it for comparing a few items, such as the prices of three plans. Needs `columns`, `rows`. Takes `sortColumnIndex`, `sortAscending`, `selected`, `onSelectionChanged`, `multipleSelection`, `layout`, `onLayoutChanged`, `enabled` and 3 more.
- [Data table](parts/data-table.md), `GlassTable`: A data table is a table whose rows people can sort. Use it for records people work with, such as stock or invoices. Needs `columns`, `rows`. Takes `sortColumnIndex`, `sortAscending`, `selected`, `onSelectionChanged`, `multipleSelection`, `layout`, `onLayoutChanged`, `enabled` and 3 more.
- No data grid: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have one so far. A data table sorts and selects some dozens of rows.
- No divider: Liquid Glass draws the lines between rows itself, inset as iOS insets them; it has no divider to place by hand.
- No scroll area: Liquid Glass scrolls with the platform’s own bars and bounce, set once by GlassApp; there is no separate scroll area.
- No resizable panels: On a desktop the edge of the sidebar in Liquid Glass’s split view can be dragged (see Navigation drawer). Its other columns keep the system’s widths.
- No docked panels: only Minimal has them so far.
- [Carousel](parts/carousel.md), `GlassCarousel`: A carousel shows a short series of items that people move through sideways. Use it for a few things worth a look each, such as the rooms of a house. Needs `itemCount`, `itemBuilder`. Takes `titleBuilder`, `itemSize`, `controller`, `onPageChanged`, `brightness`.
- [Reorderable list](parts/reorderable-list.md), `GlassReorderableSection`: A reorderable list lets people put its rows in their own order. Use it when the order is theirs to choose, such as the stops of a trip. Needs `items`, `onReorder`, `itemBuilder`, `labelOf`. Takes `keyOf`, `header`, `footer`, `grabberLabel`, `margin`, `brightness`.
- [Board](parts/board.md), `GlassBoard`: A board shows cards in columns, and people drag a card to another place or another column. Use it for work that goes through a few steps, such as tasks that are waiting, started or finished. Needs `columns`, `labelOf`, `itemBuilder`. Takes `onMove`, `canMove`, `keyOf`, `onActivate`, `menuOf`, `columnWidth`, `padding`, `controller` and 1 more.
- No schedule: only Minimal has one so far. Put a list under a calendar.
- [Animated rows](parts/animated-rows.md), `GlassAnimatedRows`: Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over. Use them for a list that changes while people look at it, such as a basket or a to-do list. Needs `items`, `itemBuilder`. Takes `keyOf`, `spacing`, `background`.
- [Swipe actions](parts/swipe-actions.md), `GlassSwipeRow`: Swipe actions are commands that appear when a row is pulled aside. Use them on a phone, for one or two quick commands, such as archiving a message. Needs `child`. Takes `startActions`, `endActions`, `fullSwipe`, `controller`, `onOpenChanged`, `onSwipeChanged`, `brightness`.
- [Pull to refresh](parts/pull-to-refresh.md), `GlassRefreshControl`: Pull to refresh loads a list again when people pull it down from the top. Use it on a phone, for a list that changes while people are away. Needs `onRefresh`, `child`. Takes `edgeOffset`, `brightness`.
- [Tree view](parts/tree-view.md), `GlassTree`: A tree view shows items within items, which open and close in place. Use it for folders and other things several levels deep. Needs `controller`, `labelOf`. Takes `iconOf`, `onActivate`, `brightness`.
- [Timeline](parts/timeline.md), `GlassTimeline`: A timeline lists events in the order they happened. Use it for what happened and when, such as the journey of a parcel. Needs `entries`. Takes `index`, `brightness`.
- [Chat bubble](parts/chat-bubble.md), `GlassChatBubble`: A chat bubble holds one message of a conversation, on the side of the person who sent it. Use it for messages people write to each other, and for what a person and an assistant say. Needs `side`, `text`. Takes `child`, `position`, `sender`, `time`, `status`, `onRetry`, `onPressed`, `menu` and 1 more.
- No go to a row: its package doesn't bring the list yet. It is in ui_core, and works the same with Liquid Glass.
- No drag and drop: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.
- [Followed list](parts/follow-end.md), `GlassFollowEnd`: A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new. Use it for rows that keep coming at the end, such as a chat or a log. Needs `controller`, `child`. Takes `newCount`, `keepInView`, `onFollowingChanged`, `newLabel`, `alignment`, `margin`, `brightness`.
- [Arriving text](parts/arriving-text.md), `GlassArrivingText`: Arriving text shows words as they come in, without moving what is already there. Use it for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text. First `text`, without its name. Needs `done`. Takes `isNew`, `textAlign`.
- [Code block](parts/code-block.md), `GlassCodeBlock`: A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed. Use it for a command, a file or a change to read or copy. Prose is plain text. First `code`, without its name. Takes `label`, `lineNumbers`, `wrap`, `textDirection`, `copyable`, `onCopy`, `brightness`.
- [Sound bars](parts/sound-bars.md), `GlassSoundBars`: Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself. Use them for a voice message, a memo or a podcast. Needs `levels`, `position`, `duration`. Takes `onSeek`, `height`, `color`, `aheadColor`, `brightness`.
- No player controls: only Minimal has them so far. Put a button that plays beside sound bars or a slider.
- [Avatar](parts/avatar.md), `GlassAvatar`: An avatar stands for a person, with a photo or initials. Use it beside a name, or where there is no room for one. Takes `image`, `initials`, `color`, `size`, `presenceColor`, `onPressed`, `brightness`.
- [Avatar group](parts/avatar-group.md), `GlassAvatarGroup`: An avatar group shows several people in little room. Use it for the people in a project or a call. Needs `children`. Takes `max`, `size`, `brightness`.
- [Count badge](parts/badge.md), `GlassBadge`: A count badge shows a small number beside a name or a symbol. Use it for things that wait, such as unread messages. Needs `child`. Takes `count`, `label`, `place`, `brightness`.
- [Tag](parts/tag.md), `GlassTag`: A tag is a word or two that says what state or kind an item is. Use it beside an item, for a state such as Draft or Paid. Needs `label`. Takes `onDeleted`, `deleteLabel`, `enabled`, `color`, `brightness`.
- No media with fallback: Liquid Glass has no media frame of its own; a picture goes in a card or a list row as it is.
- [Empty state](parts/empty-state.md), `GlassEmptyState`: An empty state says what belongs in a place that has nothing in it yet. Use it for a list before its first item, with a way to add one. Needs `title`. Takes `icon`, `description`, `actions`, `brightness`.
- [Description list](parts/description-list.md), `GlassDescriptionList`: A description list sets labels and their values in pairs. Use it for the facts of one thing, such as a booking. Needs `items`. Takes `header`, `footer`, `margin`, `brightness`.

## Overlays

- [Dialog](parts/dialog.md), `showGlassAlert`: A dialog puts one message or decision in front of the screen, which waits until it is closed. Use it when the app needs an answer before anything else, such as before deleting a file. First `context`, without its name. Needs `title`, `actions`. Takes `message`, `content`, `onDontAskAgainChanged`, `dontAskAgainLabel`, `onHelp`, `brightness`.
- [Bottom sheet](parts/bottom-sheet.md), `GlassSheet`: A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it. Use it for a short task or a few details that belong to the page, above all on a phone. Needs `open`, `content`, `child`. Takes `onOpenChanged`, `from`, `kind`, `shape`, `brightness`, `touch`, `margin`, `cardSize` and 10 more.
- [Side sheet](parts/side-sheet.md), `GlassInspector`: A side sheet opens at the side of the window and keeps the page in place beside it. Use it on a wide window, for the details of an item or a short form. Needs `open`, `inspector`, `child`. Takes `onOpenChanged`, `brightness`.
- [Action sheet](parts/action-sheet.md), `GlassConfirmationDialog`: An action sheet lists a few commands for one item, with a way to cancel. Use it on a phone, for two to five commands. Needs `open`, `actions`, `child`. Takes `onOpenChanged`, `title`, `message`, `brightness`.
- [Popover](parts/popover.md), `GlassPopover`: A popover is a small panel beside the thing that opened it. Use it for a short note, or one or two controls, about that thing. Needs `open`, `content`, `child`. Takes `onOpenChanged`, `kind`, `shape`, `brightness`, `margin`, `place`, `feel`.
- [Hover card](parts/hover-card.md), `GlassHoverCard`: A hover card previews what is behind a name while someone points at it. Use it with a mouse, for a person or a page named in a text. Needs `content`, `child`. Takes `onPressed`, `openDelay`, `closeDelay`, `kind`, `shape`, `brightness`, `margin`, `feel`.
- [Tooltip](parts/tooltip.md), `GlassTooltip`: A tooltip is a few words that show while someone points at a control or reaches it with the keyboard. Use it for the name of an icon button, or a hint people can do without. Needs `message`, `child`. Takes `enabled`, `brightness`.
- [Tour](parts/tour.md), `GlassTour`: A tour leads people through a screen, one part at a time. Use it once, to introduce a new screen or feature. Needs `steps`, `index`, `onChanged`, `child`. Takes `onFinish`, `onSkip`, `nextLabel`, `doneLabel`, `kind`, `brightness`, `margin`, `feel`.
- [Image viewer](parts/image-viewer.md), `GlassThumbnail`: An image viewer shows a picture over the whole window, opened from its small picture. Use it for photos and drawings people want to see large or look at closely. Needs `images`, `index`. Takes `child`, `onPressed`, `cornerRadius`.
- [Menu](parts/menu.md), `GlassMenu`: A menu is a list of commands or choices that opens from a button. Use it when there are more commands than the screen has room for. Needs `items`, `child`. Takes `onPressed`, `kind`, `shape`, `brightness`, `fixedOrder`.
- [Toast or snackbar](parts/toast.md), `GlassToaster.show`: A toast says that something is done, and goes away by itself. Use it for news people can miss, such as a saved draft. First `context`, `toast`, without their names. Takes `from`, `icon`.
- [Banner](parts/banner.md), `GlassBanner`: A banner is a message in the page that stays while it matters. Use it for something that changes what people do next, such as being offline. Needs `message`. Takes `visible`, `icon`, `actionLabel`, `onAction`, `onClose`, `margin`, `brightness`.

## Feedback

- [Linear progress](parts/linear-progress.md), `GlassProgressBar`: Linear progress shows how far a task has come, as a bar that fills. Use it when it is known how much is left, such as four files to upload. Needs `value`. Takes `label`, `valueLabel`, `brightness`.
- [Circular progress](parts/circular-progress.md), `GlassSpinner`: Circular progress shows in a small space that a task is running. Use it for a wait of unknown length, beside the thing that is busy. Takes `size`, `label`, `brightness`.
- [Skeleton](parts/skeleton.md), `GlassRedacted`: A skeleton shows the shape of content that is still loading. Use it for a page or a list that takes longer than a moment. Needs `child`. Takes `redacted`, `brightness`.
- [Status view](parts/status-view.md), `GlassEmptyState`: A status view says what happened to a part of the page and what people can do about it. Use it in place of content that could not be shown, with a way to try again. Needs `title`. Takes `icon`, `description`, `actions`, `brightness`.
- [Work mark](parts/work-mark.md), `GlassWorkMark`: A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag. Use it where several things go on beside each other, such as files being sent. Needs `state`. Takes `size`, `brightness`.
- [Swap](parts/swap.md), `GlassSwap`: A swap changes a word, an icon or another small piece where it stands, and its width follows. Use it for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text. Needs `value`, `builder`. Takes `style`, `alignment`.
- [Meter](parts/meter.md), `GlassMeter`: A meter shows how much of a limited amount is in use. Use it for storage, seats or another amount with a limit. Needs `value`. Takes `min`, `max`, `warningValue`, `criticalValue`, `label`, `valueLabel`, `caption`, `semanticValue` and 1 more.

## Charts

- [Line chart](parts/line-chart.md), `GlassLineChart`: A line chart shows how a value rises and falls over time. Use it for many values in order, such as a balance each day. Needs `series`. Takes `categories`, `showArea`, `showSymbols`, `includesZero`, `valueFormat`, `formatX`, `onSelected`, `calloutBuilder` and 2 more.
- [Bar chart](parts/bar-chart.md), `GlassBarChart`: A bar chart compares amounts by the length of their bars. Use it for a few separate amounts, such as the orders of each month. Needs `categories`, `series`. Takes `valueFormat`, `visibleCount`, `initialCategory`, `onSelected`, `calloutBuilder`, `enabled`, `brightness`.
- [Area chart](parts/area-chart.md), `GlassLineChart`: An area chart is a line chart with the space below the line filled. Use it for an amount that adds up over time, such as spending. Needs `series`. Takes `categories`, `showArea`, `showSymbols`, `includesZero`, `valueFormat`, `formatX`, `onSelected`, `calloutBuilder` and 2 more.
- No chart overview: only Minimal has it so far.
- [Scatter chart](parts/scatter-chart.md), `GlassScatterChart`: A scatter chart sets each item at the place of its two values, one across and one up. Use it to see over many items whether two values go together, such as age and weight. Needs `series`. Takes `includesZero`, `valueFormat`, `formatX`, `onSelected`, `calloutBuilder`, `enabled`, `brightness`.
- [Pie or donut chart](parts/pie-chart.md), `GlassPieChart`: A pie or donut chart shows how a whole is divided. Use it for two to five parts of clearly different size. Needs `slices`. Takes `innerRadius`, `angularInset`, `cornerRadius`, `valueFormat`, `onSelected`, `centerBuilder`, `enabled`, `brightness`.
- [Heatmap](parts/heatmap.md), `GlassHeatmap`: A heatmap shows amounts as colours in a grid of rows and columns. Use it for a pattern across two scales, such as the hours of each weekday. Needs `values`, `rowLabels`, `columnLabels`. Takes `color`, `min`, `max`, `cellRatio`, `cornerRadius`, `showLegend`, `colorOf`, `valueFormat` and 4 more.
- [Gauge](parts/gauge.md), `GlassGauge`: A gauge shows one reading between a lowest and a highest value, as on a dial. Use it for a reading people check at a glance, such as the load of a server. Needs `value`. Takes `min`, `max`, `label`, `valueLabel`, `minLabel`, `maxLabel`, `style`, `brightness`.
- [Sparkline](parts/sparkline.md), `GlassSparkline`: A sparkline is a small line without axes that shows where a value is heading. Use it beside a figure or a name. Needs `values`. Takes `color`, `showArea`, `brightness`.
- [Stat tile](parts/stat-tile.md), `GlassStat`: A stat tile shows one figure with its name, and often its change. Use it for the few figures people open a page for. Needs `label`, `value`. Takes `change`, `trend`, `increaseIsPositive`, `comparison`, `history`, `historySummary`, `footnote`, `shadow` and 4 more.
- [Counter](parts/counter.md), `GlassCounter`: A counter rolls from one number to the next, digit by digit. Use it for a number that changes in front of the reader, such as a total or a score. Needs `value`. Takes `format`, `stagger`.

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
