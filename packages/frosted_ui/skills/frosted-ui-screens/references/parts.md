# The parts of frosted_ui

Find the part, then read its file: how it is made, every parameter, code that runs.

## Page

All in [page.md](parts/page.md).

- `FrostedApp`: The app itself: theme, dark theme, background, toasts, page motion.
- `FrostedScaffold`: Every page: its bar, its scrolling body, its footer with the main act.
- `FrostedPageRoute`: Pushes a page.
- `FrostedButtonRow`: Two or three buttons in a page's footer.
- `FrostedActionBar`: A footer with a sum or a summary beside the one act (a checkout).
- `FrostedWordmark`: The app's name at the head of the sidebar.

## Rows and forms

All in [rows-and-forms.md](parts/rows-and-forms.md).

- `FrostedSettingsGroup`: Settings of one subject in a pane, a line between each two.
- `FrostedSwitchRow`: A setting with its switch; the whole row turns it.
- `FrostedValueRow`: A setting that shows its value and opens a page or a sheet.
- `FrostedCheckRow`: A checkbox with its words as one row.
- `FrostedFormSection`: The fields of a form in a pane, evenly spaced; bare on a sheet.
- `FrostedTextFormField`: A text field that is checked in Flutter's Form.
- `FrostedDateField`: A day in a form, chosen from a calendar.
- `FrostedDateRangeField`: A first and a last day in a form.
- `FrostedAmountField`: Money typed into a form.
- `FrostedFieldPair`: Two short fields on one line.
- `FrostedFilterChipGroup`: One filter out of a row of chips over a list.
- `FrostedChoices`: One of a few short options as chips in a form.
- `FrostedIconPicker`: One icon out of a grid.
- `FrostedPickerRow`: A choice with a mark and two lines that opens a list.
- `FrostedRowGroup`: Rows without a pane, for a page that is one list.
- `FrostedRowEnd`: An amount over a small note at a row's end.

## Marks and figures

All in [marks-and-figures.md](parts/marks-and-figures.md).

- `FrostedCardHeader`: A pane's title, with a note or a small control at its end.
- `FrostedMonogram`: A name's initials on a tinted square, before a row.
- `FrostedIconMark`: An icon on a tinted square, before a row.
- `FrostedHueDot`: A dot in a category's colour.
- `FrostedAmount`: Money in a row or a column, green with a plus when it comes in.
- `FrostedMoney`: The one large sum of a page.
- `FrostedStats`: Two or three small figures together in a pane, each a FrostedFigure.
- `FrostedPercent`: A percentage as a figure.
- `FrostedTrack`: One bar cut into parts of a whole.

## Over the page

All in [over-the-page.md](parts/over-the-page.md).

- `FrostedSheet`: A sheet for a short form or a choice; it gives back what was chosen.
- `FrostedContextMenu`: Commands on a right click or a long press.
- `FrostedNudge`: One line of advice inside a pane, with a small button.

## Actions

- [Button](parts/button.md), `FrostedButton`: A button runs an action on the current screen.
- [Icon button](parts/icon-button.md), `FrostedIconButton`: An icon button puts a familiar action in a toolbar or beside an item.
- No floating action button: Frosted's one act stands in the navigation bar's middle (FrostedNavAction) or at the page's foot, never floating over the content.
- [Button group](parts/button-group.md), `FrostedButtonGroup`: Group a few commands that operate on the same thing.
- [Toolbar](parts/toolbar.md), `FrostedButtonGroup`: A toolbar groups the commands that act on one thing, such as an editor's formatting, into a single strip that takes one Tab stop.
- [Toggle group](parts/toggle-group.md), `FrostedToggleGroup`: Use a toggle group for a small set of choices whose state stays visible.
- [Split button](parts/split-button.md), `FrostedSplitButton`: A split button keeps a frequent action one press away and puts related alternatives in a menu.
- [Link](parts/link.md), `FrostedLink`: Use a link when its words name a place the reader can visit.
- [Keyboard key](parts/keyboard-key.md), `FrostedKbd`: A keyboard key label shows which key runs a command.

## Inputs

- [Text field](parts/text-field.md), `FrostedTextField`: Use a text field for a short, single-line answer such as the name of a draft.
- [Text area](parts/text-area.md), `FrostedTextArea`: Use a text area for a note that can span several lines.
- [Search field](parts/search-field.md), `FrostedSearchField`: Use a search field to narrow a collection by the words someone remembers.
- [Password field](parts/password-field.md), `FrostedPasswordField`: Use a password field when the reader needs to enter a secret and briefly check their typing.
- [Input group](parts/input-group.md), `FrostedInputGroup`: Use an input group for an editable value with a fixed unit or other context beside it.
- [One-time code](parts/one-time-code.md), `FrostedInputOtp`: A one-time code field collects a short code as one value, even when it draws separate places for each digit.
- [Number field](parts/number-field.md), `FrostedNumberField`: A number field lets someone adjust a quantity in predictable steps.
- [Select](parts/select.md), `FrostedSelect`: Use a select for one answer from a fixed list.
- [Combobox](parts/combobox.md), `FrostedCombobox`: Use a combobox to choose a known item from a list that is easier to search than to scan.
- [Multi-select](parts/multi-select.md), `FrostedMultiSelect`: A multi-select keeps several answers in a single field.
- [Checkbox](parts/checkbox.md), `FrostedCheckbox`: A checkbox records an independent yes-or-no choice.
- [Checkbox group](parts/checkbox-group.md), `FrostedCheckboxGroup`: A checkbox group asks one question with several independent answers.
- [Radio group](parts/radio-group.md), `FrostedRadioGroup`: Use radio buttons for one answer among a few visible alternatives.
- [Switch](parts/switch.md), `FrostedSwitch`: A switch changes a setting immediately.
- [Slider](parts/slider.md), `FrostedSlider`: A slider changes one value along a bounded track.
- [Range slider](parts/range-slider.md), `FrostedRangeSlider`: A range slider sets a lower and upper bound together.
- [Segmented control](parts/segmented-control.md), `FrostedSegmentedButton`: A segmented control offers a small set of mutually exclusive values.
- [Chips](parts/chips.md), `FrostedChip`: A filter chip lets a reader apply or remove one condition without leaving the list.
- [Rating](parts/rating.md), `FrostedRating`: A rating records a judgment on a small, ordered scale.
- [File upload](parts/file-upload.md), `FrostedFileUpload`: A file input lets someone select a document from their device.
- [Date picker](parts/date-picker.md), `FrostedDatePicker`: Use a date picker when someone needs to choose a single day.
- [Date range picker](parts/date-range-picker.md), `FrostedDateRangePicker`: A date range picker takes two related dates, such as arrival and departure.
- [Time picker](parts/time-picker.md), `FrostedTimePicker`: A time picker sets the hour and minute of a recurring event.
- [Date-time picker](parts/date-time-picker.md), `FrostedDateTimePicker`: A date-time picker sets a day and a time together as one value, such as when a meeting starts.
- [Inline calendar](parts/calendar.md), `FrostedCalendar`: An inline calendar keeps dates visible while a reader compares days.
- [Wheel picker](parts/wheel-picker.md), `FrostedWheelPicker`: A wheel or stepped dial makes an ordered set of values easy to browse one at a time.
- [Ruler picker](parts/ruler-picker.md), `FrostedRulerPicker`: A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.
- [Dial picker](parts/dial-picker.md), `FrostedDialPicker`: A dial picker sets a number by turning a knob round an arc, as on a thermostat or an amplifier.
- [Color picker](parts/color-picker.md), `FrostedColorPicker`: A colour picker combines related controls for choosing a colour.
- [Form field](parts/form-field.md), `FrostedTextField`: A form field puts a label, instructions and validation beside one input.

## Navigation

- [App bar](parts/app-bar.md), `FrostedAppBar`: An app bar identifies the current screen and keeps its most relevant actions close.
- [Bottom navigation bar](parts/navigation-bar.md), `FrostedNavigationBar`: A bottom navigation bar keeps the main destinations of an app within reach.
- [Navigation rail](parts/navigation-rail.md), `FrostedNavigationRail`: A navigation rail keeps a short list of destinations along the leading edge of a view, leaving room for the current page.
- [Navigation drawer](parts/navigation-drawer.md), `FrostedNavigationDrawer`: A navigation drawer or sidebar gives destinations room for a full label.
- [Tabs](parts/tabs.md), `FrostedTabBar`: Tabs switch between related sections of the same view.
- [Breadcrumbs](parts/breadcrumbs.md), `FrostedBreadcrumb`: Breadcrumbs show where a page sits within a hierarchy.
- [Pagination](parts/pagination.md), `FrostedPagination`: Pagination gives a long set of results stable page boundaries.
- [Step progress](parts/step-progress.md), `FrostedStepProgress`: A step indicator shows progress through a short, predictable sequence.
- [Page indicator dots](parts/page-dots.md), `FrostedPageDots`: Page dots show a position within a short, fixed sequence.
- [Menu bar](parts/menu-bar.md), `FrostedMenuBar`: A menu bar groups commands by purpose on a desktop screen.
- [Command palette](parts/command-palette.md), `FrostedCommand`: A command palette makes actions searchable by name.
- [App shell](parts/app-shell.md), `FrostedAppShell`: An app shell holds the app’s top-level destinations and their navigation: a tab bar on a phone, a rail or a sidebar on a wider window.

## Containers

- [Card](parts/card.md), `FrostedCard`: A card keeps a small piece of content and its actions together.
- [List row](parts/list-row.md), `FrostedListTile`: Use a list row for one item in a collection.
- [Grouped list](parts/grouped-list.md), `FrostedListSection`: A grouped list puts related rows under one subject.
- [Section header](parts/section-header.md), `FrostedSectionHeader`: A section header names the group that follows it.
- [Disclosure](parts/disclosure.md), `FrostedDisclosure`: A disclosure lets readers open a short detail where they need it.
- [Accordion](parts/accordion.md), `FrostedAccordion`: An accordion stacks related disclosures under one set of headings, so readers can scan the questions and open only the answer they need.
- [Table](parts/table.md), `FrostedTable`: Use a table to compare the same facts across several items.
- [Data table](parts/data-table.md), `FrostedDataTable`: Use a data table when readers need to work with the records they are comparing.
- [Divider](parts/divider.md), `FrostedDivider`: A divider marks a boundary inside a short run of content.
- [Scroll area](parts/scroll-area.md), `FrostedScrollArea`: A scroll area keeps a long sequence in a bounded part of the screen.
- [Resizable panels](parts/resizable-panels.md), `FrostedResizable`: A split view lets a reader trade space between two related panes.
- [Carousel](parts/carousel.md), `FrostedCarouselView`: Use a carousel when the reader can inspect a short sequence one item at a time.
- [Reorderable list](parts/reorderable-list.md), `FrostedReorderableListView`: Use a reorderable list when the sequence belongs to the reader.
- [Swipe actions](parts/swipe-actions.md), `FrostedSwipeActions`: Swipe actions keep a contextual command beside the row it affects.
- [Pull to refresh](parts/pull-to-refresh.md), `FrostedRefreshIndicator`: Pull to refresh asks for a new version of an existing list.
- [Tree view](parts/tree-view.md), `FrostedTreeView`: A tree lets readers explore a hierarchy without leaving the current view.
- [Timeline](parts/timeline.md), `FrostedTimeline`: A timeline puts events in time order.
- [Chat bubble](parts/chat-bubble.md), `FrostedMessageBubble`: A chat bubble holds one message in a conversation, on the side of the person who sent it.
- [Avatar](parts/avatar.md), `FrostedAvatar`: An avatar identifies a person in a small space.
- [Avatar group](parts/avatar-group.md), `FrostedAvatarGroup`: An avatar group shows who is involved when space is limited.
- [Count badge](parts/badge.md), `FrostedBadge`: A count badge adds a short quantity to a named item.
- [Tag](parts/tag.md), `FrostedTag`: A tag puts a short category or status next to an item.
- [Media with fallback](parts/media.md), `FrostedMedia`: A media frame reserves space for a picture while it is unavailable.
- [Empty state](parts/empty-state.md), `FrostedEmptyState`: An empty state explains what belongs in a collection before its first item appears.
- [Description list](parts/description-list.md), `FrostedDescriptionList`: A description list pairs each label with a value for one record.

## Overlays

- [Dialog](parts/dialog.md), `FrostedDialog`: A dialog brings a short message or decision in front of the current screen.
- [Bottom sheet](parts/bottom-sheet.md), `FrostedBottomSheet`: A bottom sheet gives a short task or a few details their own surface while keeping the current page in place.
- [Side sheet](parts/side-sheet.md), `FrostedSheet.showSide`: A side sheet keeps details about the current item beside the page.
- [Action sheet](parts/action-sheet.md), `FrostedActionSheet`: An action sheet gathers a few operations on one item.
- [Popover](parts/popover.md), `FrostedPopover`: A popover attaches a short explanation or a small control to the object it describes.
- [Hover card](parts/hover-card.md), `FrostedHoverCard`: A hover card offers a quick look at a linked item.
- [Tooltip](parts/tooltip.md), `FrostedTooltip`: A tooltip gives a short hint about a control.
- [Tour](parts/tour.md), `FrostedTour`: A tour walks a person through a screen one step at a time, spotlighting each part with a card that explains it.
- [Menu](parts/menu.md), `FrostedMenu`: A menu keeps related commands together until they are needed.
- [Toast or snackbar](parts/toast.md), `showFrostedSnackBar`: A toast confirms a completed action without interrupting the next one.
- [Banner](parts/banner.md), `FrostedBanner`: A banner keeps a message in the page while it still matters.

## Feedback

- [Linear progress](parts/linear-progress.md), `FrostedLinearProgressIndicator`: A linear progress indicator shows how far a task has advanced.
- [Circular progress](parts/circular-progress.md), `FrostedCircularProgressIndicator`: A circular indicator fits a wait in a small space.
- [Skeleton](parts/skeleton.md), `FrostedSkeleton`: A skeleton reserves space for content that is still loading.
- [Status view](parts/status-view.md), `FrostedStatusView`: A status view explains what happened to a whole region of a page.
- [Meter](parts/meter.md), `FrostedMeter`: A meter compares a current amount with a known limit.

## Charts

- [Line chart](parts/line-chart.md), `FrostedLineChart`: A line chart joins measurements in order so changes in direction are easy to see.
- [Bar chart](parts/bar-chart.md), `FrostedBarChart`: A bar chart compares separate amounts against the same baseline.
- [Area chart](parts/area-chart.md), `FrostedAreaChart`: An area chart shows the size of a quantity across an interval.
- [Scatter chart](parts/scatter-chart.md), `FrostedScatter`: A scatter chart plots each item by two values, one across and one up, so a relation between them shows as the shape of the cloud.
- [Pie or donut chart](parts/pie-chart.md), `FrostedPieChart`: A pie or donut chart shows how a small number of categories divide a whole.
- [Heatmap](parts/heatmap.md), `FrostedHeatmap`: A heatmap lays values out on a grid of rows and columns, each cell's colour standing for its value.
- [Gauge](parts/gauge.md), `FrostedGauge`: A gauge shows one reading on a dial between a minimum and a maximum, often with zones that say when the reading is fine, high or too high.
- [Sparkline](parts/sparkline.md), `FrostedSparkline`: A sparkline gives a compact impression of change beside a value or a heading.
- [Stat tile](parts/stat-tile.md), `FrostedStat`: A stat tile states one figure with its name, and often its change against an earlier period.

## The theme

Colours, text styles, distances and icons by name: [theme.md](theme.md).
