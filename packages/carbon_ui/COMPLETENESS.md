# Completeness

Carbon answers every row of the components the looks share: 88 with a part, and the floating action button
absent for the reason below. `CarbonInventory.registry` (`package:carbon_ui/carbon_parts.dart`) holds the same
answers with a live specimen of each, and `RawInventory.verify` checks that none is missing; the example's Inventory
page shows them.

## Actions

| Component | Carbon | Notes |
| --- | --- | --- |
| Button (filled/outlined/text/danger) | `CarbonButton` |  |
| Icon button | `CarbonIconButton` |  |
| Floating action button (+extended, menu) | absent | see below |
| Button group / toolbar | `CarbonButtonGroup`, `CarbonButtonGroupItem` |  |
| Toggle button / toggle group | `CarbonSegmentedButton` (`multiSelectionEnabled`) |  |
| Split button | `CarbonSplitButton`, `CarbonSplitAction` |  |
| Link | `CarbonLink` |  |
| Keyboard key (Kbd) | `CarbonKbd` |  |

## Inputs

| Component | Carbon | Notes |
| --- | --- | --- |
| Text field | `CarbonTextField` |  |
| Text area | `CarbonTextField` (`maxLines`) |  |
| Search field / search bar | `CarbonSearchField` |  |
| Password field (reveal) | `CarbonPasswordField` |  |
| Input group (prefix/suffix add-ons) | `CarbonInputGroup` |  |
| OTP / PIN code | `CarbonOtpField` |  |
| Number field / quantity stepper | `CarbonNumberField` |  |
| Select / dropdown | `CarbonSelect`, `CarbonSelectItem` |  |
| Combobox / autocomplete | `CarbonCombobox` |  |
| Multi-select / tag input | `CarbonTagInput` | chosen values as tags |
| Checkbox | `CarbonCheckbox` |  |
| Radio group | `CarbonRadioGroup` |  |
| Switch | `CarbonSwitch` |  |
| Slider | `CarbonSlider` |  |
| Range slider | `CarbonRangeValues`, `CarbonRangeSlider` |  |
| Segmented control | `CarbonSegmentedButton`, `CarbonSegment` |  |
| Chips (filter/choice/input) | `CarbonChip` |  |
| Rating | `CarbonRating` |  |
| File upload / drop zone | `CarbonFileUpload` |  |
| Date picker | `CarbonDatePicker` | the day in the app's locale |
| Date range picker | `CarbonDateRange`, `CarbonDateRangePicker` |  |
| Time picker | `CarbonTime`, `CarbonTimeField` | typed hour and minute segments |
| Inline calendar | `CarbonCalendar` |  |
| Wheel picker | `CarbonWheelPicker`, `CarbonWheelColumn` |  |
| Color picker | `CarbonColorPicker` |  |
| Form + field (label, help, error) | `CarbonField` |  |

## Navigation

| Component | Carbon | Notes |
| --- | --- | --- |
| App bar (incl. large/collapsing) | `CarbonAppBar` |  |
| Bottom navigation bar | `CarbonNavigationBar` |  |
| Navigation rail | `CarbonNavigationRail` |  |
| Navigation drawer / sidebar | `CarbonSideNavigation` | the side column; `CarbonScaffold` shows it from 1024 |
| Tabs | `CarbonTabBar` |  |
| Breadcrumbs | `CarbonBreadcrumb`, `CarbonCrumb` |  |
| Pagination | `CarbonPagination` |  |
| Step progress / wizard | `CarbonStepProgress` |  |
| Page indicator dots | `CarbonPageDots` |  |
| Menubar (desktop) | `CarbonMenuBar`, `CarbonMenuBarMenu`, `CarbonMenuItem` |  |
| Command palette | `CarbonCommandPalette`, `CarbonCommand` |  |
| Adaptive app shell / scaffold | `CarbonScaffold` | the places at a phone's foot, a rail from 600, a side column from 1024 |

## Containers

| Component | Carbon | Notes |
| --- | --- | --- |
| Card | `CarbonCard` |  |
| List row / list tile | `CarbonListTile` |  |
| Grouped / inset list | `CarbonListGroup` |  |
| Section header | `CarbonSectionHeader` |  |
| Accordion / expansion / collapsible | `CarbonDisclosure` |  |
| Table | `CarbonTable`, `CarbonTableColumn` |  |
| Data table (sort, select, paginate) | `CarbonDataTable`, `CarbonTableController`, `CarbonDataColumn` |  |
| Divider / separator | `CarbonDivider` |  |
| Scroll area / scrollbar | `CarbonScrollArea` |  |
| Resizable panels / split view | `CarbonSplitView` | a split view with a keyboard handle |
| Carousel | `CarbonCarousel` | with page dots |
| Reorderable list | `CarbonReorderableList` |  |
| Swipe actions / dismissible | `CarbonSwipeRow`, `CarbonSwipeAction` |  |
| Pull to refresh | `CarbonPullToRefresh` |  |
| Tree view | `CarbonTree`, `CarbonTreeController` |  |
| Timeline | `CarbonTimeline`, `CarbonTimelineEntry` |  |
| Avatar | `CarbonAvatar` |  |
| Avatar group / face pile | `CarbonAvatarGroup` |  |
| Badge (count) | `CarbonBadge` |  |
| Tag / label pill | `CarbonTag` |  |
| Image / media with fallback | `CarbonMedia` | a picture with a drawn fallback |
| Empty state | `CarbonStatusView`, `CarbonStatus.empty` |  |
| Key-value / description list | `CarbonDescriptionList`, `CarbonDescription` |  |

## Overlays

| Component | Carbon | Notes |
| --- | --- | --- |
| Dialog / alert dialog | `CarbonButton`, `showCarbonDialog`, `CarbonDialog` | shown with `showCarbonDialog` |
| Bottom sheet / modal sheet | `CarbonButton`, `showCarbonBottomSheet` | on `RawBottomSheetRoute`, standing on the bottom bar on a phone; the dialog from 1024 |
| Side sheet / drawer overlay | `CarbonButton`, `showCarbonSideSheet` | from the start or end edge |
| Action sheet | `CarbonButton`, `showCarbonActionSheet`, `CarbonSheetAction` |  |
| Popover | `CarbonPopover` |  |
| Hover card | `CarbonHoverCard` |  |
| Tooltip | `CarbonTooltip` |  |
| Menu / context menu | `CarbonMenu`, `CarbonMenuItem` |  |
| Toast / snackbar (stacking) | `CarbonButton`, `showCarbonToast` | a toast in `CarbonHost`'s layer |
| Banner / inline alert | `CarbonBanner` |  |

## Feedback

| Component | Carbon | Notes |
| --- | --- | --- |
| Linear progress | `CarbonProgressBar` |  |
| Circular progress / spinner | `CarbonSpinner` |  |
| Skeleton | `CarbonSkeleton` |  |
| Loading / error / success states | `CarbonStatusView`, `CarbonStatus` |  |
| Meter / gauge | `CarbonMeter` |  |

## Charts

| Component | Carbon | Notes |
| --- | --- | --- |
| Line chart | `CarbonLineChart` |  |
| Bar chart | `CarbonBarChart` |  |
| Area chart | `CarbonAreaChart` |  |
| Donut / pie | `CarbonPieChart`, `CarbonPieSlice` |  |
| Sparkline | `CarbonSparkline` |  |

## Absent

**Floating action button.** Carbon keeps a screen's one main action on the page, as the primary button
(`CarbonButton.primary`) or in the header, as Carbon's own UI shell does; Carbon has no floating action button. An app
that wants one can place a `CarbonButton.primary` or a round `CarbonIconButton` in its own `Stack`; Carbon does not ship one.
