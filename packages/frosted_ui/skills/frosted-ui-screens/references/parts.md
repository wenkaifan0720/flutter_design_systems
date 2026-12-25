# The parts of frosted_ui

Find the part, then read its file: how it is made, what each parameter does, code that runs.

## Page

All in [page.md](parts/page.md).

- `FrostedApp`: The app itself: theme, dark theme, background, toasts, page motion. Takes `navigatorKey`, `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `onNavigationNotification` and 22 more.
- `FrostedScaffold`: Every page: its bar, its scrolling body, its footer with the main act. Needs `body`. Takes `topBar`, `footer`, `scroll`, `padding`, `lights`, `maxWidth`.
- `FrostedPageRoute`: Pushes a page. Needs `builder`. Takes `settings`, `maintainState`, `fullscreenDialog`, `allowSnapshotting`.
- `FrostedButtonRow`: Two or three buttons in a page's footer. Needs `children`. Takes `columns`.
- `FrostedActionBar`: A footer with a sum or a summary beside the one act (a checkout). Needs `label`, `onPressed`. Takes `summary`, `detail`, `busy`, `floating`.
- `FrostedWordmark`: The app's name at the head of the sidebar. First `name`, without its name. Takes `form`, `glyph`, `logo`.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `FrostedSettingsGroup`: Settings of one subject in a pane, a line between each two. Needs `children`. Takes `title`.
- `FrostedSwitchRow`: A setting with its switch; the whole row turns it. Needs `label`, `value`, `onChanged`. Takes `note`, `readOnly`.
- `FrostedValueRow`: A setting that opens a page or a sheet; one or two short words in value, anything longer in subtitle. Needs `title`, `onPressed`. Takes `subtitle`, `value`, `enabled`.
- `FrostedCheckRow`: A checkbox with its words as one row. Needs `label`, `value`. Takes `note`, `onChanged`, `enabled`, `tristate`.
- `FrostedFormSection`: The fields of a form in a pane, evenly spaced; bare on a sheet. Needs `children`. Takes `title`, `bare`.
- `FrostedTextFormField`: A text field that is checked in Flutter's Form. Takes `labelText`, `label`, `controller`, `initialValue`, `hintText`, `hint`, `helperText`, `helper` and 19 more.
- `FrostedDateField`: A day in a form, chosen from a calendar. Needs `value`, `onChanged`. Takes `labelText`, `label`, `firstDate`, `lastDate`, `hintText`, `hint`, `helperText`, `helper` and 2 more.
- `FrostedDateRangeField`: A first and a last day in a form. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `label`, `currentDate`, `hintText`, `hint`, `helperText`, `helper`, `errorText` and 1 more.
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
- `FrostedTrack`: One bar cut into parts of a whole. Needs `bands`. Takes `size`, `pace`, `paceLabel`, `scaleStart`, `scaleEnd`, `scaleGap`, `label`.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `FrostedSheet`: A sheet for a short form or a choice; it gives back what was chosen. Needs `title`, `children`. Takes `foot`, `edge`, `onClose`.
- `FrostedContextMenu`: Commands on a right click or a long press. Needs `items`, `child`.
- `FrostedNudge`: One line of advice inside a pane, with a small button. First `text`, without its name. Takes `icon`, `ok`, `action`.

## Actions

- [Button](parts/button.md), `FrostedButton`: A button runs an action on the current screen. Needs `child`, `onPressed`. Takes `icon`, `expand`, `size`.
- [Icon button](parts/icon-button.md), `FrostedIconButton`: An icon button puts a familiar action in a toolbar or beside an item. First `icon`, without its name. Takes `onPressed`, `selected`, `size`, `badge`.
- No floating action button: Frosted's one act stands in the navigation bar's middle (FrostedNavAction) or at the page's foot, never floating over the content.
- [Button group](parts/button-group.md), `FrostedButtonGroup`: Group a few commands that operate on the same thing. Needs `items`.
- [Toolbar](parts/toolbar.md), `FrostedButtonGroup`: A toolbar groups the commands that act on one thing, such as an editor's formatting, into a single strip that takes one Tab stop. Needs `items`.
- [Toggle group](parts/toggle-group.md), `FrostedToggleGroup`: Use a toggle group for a small set of choices whose state stays visible. Needs `segments`, `selected`, `onSelectionChanged`. Takes `multiSelectionEnabled`, `emptySelectionAllowed`.
- [Split button](parts/split-button.md), `FrostedSplitButton`: A split button keeps a frequent action one press away and puts related alternatives in a menu. Needs `label`, `onPressed`, `actions`. Takes `menuLabel`, `glass`.
- [Link](parts/link.md), `FrostedLink`: Use a link when its words name a place the reader can visit. First `text`, without its name. Needs `link`, `onPressed`. Takes `linkKey`, `textAlign`.
- [Keyboard key](parts/keyboard-key.md), `FrostedKbd`: A keyboard key label shows which key runs a command. First `label`, without its name. Takes `semanticsLabel`.

## Inputs

- [Text field](parts/text-field.md), `FrostedTextField`: Use a text field for a short, single-line answer such as the name of a draft. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `onEditingComplete`, `controller`, `hintText` and 17 more.
- [Text area](parts/text-area.md), `FrostedTextArea`: Use a text area for a note that can span several lines. Takes `labelText`, `label`, `value`, `onChanged`, `controller`, `hintText`, `hint`, `helperText` and 7 more.
- [Search field](parts/search-field.md), `FrostedSearchField`: Use a search field to narrow a collection by the words someone remembers. Takes `hintText`, `value`, `onChanged`, `onSubmitted`, `controller`, `labelText`, `onClear`, `clearLabel` and 1 more.
- [Password field](parts/password-field.md), `FrostedPasswordField`: Use a password field when the reader needs to enter a secret and briefly check their typing. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `controller`, `hintText`, `hint` and 6 more.
- [Input group](parts/input-group.md), `FrostedInputGroup`: Use an input group for an editable value with a fixed unit or other context beside it. Takes `labelText`, `label`, `prefix`, `suffix`, `value`, `onChanged`, `onSubmitted`, `controller` and 9 more.
- [One-time code](parts/one-time-code.md), `FrostedInputOtp`: A one-time code field collects a short code as one value, even when it draws separate places for each digit. Takes `length`, `labelText`, `label`, `onChanged`, `onCompleted`, `onSubmitted`, `controller`, `errorText` and 8 more.
- [Number field](parts/number-field.md), `FrostedNumberField`: A number field lets someone adjust a quantity in predictable steps. Needs `value`, `onChanged`. Takes `labelText`, `label`, `step`, `min`, `max`, `note`, `unit`, `money` and 1 more.
- [Select](parts/select.md), `FrostedSelect`: Use a select for one answer from a fixed list. Needs `options`. Takes `value`, `onChanged`, `labelText`, `label`, `hintText`, `hint`, `helperText`, `helper` and 2 more.
- [Combobox](parts/combobox.md), `FrostedCombobox`: Use a combobox to choose a known item from a list that is easier to search than to scan. Takes `labelText`, `label`, `options`, `search`, `debounceDuration`, `value`, `onSelected`, `isOptionEnabled` and 10 more.
- [Multi-select](parts/multi-select.md), `FrostedMultiSelect`: A multi-select keeps several answers in a single field. Needs `values`, `onChanged`. Takes `labelText`, `label`, `options`, `search`, `debounceDuration`, `isOptionEnabled`, `displayStringForOption`, `onCreate` and 8 more.
- [Checkbox](parts/checkbox.md), `FrostedCheckbox`: A checkbox records an independent yes-or-no choice. Needs `value`. Takes `onChanged`, `error`, `tristate`.
- [Checkbox group](parts/checkbox-group.md), `FrostedCheckboxGroup`: A checkbox group asks one question with several independent answers. Needs `options`, `labelOf`. Takes `value`, `initialValue`, `onChanged`, `isEnabled`, `labelText`, `helperText`, `errorText`, `required` and 2 more.
- [Radio group](parts/radio-group.md), `FrostedRadioGroup`: Use radio buttons for one answer among a few visible alternatives. Needs `options`. Takes `labelText`, `label`, `value`, `onChanged`, `errorText`, `error`.
- [Switch](parts/switch.md), `FrostedSwitch`: A switch changes a setting immediately. Needs `value`, `onChanged`. Takes `readOnly`.
- [Slider](parts/slider.md), `FrostedSlider`: A slider changes one value along a bounded track. Needs `value`, `onChanged`. Takes `min`, `max`, `divisions`, `semanticFormatterCallback`, `onChangeStart`, `onChangeEnd`, `mouseCursor`.
- [Range slider](parts/range-slider.md), `FrostedRangeSlider`: A range slider sets a lower and upper bound together. Needs `values`, `onChanged`. Takes `min`, `max`, `divisions`, `minGap`, `semanticFormatterCallback`, `onChangeStart`, `onChangeEnd`, `startLabel` and 1 more.
- [Segmented control](parts/segmented-control.md), `FrostedSegmentedButton`: A segmented control offers a small set of mutually exclusive values. Needs `segments`, `value`, `onChanged`, `label`. Takes `fill`, `labelled`.
- [Chips](parts/chips.md), `FrostedChip`: A filter chip lets a reader apply or remove one condition without leaving the list. First `label`, without its name. Takes `onPressed`, `selected`, `onDeleted`, `deleteLabel`, `icon`, `isEnabled`.
- [Rating](parts/rating.md), `FrostedRating`: A rating records a judgment on a small, ordered scale. Needs `value`. Takes `onChanged`, `max`, `allowHalf`, `size`.
- [File upload](parts/file-upload.md), `FrostedFileUpload`: A file input lets someone select a document from their device. Takes `labelText`, `label`, `onPressed`, `files`, `onRemoved`, `hintText`, `hint`, `dragging` and 3 more.
- [Date picker](parts/date-picker.md), `FrostedDatePicker`: Use a date picker when someone needs to choose a single day. Takes `value`, `onChanged`, `firstDate`, `lastDate`, `currentDate`, `onDisplayedMonthChanged`, `errorText`.
- [Date range picker](parts/date-range-picker.md), `FrostedDateRangePicker`: A date range picker takes two related dates, such as arrival and departure. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `currentDate`, `months`, `errorText`.
- [Time picker](parts/time-picker.md), `FrostedTimePicker`: A time picker sets the hour and minute of a recurring event. Takes `value`, `onChanged`, `minuteInterval`, `errorText`.
- [Date-time picker](parts/date-time-picker.md), `FrostedDateTimePicker`: A date-time picker sets a day and a time together as one value, such as when a meeting starts. Needs `value`, `onChanged`, `firstDate`, `lastDate`. Takes `labelText`, `label`, `helperText`, `helper`, `errorText`, `error`, `currentDate`, `initialTime` and 1 more.
- [Inline calendar](parts/calendar.md), `FrostedCalendar`: An inline calendar keeps dates visible while a reader compares days. Needs `firstDate`, `lastDate`. Takes `value`, `onChanged`, `currentDate`, `months`, `selectableDayPredicate`.
- [Wheel picker](parts/wheel-picker.md), `FrostedWheelPicker`: A wheel or stepped dial makes an ordered set of values easy to browse one at a time. Needs `options`, `value`. Takes `onChanged`, `looping`, `width`.
- [Ruler picker](parts/ruler-picker.md), `FrostedRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `majorEvery`, `format`, `onChangeStart`, `onChangeEnd`.
- [Dial picker](parts/dial-picker.md), `FrostedDialPicker`: A dial picker sets a number by turning a knob round an arc, as on a thermostat or an amplifier. Needs `value`, `onChanged`. Takes `min`, `max`, `step`, `pageStep`, `format`, `label`, `size`, `onChangeStart` and 1 more.
- [Color picker](parts/color-picker.md), `FrostedColorPicker`: A colour picker combines related controls for choosing a colour. Needs `value`, `onChanged`. Takes `showAlpha`, `showHex`.
- [Form field](parts/form-field.md), `FrostedTextField`: A form field puts a label, instructions and validation beside one input. Takes `labelText`, `label`, `value`, `onChanged`, `onSubmitted`, `onEditingComplete`, `controller`, `hintText` and 17 more.

## Navigation

- [App bar](parts/app-bar.md), `FrostedAppBar`: An app bar identifies the current screen and keeps its most relevant actions close. Takes `title`, `caption`, `leading`, `backLabel`, `actions`, `bellKey`, `avatarKey`.
- [Bottom navigation bar](parts/navigation-bar.md), `FrostedNavigationBar`: A bottom navigation bar keeps the main destinations of an app within reach. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `accessory`, `solid`.
- [Navigation rail](parts/navigation-rail.md), `FrostedNavigationRail`: A navigation rail keeps a short list of destinations along the leading edge of a view, leaving room for the current page. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `leading`, `trailing`.
- [Navigation drawer](parts/navigation-drawer.md), `FrostedNavigationDrawer`: A navigation drawer or sidebar gives destinations room for a full label. Needs `items`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`, `brand`, `profileCurrent`, `noneCurrent`, `solid`.
- [Tabs](parts/tabs.md), `FrostedTabBar`: Tabs switch between related sections of the same view. Needs `tabs`. Takes `selectedIndex`, `onChanged`, `expand`, `badges`.
- [Breadcrumbs](parts/breadcrumbs.md), `FrostedBreadcrumb`: Breadcrumbs show where a page sits within a hierarchy. Needs `items`.
- [Pagination](parts/pagination.md), `FrostedPagination`: Pagination gives a long set of results stable page boundaries. Needs `pageCount`, `selectedIndex`. Takes `onChanged`.
- [Step progress](parts/step-progress.md), `FrostedStepProgress`: A step indicator shows progress through a short, predictable sequence. Needs `count`, `currentStep`, `name`. Takes `phase`.
- [Page indicator dots](parts/page-dots.md), `FrostedPageDots`: Page dots show a position within a short, fixed sequence. Needs `pageCount`, `selectedIndex`. Takes `onChanged`, `position`.
- [Menu bar](parts/menu-bar.md), `FrostedMenuBar`: A menu bar groups commands by purpose on a desktop screen. Needs `menus`.
- [Command palette](parts/command-palette.md), `FrostedCommand`: A command palette makes actions searchable by name. Needs `commands`. Takes `onSelected`, `hintText`, `width`, `maxHeight`, `labelText`.
- [App shell](parts/app-shell.md), `FrostedAppShell`: An app shell holds the app’s top-level destinations and their navigation: a tab bar on a phone, a rail or a sidebar on a wider window. Needs `destinations`, `branches`. Takes `selectedIndex`, `onDestinationSelected`, `header`, `footer`, `navigatorKeys`, `backBehavior`, `hideBarOnPush`, `sidebarWidth`.

## Containers

- [Card](parts/card.md), `FrostedCard`: A card keeps a small piece of content and its actions together. Needs `child`. Takes `padding`, `onPressed`.
- [List row](parts/list-row.md), `FrostedListTile`: Use a list row for one item in a collection. Needs `title`. Takes `leading`, `meta`, `trailing`, `mid`, `action`, `onPressed`, `opensInPlace`, `enabled` and 2 more.
- [Grouped list](parts/grouped-list.md), `FrostedListSection`: A grouped list puts related rows under one subject. Needs `rows`. Takes `title`, `aside`, `trailing`, `tile`, `timeline`, `hairlines`, `label`.
- [Section header](parts/section-header.md), `FrostedSectionHeader`: A section header names the group that follows it. First `title`, without its name. Takes `aside`, `trailing`.
- [Disclosure](parts/disclosure.md), `FrostedDisclosure`: A disclosure lets readers open a short detail where they need it. Needs `title`, `child`. Takes `meta`, `leading`, `initiallyExpanded`, `expanded`, `onExpansionChanged`, `value`, `headingLevel`.
- [Accordion](parts/accordion.md), `FrostedAccordion`: An accordion stacks related disclosures under one set of headings, so readers can scan the questions and open only the answer they need. Needs `children`. Takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple`, `collapsible`.
- [Table](parts/table.md), `FrostedTable`: Use a table to compare the same facts across several items. Needs `columns`, `rows`. Takes `minColumnWidth`, `semanticsLabel`.
- [Data table](parts/data-table.md), `FrostedDataTable`: Use a data table when readers need to work with the records they are comparing. Needs `controller`, `cellBuilder`. Takes `selectable`, `onActivate`.
- [Divider](parts/divider.md), `FrostedDivider`: A divider marks a boundary inside a short run of content. Takes `height`, `thickness`, `indent`, `endIndent`, `color`.
- [Scroll area](parts/scroll-area.md), `FrostedScrollArea`: A scroll area keeps a long sequence in a bounded part of the screen. Needs `controller`, `child`. Takes `axis`, `alwaysShown`, `focusable`.
- [Resizable panels](parts/resizable-panels.md), `FrostedResizable`: A split view lets a reader trade space between two related panes. Needs `first`, `second`. Takes `axis`, `fraction`, `initialFraction`, `onChanged`, `minFirst`, `minSecond`.
- [Carousel](parts/carousel.md), `FrostedCarouselView`: Use a carousel when the reader can inspect a short sequence one item at a time. Needs `children`. Takes `height`, `viewportFraction`, `loop`, `autoplay`, `controller`, `onPageChanged`, `stepsBesideDots`.
- [Reorderable list](parts/reorderable-list.md), `FrostedReorderableListView`: Use a reorderable list when the sequence belongs to the reader. Needs `items`, `onReorder`, `itemBuilder`, `labelOf`. Takes `keyOf`, `shrinkWrap`, `controller`, `padding`.
- [Swipe actions](parts/swipe-actions.md), `FrostedSwipeActions`: Swipe actions keep a contextual command beside the row it affects. Needs `child`. Takes `leading`, `trailing`, `fullSwipe`, `initiallyOpen`.
- [Pull to refresh](parts/pull-to-refresh.md), `FrostedRefreshIndicator`: Pull to refresh asks for a new version of an existing list. Needs `onRefresh`, `child`.
- [Tree view](parts/tree-view.md), `FrostedTreeView`: A tree lets readers explore a hierarchy without leaving the current view. Needs `controller`, `labelOf`. Takes `leadingOf`, `onActivate`.
- [Timeline](parts/timeline.md), `FrostedTimeline`: A timeline puts events in time order. Needs `entries`.
- [Chat bubble](parts/chat-bubble.md), `FrostedMessageBubble`: A chat bubble holds one message in a conversation, on the side of the person who sent it. Needs `side`, `text`. Takes `child`, `position`, `sender`, `time`, `status`, `onRetry`.
- [Avatar](parts/avatar.md), `FrostedAvatar`: An avatar identifies a person in a small space. First `initials`, without its name. Takes `image`, `size`, `name`, `onPressed`, `selected`, `dimmed`.
- [Avatar group](parts/avatar-group.md), `FrostedAvatarGroup`: An avatar group shows who is involved when space is limited. First `names`, without its name. Takes `size`, `max`, `total`.
- [Count badge](parts/badge.md), `FrostedBadge`: A count badge adds a short quantity to a named item. First `count`, without its name. Takes `child`, `label`, `max`, `isLabelVisible`.
- [Tag](parts/tag.md), `FrostedTag`: A tag puts a short category or status next to an item. First `label`, without its name. Takes `icon`, `tone`, `variant`, `figure`, `lead`.
- [Media with fallback](parts/media.md), `FrostedMedia`: A media frame reserves space for a picture while it is unavailable. Takes `image`, `seed`, `aspect`, `radius`, `fit`, `label`, `child`.
- [Empty state](parts/empty-state.md), `FrostedEmptyState`: An empty state explains what belongs in a collection before its first item appears. Needs `title`. Takes `body`, `actionLabel`, `actionIcon`, `onAction`, `actionKey`.
- [Description list](parts/description-list.md), `FrostedDescriptionList`: A description list pairs each label with a value for one record. Needs `children`. Takes `grid`.

## Overlays

- [Dialog](parts/dialog.md), `FrostedDialog`: A dialog brings a short message or decision in front of the current screen. Needs `title`. Takes `message`, `content`, `actions`, `confirmLabel`, `cancelLabel`, `onConfirm`, `onCancel`, `isDestructiveAction`.
- [Bottom sheet](parts/bottom-sheet.md), `FrostedBottomSheet`: A bottom sheet gives a short task or a few details their own surface while keeping the current page in place. Needs `child`. Takes `title`, `actions`, `onClose`.
- [Side sheet](parts/side-sheet.md), `FrostedSheet.showSide`: A side sheet keeps details about the current item beside the page. First `context`, without its name. Needs `title`, `builder`. Takes `foot`, `edge`, `width`.
- [Action sheet](parts/action-sheet.md), `FrostedActionSheet`: An action sheet gathers a few operations on one item. Needs `actions`. Takes `title`, `message`, `cancelLabel`.
- [Popover](parts/popover.md), `FrostedPopover`: A popover attaches a short explanation or a small control to the object it describes. Needs `builder`, `content`. Takes `child`, `width`, `placement`, `controller`, `onOpenChanged`.
- [Hover card](parts/hover-card.md), `FrostedHoverCard`: A hover card offers a quick look at a linked item. Needs `child`, `content`. Takes `width`, `placement`.
- [Tooltip](parts/tooltip.md), `FrostedTooltip`: A tooltip gives a short hint about a control. Needs `message`, `child`. Takes `waitDuration`, `showDuration`.
- [Tour](parts/tour.md), `FrostedTour`: A tour walks a person through a screen one step at a time, spotlighting each part with a card that explains it. Needs `steps`, `step`, `onStepChanged`, `child`. Takes `onFinish`, `onSkip`.
- [Menu](parts/menu.md), `FrostedMenu`: A menu keeps related commands together until they are needed. Needs `items`, `onSelected`. Takes `title`, `width`.
- [Toast or snackbar](parts/toast.md), `showFrostedSnackBar`: A toast confirms a completed action without interrupting the next one. First `context`, `message`, without their names. Takes `title`, `tone`, `icon`, `actionLabel`, `onAction`.
- [Banner](parts/banner.md), `FrostedBanner`: A banner keeps a message in the page while it still matters. Needs `icon`, `title`, `body`. Takes `padding`.

## Feedback

- [Linear progress](parts/linear-progress.md), `FrostedLinearProgressIndicator`: A linear progress indicator shows how far a task has advanced. Needs `label`. Takes `value`, `valueLabel`, `minHeight`.
- [Circular progress](parts/circular-progress.md), `FrostedCircularProgressIndicator`: A circular indicator fits a wait in a small space. Takes `value`, `label`, `valueLabel`, `size`, `strokeWidth`.
- [Skeleton](parts/skeleton.md), `FrostedSkeleton`: A skeleton reserves space for content that is still loading. Takes `width`, `height`, `shape`.
- [Status view](parts/status-view.md), `FrostedStatusView`: A status view explains what happened to a whole region of a page. Takes `message`.
- [Meter](parts/meter.md), `FrostedMeter`: A meter compares a current amount with a known limit. First `fraction`, without its name. Needs `hue`. Takes `over`, `size`, `label`.

## Charts

- [Line chart](parts/line-chart.md), `FrostedLineChart`: A line chart joins measurements in order so changes in direction are easy to see. Needs `label`, `series`. Takes `labels`, `format`, `current`, `curved`, `height`, `showTableToggle`, `labelHeader`.
- [Bar chart](parts/bar-chart.md), `FrostedBarChart`: A bar chart compares separate amounts against the same baseline. Needs `label`, `series`. Takes `labels`, `format`, `current`, `height`, `showTableToggle`, `labelHeader`.
- [Area chart](parts/area-chart.md), `FrostedAreaChart`: An area chart shows the size of a quantity across an interval. Needs `label`, `series`. Takes `labels`, `format`, `current`, `curved`, `height`, `showTableToggle`, `labelHeader`.
- [Scatter chart](parts/scatter-chart.md), `FrostedScatter`: A scatter chart plots each item by two values, one across and one up, so a relation between them shows as the shape of the cloud. Needs `series`. Takes `formatX`, `formatY`, `valueFormat`, `semanticSummary`, `height`, `onActivePointChanged`, `interaction`, `onShowTable`.
- [Pie or donut chart](parts/pie-chart.md), `FrostedPieChart`: A pie or donut chart shows how a small number of categories divide a whole. Needs `label`, `slices`. Takes `center`, `donut`, `size`, `showLegend`, `showTableToggle`, `labelHeader`.
- [Heatmap](parts/heatmap.md), `FrostedHeatmap`: A heatmap lays values out on a grid of rows and columns, each cell's colour standing for its value. Needs `values`, `rowLabels`, `columnLabels`. Takes `min`, `max`, `valueFormat`, `semanticSummary`, `showLegend`, `onActiveCellChanged`, `interaction`, `onShowTable`.
- [Gauge](parts/gauge.md), `FrostedGauge`: A gauge shows one reading on a dial between a minimum and a maximum, often with zones that say when the reading is fine, high or too high. Needs `value`. Takes `min`, `max`, `low`, `high`, `optimum`, `label`, `valueFormat`, `semanticValue` and 1 more.
- [Sparkline](parts/sparkline.md), `FrostedSparkline`: A sparkline gives a compact impression of change beside a value or a heading. First `values`, without its name. Needs `label`. Takes `color`, `area`, `height`, `width`, `format`.
- [Stat tile](parts/stat-tile.md), `FrostedStat`: A stat tile states one figure with its name, and often its change against an earlier period. Needs `label`, `value`. Takes `valueParts`, `change`, `trend`, `increaseIsPositive`, `comparison`, `history`, `historySummary`, `footnote` and 2 more.

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
