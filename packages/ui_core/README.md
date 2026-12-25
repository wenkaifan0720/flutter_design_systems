# ui_core

Headless widgets plus the shape, colour and motion primitives Flutter design systems share. ui_core handles input,
keyboard navigation, focus, semantics and motion; your builders draw every state in your design system's shapes,
colours and type. It depends on Flutter alone and needs neither Material nor Cupertino.

Design system packages built on it (`comic_ui`, `fluent2_design_ui`, `frosted_ui`, `neumorphism_ui` and others)
re-export it, so an app built on one of them rarely imports ui_core itself. Add it to build a design system of your
own.

## Install

```sh
flutter pub add ui_core
```

```dart
import 'package:ui_core/ui_core.dart';
```

## A first widget

`RawButton` takes the press, the keyboard, focus, hover and what a screen reader hears; its builder draws each
state. Every control in ui_core works this way.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return RawButton(
      onPressed: onPressed,
      semanticLabel: 'Save',
      builder: (context, states, child) {
        final pressed = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Color(pressed ? 0xFF1D4ED8 : 0xFF2563EB),
            borderRadius: BorderRadius.circular(8),
            border: focused
                ? Border.all(color: const Color(0xFF0F172A), width: 2)
                : null,
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text('Save', style: TextStyle(color: Color(0xFFFFFFFF))),
          ),
        );
      },
    );
  }
}
```

Host the app in Flutter's `WidgetsApp` with `RawWidgetsLocalizations.delegates`, which give ui_core's own text and
Flutter's widgets' words in 30 languages. [Start an app](doc/app_setup.md) builds a whole app from an empty project.

## The behaviours

| Behaviour | Class | Flutter's nearest |
|---|---|---|
| Anchored overlay (popover, menu surface) | `RawPopover` | `RawMenuAnchor` |
| A list or a route opened from inside a popover, which leaves it open | `RawPopoverTapRegion`, `RawPopover.stayOpenWhile` | `TapRegion` |
| Calendar | `RawCalendarDatePicker`, `RawCalendarController` | `CalendarDatePicker` |
| Carousel | `RawCarousel`, `RawCarouselController` | `CarouselView`, `CarouselController` |
| Chat message (runs of one sender, its status in words, a retry) | `RawChatMessage` | (none) |
| Colour picker | `RawColorPicker`, `RawColorArea`, `RawColorSlider` | |
| Combobox | `RawCombobox` | `RawAutocomplete` |
| Select (one of fixed options, in a popover, a sheet or a wheel) | `RawSelect`, `RawSelectPresentation`, `RawSelectOpenPlace` | `DropdownMenu`, `DropdownButton` |
| Command palette | `RawCommandPalette`, `showRawCommandPalette` | |
| Data table | `RawDataTable`, `RawDataTableController` | `DataTable` |
| Disclosure and accordion | `RawDisclosure`, `RawAccordion` | `ExpansionTile`, `ExpansionPanelList` |
| Checkbox group (a fieldset's checkboxes, a parent that checks them all) | `RawCheckboxGroup` | (none) |
| Form field | `RawInputDecorator`, `RawForm`, `RawFormField` | `InputDecorator`, `Form` |
| Text field | `RawTextField`, `RawTextFormField`, `RawTextFieldHint` | `TextField`, `TextFormField` |
| A text field's selection handles, menu and magnifier | `RawTextSelectionControls`, `RawTextSelectionMenu`, `RawTextSelectionMenuBar`, `RawTextMagnifier` | `TextSelectionControls`, `AdaptiveTextSelectionToolbar`, `TextMagnifier` |
| Input group | `RawInputGroup` | |
| Menu bar | `RawMenuBar` | `MenuBar` |
| One-time code | `RawOtpField` | |
| Pagination (page keys, the ways back and on, gaps) | `RawPagination`, `RawPageWindow` | (none) |
| Password reveal | `RawPasswordReveal` | |
| Progress and meter | `RawProgress`, `RawMeter` | `LinearProgressIndicator`, `CircularProgressIndicator` |
| Gauge (a meter on an arc, its angles and ticks) | `RawGauge` | (none) |
| Stat (a figure, its move in words, good or bad news; its units and footnote, a row lined up on the figures) | `RawStat`, `RawStatValue` | (none) |
| Pull to refresh | `RawRefreshIndicator` | `RefreshIndicator` |
| Range slider | `RawRangeSlider` | `RangeSlider` |
| Slider | `RawSlider`, `RawSliderInteraction` | `Slider`, `SliderInteraction` |
| Ruler and dial pickers (a value on a scrolling scale or round an arc, a slider's keys) | `RawRulerPicker`, `RawDialPicker` | (none) |
| Reorderable list | `RawReorderableList` | `ReorderableListView` |
| A list's row that presses, with a control of its own at its end | `RawListRow` | `ListTile` |
| A row's words with a value or a control at their end, or under them where it has no room | `RawBesideOrUnder` | `OverflowBar` |
| A label's letters drawn whole where it ends in an ellipsis | `RawWholeLetters` | `Text` |
| Scroll area | `RawScrollArea` | `RawScrollbar` |
| Side sheet | `RawSideSheetRoute` | |
| Split button | `RawSplitButton` | |
| Split view | `RawSplitView` | |
| Swipe actions | `RawSwipeActions`; `RawSwipeActionsSemantics` inside a row's own semantics node | `Dismissible` |
| Tag input | `RawTagInput` | `InputChip` |
| Toasts | `RawToaster` | `ScaffoldMessenger` |
| A bar toasts keep clear of | `RawToasterKeepClear` | `Scaffold.bottomNavigationBar` |
| Toggle group | `RawSegmentedButton` | `SegmentedButton` |
| Toolbar (one tab stop, the arrows between its controls, a "More" for what does not fit, by rank or from the end) | `RawToolbar`, `RawToolbarOverflow` | (none) |
| Radio group | `RawRadioGroupTraversal`, inside Flutter's `RadioGroup`, round its `RawRadio`s | `RadioGroup` |
| Tree | `RawTree`, `RawTreeController` | `TreeSliver` |
| Haptics | `RawHaptics`, `RawHapticsScope` | `HapticFeedback` |
| A theme whose parts measure their words again when a font arrives (on the web, after the first frame) | `RawRebuildWhenSystemFontsChangeMixin` | `RelayoutWhenSystemFontsChangeMixin` |
| The platform the parts behave as (a preview's, a test's) | `RawPlatformScope` | `ThemeData.platform` |
| A status-bar tap scrolls the screen to its top (iOS, macOS) | `RawStatusBarScrollToTop` | `Scaffold`'s |
| Overlay padding (a design system's chrome a surface keeps clear of) | `RawPopoverPadding` | `MediaQuery.padding` |
| An overlay that asks before it opens or closes (`onOpenChangeRequested`) | `RawOpenChangeRequest`, `RawOpenChangeReason` | `PopScope` |
| Context menu | `RawContextMenu` | `ContextMenuController` |
| Tooltip | `RawTooltipFocusTrigger` and `RawTooltipPlacement`, round Flutter's `RawTooltip`, in a `MergeSemantics` | `Tooltip` |
| Shortcut label (a menu row's keys) | `rawShortcutLabel`, `rawShortcutKeys` | `MenuItemButton`'s |
| Bottom sheet | `RawBottomSheetRoute`, `RawBottomSheetController`, `RawBottomSheetDragHandle` | `ModalBottomSheetRoute`, `DraggableScrollableSheet` |
| Full-screen sheet | `RawSheetRoute` | `PageRoute` |
| Dialog and alert | `RawModalDialogRoute`, `RawAlertDialog` | `DialogRoute`, `AlertDialog` |
| Swipe actions, from outside | `RawSwipeActionsController` | |
| Tabs | `RawTabController`, `RawTabBar`, `RawTabBarView`; `RawTabGroup<T>`, `RawTabGroupTab<T>` round tabs the caller lays out | `TabController`, `TabBar`, `TabBarView` |
| A group's arrows (one tab stop) | `RawRovingFocusGroup`, `RawRovingFocusItem`, `RawRovingFocusIntent` | `RadioGroup`'s, `TabBar`'s |
| Adaptive shell (a bar, a rail, a sidebar or a header) | `RawAdaptiveShell`, `RawWindowSizeClass`, `RawNavigationMode` | `NavigationBar`, `NavigationRail`, `NavigationDrawer` |
| List and detail | `RawListDetail` | |
| Wheel picker | `RawPicker`, `RawPickerColumn` | `CupertinoPicker` |
| Dialog and sheet actions | `RawActionBar` | `OverflowBar` |
| Date and time fields | `RawDateField`, `RawTimeField`, `RawTimeOfDay` | `InputDatePickerFormField`, `TimeOfDay` |
| Date-time picker (a day and a time, one commit) and field | `RawDateTimePicker`, `RawDateTimeField` | (none) |
| Tour (a spotlight and a card per step over a screen; focus, Escape, step n of m) | `RawTour`, `RawTourStep`, `RawTourBarrier` | (none) |
| Number field | `RawNumberField` | `TextField` with `keyboardType: number` |
| Rating | `RawRating` | (none) |
| Charts (picked by pointer and keys, across or down as bars in rows; `RawChartInteraction` leaves a card's taps to the card) | `RawChart`, `RawPieChart`, `RawChartTable`, `RawChartBounds`; `RawLinearScale`, `RawTimeScale`, `RawBandScale` | (none) |
| Heatmap (a grid of values as colour, picked by pointer and keys) | `RawHeatmap` | (none) |
| Chips and tags under the minimum tap target | `RawChipGroup` | `Wrap` |
| A palette's colours (readable tones, a filled control's colour and foreground, tinted backgrounds) | `RawPalette`, `RawAccentRule`, `RawNeutralTones`, `RawHct` | `ColorScheme.fromSeed` |
| A design system's named palettes, for an app's palette picker | `RawNamedPalette` | (none) |

They are built from `RawButton` (a press, focus, hover and semantics on any widget) and `RawValueHandle` (a value
dragged or stepped with the keyboard). Each class's documentation has an example.

## Guides

- [Start an app](doc/app_setup.md): `WidgetsApp`, localizations, a theme and a first screen, and the conventions
  every widget follows.
- [Styles and themes](doc/styles.md): `RawStyle`, a part's style beside `ButtonStyle`, and a design system's theme.
- [Motion and haptics](doc/motion.md): `RawMotion` tokens, Reduce Motion, page transitions and haptics.
- [Shapes and corners](doc/shapes.md): `RawShapeScheme`, corner styles and a part's own corners.
- [Colour and palettes](doc/colour.md): `RawPalette`, readable tones and named palettes.
- [Forms and fields](doc/forms.md): one column of fields, labels, errors and sliders.
- [App shell](doc/shell.md): `RawAdaptiveShell`, from a phone's bar to a desktop's sidebar.
- [Overlays and routes](doc/overlays.md): popovers, menus, dialogs, sheets and toasts.
- [Localization](doc/localization.md): ui_core's own text and a design system's.
- [Accessibility and tap targets](doc/accessibility.md): focus, semantics, tap targets and density.
- [Testing a design system](doc/testing.md): ui_core_test's checks and lining controls up.
- [Recipes](doc/recipes.md): thirteen controls most designs need, built from ui_core's parts.
- [Migrating](doc/migrating.md) between versions, and the [release policy](doc/release_policy.md).

The API reference on pub.dev groups every class by the same topics.

## Example

The [example](example) is a small app built on ui_core alone: a report form with toasts and a menu, the routes (an
alert, a bottom sheet, tabs, swipe rows, an adaptive shell), value fields and charts, and a print proof, each with
the tests that check it.

## Related

- [ui_core_test](https://pub.dev/packages/ui_core_test): checks a rendered screen for what is wrong in any design
  (roles and names, tap targets, contrast, clipped text, labels off centre).
- [The component docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/) show each behaviour drawn by
  the design systems built on ui_core.
- To build your own design system with an AI coding agent, give it the
  [ui_core_design_system skill](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/skills/ui_core_design_system).

## Requirements

ui_core needs Flutter 3.47 or later (Dart 3.13) and follows semantic versioning; the
[release policy](doc/release_policy.md) says what each kind of release may change.
