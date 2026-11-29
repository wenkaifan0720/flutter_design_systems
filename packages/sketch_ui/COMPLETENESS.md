# Completeness

Sketch answers every row of the components the looks share: 88 with a part, and the floating action button
absent for the reason below. `SketchInventory.registry` (`package:sketch_ui/sketch_parts.dart`) holds the same
answers with a live specimen of each, and `RawInventory.verify` checks that none is missing; the example's Inventory
page shows them.

## Actions

| Component | Sketch | Notes |
| --- | --- | --- |
| Button (filled/outlined/text/danger) | `SketchButton` |  |
| Icon button | `SketchIconButton` |  |
| Floating action button (+extended, menu) | absent | see below |
| Button group / toolbar | `SketchButtonGroup`, `SketchButtonGroupItem` |  |
| Toggle button / toggle group | `SketchSegmentedButton` (`multiSelectionEnabled`) |  |
| Split button | `SketchSplitButton`, `SketchSplitAction` |  |
| Link | `SketchLink` |  |
| Keyboard key (Kbd) | `SketchKbd` |  |

## Inputs

| Component | Sketch | Notes |
| --- | --- | --- |
| Text field | `SketchTextField` |  |
| Text area | `SketchTextField` (`maxLines`) |  |
| Search field / search bar | `SketchSearchField` |  |
| Password field (reveal) | `SketchPasswordField` |  |
| Input group (prefix/suffix add-ons) | `SketchInputGroup` |  |
| OTP / PIN code | `SketchOtpField` |  |
| Number field / quantity stepper | `SketchNumberField` |  |
| Select / dropdown | `SketchSelect`, `SketchSelectItem` |  |
| Combobox / autocomplete | `SketchCombobox` |  |
| Multi-select / tag input | `SketchTagInput` | chosen values as tags |
| Checkbox | `SketchCheckbox` |  |
| Radio group | `SketchRadioGroup` |  |
| Switch | `SketchSwitch` |  |
| Slider | `SketchSlider` |  |
| Range slider | `SketchRangeValues`, `SketchRangeSlider` |  |
| Segmented control | `SketchSegmentedButton`, `SketchSegment` |  |
| Chips (filter/choice/input) | `SketchChip` |  |
| Rating | `SketchRating` |  |
| File upload / drop zone | `SketchFileUpload` |  |
| Date picker | `SketchDatePicker` | the day in the app's locale |
| Date range picker | `SketchDateRange`, `SketchDateRangePicker` |  |
| Time picker | `SketchTime`, `SketchTimeField` | typed hour and minute segments |
| Inline calendar | `SketchCalendar` |  |
| Wheel picker | `SketchWheelPicker`, `SketchWheelColumn` |  |
| Color picker | `SketchColorPicker` |  |
| Form + field (label, help, error) | `SketchField` |  |

## Navigation

| Component | Sketch | Notes |
| --- | --- | --- |
| App bar (incl. large/collapsing) | `SketchAppBar` |  |
| Bottom navigation bar | `SketchNavigationBar` |  |
| Navigation rail | `SketchNavigationRail` |  |
| Navigation drawer / sidebar | `SketchSideNavigation` | the side column; `SketchScaffold` shows it from 1024 |
| Tabs | `SketchTabBar` |  |
| Breadcrumbs | `SketchBreadcrumb`, `SketchCrumb` |  |
| Pagination | `SketchPagination` |  |
| Step progress / wizard | `SketchStepProgress` |  |
| Page indicator dots | `SketchPageDots` |  |
| Menubar (desktop) | `SketchMenuBar`, `SketchMenuBarMenu`, `SketchMenuItem` |  |
| Command palette | `SketchCommandPalette`, `SketchCommand` |  |
| Adaptive app shell / scaffold | `SketchScaffold` | the places at a phone's foot, a rail from 600, a side column from 1024 |

## Containers

| Component | Sketch | Notes |
| --- | --- | --- |
| Card | `SketchCard` |  |
| List row / list tile | `SketchListTile` |  |
| Grouped / inset list | `SketchListGroup` |  |
| Section header | `SketchSectionHeader` |  |
| Accordion / expansion / collapsible | `SketchDisclosure` |  |
| Table | `SketchTable`, `SketchTableColumn` |  |
| Data table (sort, select, paginate) | `SketchDataTable`, `SketchTableController`, `SketchDataColumn` |  |
| Divider / separator | `SketchDivider` |  |
| Scroll area / scrollbar | `SketchScrollArea` |  |
| Resizable panels / split view | `SketchSplitView` | a split view with a keyboard handle |
| Carousel | `SketchCarousel` | with page dots |
| Reorderable list | `SketchReorderableList` |  |
| Swipe actions / dismissible | `SketchSwipeRow`, `SketchSwipeAction` |  |
| Pull to refresh | `SketchPullToRefresh` |  |
| Tree view | `SketchTree`, `SketchTreeController` |  |
| Timeline | `SketchTimeline`, `SketchTimelineEntry` |  |
| Avatar | `SketchAvatar` |  |
| Avatar group / face pile | `SketchAvatarGroup` |  |
| Badge (count) | `SketchBadge` |  |
| Tag / label pill | `SketchTag` |  |
| Image / media with fallback | `SketchMedia` | a picture with a drawn fallback |
| Empty state | `SketchStatusView`, `SketchStatus.empty` |  |
| Key-value / description list | `SketchDescriptionList`, `SketchDescription` |  |

## Overlays

| Component | Sketch | Notes |
| --- | --- | --- |
| Dialog / alert dialog | `SketchButton`, `showSketchDialog`, `SketchDialog` | shown with `showSketchDialog` |
| Bottom sheet / modal sheet | `SketchButton`, `showSketchBottomSheet` | on `RawBottomSheetRoute`, standing on the bottom bar on a phone; the dialog from 1024 |
| Side sheet / drawer overlay | `SketchButton`, `showSketchSideSheet` | from the start or end edge |
| Action sheet | `SketchButton`, `showSketchActionSheet`, `SketchSheetAction` |  |
| Popover | `SketchPopover` |  |
| Hover card | `SketchHoverCard` |  |
| Tooltip | `SketchTooltip` |  |
| Menu / context menu | `SketchMenu`, `SketchMenuItem` |  |
| Toast / snackbar (stacking) | `SketchButton`, `showSketchToast` | a toast in `SketchHost`'s layer |
| Banner / inline alert | `SketchBanner` |  |

## Feedback

| Component | Sketch | Notes |
| --- | --- | --- |
| Linear progress | `SketchProgressBar` |  |
| Circular progress / spinner | `SketchSpinner` |  |
| Skeleton | `SketchSkeleton` |  |
| Loading / error / success states | `SketchStatusView`, `SketchStatus` |  |
| Meter / gauge | `SketchMeter` |  |

## Charts

| Component | Sketch | Notes |
| --- | --- | --- |
| Line chart | `SketchLineChart` |  |
| Bar chart | `SketchBarChart` |  |
| Area chart | `SketchAreaChart` |  |
| Donut / pie | `SketchPieChart`, `SketchPieSlice` |  |
| Sparkline | `SketchSparkline` |  |

## Absent

**Floating action button.** Sketch keeps a screen's one main action on the page, as the primary button
(`SketchButton.primary`, inked in the accent and drawn twice) or in the app bar. A disc floating over the content would
sit off the page's paper, over the words it covers, where a pencil drawing has nothing to stand on. An app that wants
one can place a `SketchButton.primary` or a round `SketchIconButton` in its own `Stack`; Sketch does not ship one.
