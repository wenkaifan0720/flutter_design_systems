# ui_core

Headless controls for Flutter design systems. The package handles input, keyboard navigation, focus and accessibility.
Your widget builders draw each state using your design system's shapes, colours and typography.

The look packages built on it (`comic_ui`, `fluent2_design_ui`, `frosted_ui`, `neumorphism_ui` and the rest) re-export
it, so an app that uses a look rarely imports it directly. Add it to build a look of your own:

```yaml
dependencies:
  ui_core: ^3.0.0
```

```dart
import 'package:ui_core/ui_core.dart';
```

The [component docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/) show each behaviour drawn by the
looks built on it; the API reference is on pub.dev, with [recipes](https://pub.dev/documentation/ui_core/latest/topics/Recipes-topic.html) for the controls most designs need.
To build a design of your own with an AI coding agent, see [the skill](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/skills/ui_core_design_system) under Recipes.

## Start a new app

An app with a design of its own needs neither Material nor Cupertino. Start from an empty project and add ui_core
and Flutter's localizations:

```sh
flutter create --empty notes
cd notes
flutter pub add ui_core
flutter pub add flutter_localizations --sdk=flutter
```

Then take Material out:

- In `pubspec.yaml`, delete `uses-material-design: true` under `flutter:`. It bundles the Material Icons font, which
  a design of its own never draws.
- `lib/main.dart` starts as a `MaterialApp`. Host the app in Flutter's `WidgetsApp` instead, the host Material and
  Cupertino build theirs on. `RawWidgetsLocalizations.delegate` gives it the words ui_core says itself, in 30
  languages, and `GlobalWidgetsLocalizations.delegate` each language's reading direction; `pageRouteBuilder` gives
  every page pushed by name the design's transition.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ui_core/ui_core.dart';

import 'first_screen.dart';

void main() => runApp(const NotesApp());

/// The app: Flutter's WidgetsApp under the design's theme, no Material.
class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return NotesTheme(
      data: const NotesThemeData(),
      child: WidgetsApp(
        color: const Color(0xFF2563EB),
        textStyle: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
        // The words ui_core says itself (Close, Today, "Slide 2 of 5") in 30
        // languages, and each language's reading direction.
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        // Every page the app pushes by name plays the design's transition.
        pageRouteBuilder: <T>(settings, builder) => RawPageRoute<T>(
          settings: settings,
          transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
          builder: builder,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
```

## Your first screen

The design's values live in a theme of its own: a class of its colours (later its type, shapes and motion), put over
the app by an `InheritedWidget`, as Material's `Theme` is. Each part is a ui_core widget whose builder paints it
from that theme. `NotesButton` is `RawButton` with a face of its own: `RawButton` keeps the press, the keys, focus,
hover and what a screen reader hears, `RawTapTargetPadding` gives it the tap target the platform's input needs, and
`RawControlBox` the face's own height. `RawPageRoute` opens the next page with the design's transition, iOS's swipe
back round it on iOS and a fade under Reduce Motion. The app above imports this file as `first_screen.dart`.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

@immutable
class NotesThemeData {
  const NotesThemeData({
    this.accent = const Color(0xFF2563EB),
    this.accentPressed = const Color(0xFF1D4ED8),
    this.onAccent = const Color(0xFFFFFFFF),
    this.page = const Color(0xFFF8FAFC),
    this.ink = const Color(0xFF0F172A),
    this.muted = const Color(0xFFCBD5E1),
  });

  final Color accent;
  final Color accentPressed;
  final Color onAccent;
  final Color page;
  final Color ink;
  final Color muted;
}

/// Puts [data] over its subtree, as Material's Theme does.
class NotesTheme extends InheritedWidget {
  const NotesTheme({super.key, required this.data, required super.child});

  final NotesThemeData data;

  static NotesThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NotesTheme>()?.data ??
      const NotesThemeData();

  @override
  bool updateShouldNotify(NotesTheme oldWidget) => data != oldWidget.data;
}

/// The design's button. RawButton keeps the press, the keys, focus, hover
/// and what a screen reader hears; its builder paints each set of states.
class NotesButton extends StatelessWidget {
  const NotesButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = NotesTheme.of(context);
    // At least the tap target the platform's input needs (40 for a finger,
    // 24 for a pointer), the face centred in it.
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        builder: (context, states, child) {
          final pressed = states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          final disabled = states.contains(WidgetState.disabled);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: disabled
                  ? theme.muted
                  : pressed
                  ? theme.accentPressed
                  : theme.accent,
              borderRadius: BorderRadius.circular(8),
              border: focused ? Border.all(color: theme.ink, width: 2) : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              // The face's own height: 40 under a finger or a pointer.
              child: RawControlBox(
                minHeight: 40,
                child: Text(label, style: TextStyle(color: theme.onAccent)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The first screen: the design's page and a button that opens a note.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: NotesTheme.of(context).page,
      child: Center(
        child: NotesButton(
          label: 'Open note',
          onPressed: () => Navigator.of(context).push(
            RawPageRoute<void>(
              transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
              builder: (context) => const NoteScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page the button opens.
class NoteScreen extends StatelessWidget {
  const NoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = NotesTheme.of(context);
    return ColoredBox(
      color: theme.page,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Text('A note', style: TextStyle(fontSize: 24, color: theme.ink)),
              NotesButton(
                label: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## Recipes

The [recipes](https://pub.dev/documentation/ui_core/latest/topics/Recipes-topic.html) build thirteen controls most designs need from ui_core's parts: a text field, a date field,
a switch row, a slider, a progress bar, a segmented choice, a list row, pagination, a dialog, an app shell, a select,
a disclosure and a sheet that keeps a draft. Each names its parts and says which
of them paints, which takes taps, which sets the mouse cursor and which carries what a screen reader hears.

To build your own design on ui_core with an AI coding agent, give it the
[ui_core_design_system skill](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/skills/ui_core_design_system). It is for an app's own design, neither Material nor Cupertino: it writes
the design's laws and theme, builds each part the screens need on ui_core in every state, and reviews the result
with ui_core_test.

## Build a look of your own

[Ink proof](example/lib/ink_proof.dart) is a small print studio screen. Turn the strip of printed dots to choose an
ink coverage, change the paper stock, then reset the proof. From `packages/ui_core` in the package repository:

```sh
cd example
flutter pub get
flutter run -d chrome -t lib/ink_proof.dart
```

The proof uses `RawPicker` for dragging, arrow keys, accessibility adjustments and reduced-motion scrolling.
Its item builder paints the tints and its column builder marks the focused row. `RawInputDecorator` labels the paper
selector, and `RawSegmentedButton` keeps each paper choice individually operable. The reset button draws the states
from `RawButton` and reserves a 48-pixel target.

The app supplies its own English and Arabic copy and its light and dark colours. Registering the widgets and
design localization delegates supplies reading direction and localized percentages. Try the screen with your
device set to Arabic or dark appearance.

Run `flutter test test/ink_proof_test.dart` in the example. To check a widget of your own, copy
[the two test helpers](example/test/support) into your app's test directory and adapt the
[`behaviourContract` in the proof's test](example/test/ink_proof_test.dart). Give it your finished widget, its
accessible name, expected actions and keyboard steps. The same test file shows how to operate a compound field
through its accessibility nodes and change appearance with Arabic text at twice its usual size.

## The behaviours

| Behaviour | Class | Flutter's nearest |
|---|---|---|
| Anchored overlay (popover, menu surface) | `RawPopover` | `RawMenuAnchor` |
| Calendar | `RawCalendarDatePicker`, `RawCalendarController` | `CalendarDatePicker` |
| Carousel | `RawCarousel`, `RawCarouselController` | `CarouselView`, `CarouselController` |
| Colour picker | `RawColorPicker`, `RawColorArea`, `RawColorSlider` | |
| Combobox | `RawCombobox` | `RawAutocomplete` |
| Select (one of fixed options, in a popover, a sheet or a wheel) | `RawSelect`, `RawSelectPresentation`, `RawSelectOpenPlace` | `DropdownMenu`, `DropdownButton` |
| Command palette | `RawCommandPalette`, `showRawCommandPalette` | |
| Data table | `RawDataTable`, `RawDataTableController` | `DataTable` |
| Disclosure and accordion | `RawDisclosure`, `RawAccordion` | `ExpansionTile`, `ExpansionPanelList` |
| Form field | `RawInputDecorator`, `RawForm`, `RawFormField` | `InputDecorator`, `Form` |
| Input group | `RawInputGroup` | |
| Menu bar | `RawMenuBar` | `MenuBar` |
| One-time code | `RawOtpField` | |
| Pagination (page keys, the ways back and on, gaps) | `RawPagination`, `RawPageWindow` | (none) |
| Password reveal | `RawPasswordReveal` | |
| Progress and meter | `RawProgress`, `RawMeter` | `LinearProgressIndicator`, `CircularProgressIndicator` |
| Pull to refresh | `RawRefreshIndicator` | `RefreshIndicator` |
| Range slider | `RawRangeSlider` | `RangeSlider` |
| Slider | `RawSlider`, `RawSliderInteraction` | `Slider`, `SliderInteraction` |
| Reorderable list | `RawReorderableList` | `ReorderableListView` |
| Scroll area | `RawScrollArea` | `RawScrollbar` |
| Side sheet | `RawSideSheetRoute` | |
| Split button | `RawSplitButton` | |
| Split view | `RawSplitView` | |
| Swipe actions | `RawSwipeActions`; `RawSwipeActionsSemantics` inside a row's own semantics node | `Dismissible` |
| Tag input | `RawTagInput` | `InputChip` |
| Toasts | `RawToaster` | `ScaffoldMessenger` |
| A bar toasts keep clear of | `RawToasterKeepClear` | `Scaffold.bottomNavigationBar` |
| Toggle group | `RawSegmentedButton` | `SegmentedButton` |
| Radio group | `RawRadioGroupTraversal`, inside Flutter's `RadioGroup`, round its `RawRadio`s | `RadioGroup` |
| Tree | `RawTree`, `RawTreeController` | `TreeSliver` |
| Haptics | `RawHaptics`, `RawHapticsScope` | `HapticFeedback` |
| Overlay padding (a look's chrome a surface keeps clear of) | `RawPopoverPadding` | `MediaQuery.padding` |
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
| Number field | `RawNumberField` | `TextField` with `keyboardType: number` |
| Rating | `RawRating` | (none) |
| Charts | `RawChart`, `RawPieChart`, `RawChartTable`; `RawLinearScale`, `RawTimeScale`, `RawBandScale` | (none) |
| Chips and tags under the touch floor | `RawChipGroup` | `Wrap` |
| A look's named palettes, for an app's palette picker | `RawNamedPalette` | (none) |
| A palette's colours (readable tones, a filled control's colour and ink, tinted grounds) | `RawPalette`, `RawAccentRule`, `RawNeutralTones`, `RawHct` | `ColorScheme.fromSeed` |

They are built from `RawButton` (a press, focus, hover and semantics on any widget) and `RawValueHandle`
(a value dragged or stepped with the keys). Each class's documentation has an example.

A press on a handle, or on a look's track that drags it, takes the focus without showing it, so the arrows after it
move that slider, as a browser's range input does; a press on `RawRangeSlider`'s track focuses the thumb it moves, and one anywhere on `RawSlider` focuses it.

A slider's value reaches a screen reader as a whole percentage of its range ("23%" for 12 of 52), as Material's
`Slider` says it. Where the number means something of its own, pass `semanticFormatterCallback` (on
`RawSlider`, `RawValueHandle` and `RawRangeSlider`, as on Material's `Slider`): `(value) => '${value.round()} books'` says
"12 books", and the values Increase and Decrease would reach in the same words. A look's slider passes it through.

## A look's app shell

A look offers one app shell, on `RawAdaptiveShell.branches`, and paints all of its navigation through it at every
width: a bar along the bottom of a phone, a rail or a sidebar at the start of a wider window, or a header across the
top. The shell gives the destinations their keys (one tab stop, the arrows along them, F6 to the page), their
meaning to a screen reader (tabs in a tab bar, or the navigation menu) and their place; the look paints each
destination and lays them out. A phone bar built outside the shell loses all three. Each destination keeps its own
stack of pages; a page pushed on one keeps the rail, sidebar or header beside it while the bar steps away
(`hideBarOnPush`, or keep the bar under it as Cupertino's tab scaffold does), and back pops it. Only a page route
counts: a popup over the page (a menu, a select's list, a date picker, a dialog, a sheet) leaves the bar and the
page's footer where they are. Toasts keep clear of the bar, and centre on the page beside a rail or a sidebar.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkAppShell extends StatefulWidget {
  const InkAppShell({
    super.key,
    required this.destinations,
    required this.branches,
  });

  final List<RawNavigationDestination> destinations;

  /// Each destination's first page.
  final List<WidgetBuilder> branches;

  @override
  State<InkAppShell> createState() => _InkAppShellState();
}

class _InkAppShellState extends State<InkAppShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return RawAdaptiveShell.branches(
      destinations: widget.destinations,
      branches: widget.branches,
      selectedIndex: _selected,
      onDestinationSelected: (index) => setState(() => _selected = index),
      // A bar under 600, a rail to 1024, a sidebar from there.
      modeForWidth: (width) =>
          RawNavigationMode.fromWidth(width, sidebar: 1024),
      destinationBuilder: (context, destination, details) {
        final selected = details.states.contains(WidgetState.selected);
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            destination.label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF334155),
            ),
          ),
        );
      },
      navigationBuilder: (context, details) => switch (details.mode) {
        RawNavigationMode.bar || RawNavigationMode.top => SafeArea(
          child: Row(
            children: [
              for (final destination in details.destinations)
                Expanded(child: destination),
            ],
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.sidebar => SizedBox(
          width: details.mode == RawNavigationMode.rail ? 80 : 240,
          child: SafeArea(child: Column(children: details.destinations)),
        ),
      },
    );
  }
}
```

A destination carries its glyph as a widget, as Material's `NavigationDestination` does, and the shell never draws
it: the look's `destinationBuilder` does, in an `IconTheme` of its own. An `Icon` from a font, a picture and a pen of
the look's fit alike. A look draws its glyphs by role through `RawGlyphs`: the roles parts share (`RawGlyph.search`)
and roles of its own (`RawGlyph('ink.notes')`), each in the `IconTheme`'s size and colour, so an app swaps a few with
`merge`. `RawNavigationDestination.data` carries anything else a destination needs (a badge's count).

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's glyphs, drawn with a pen: Ink ships no icon font. [notes] is a role
/// of Ink's own; the lens answers the shared [RawGlyph.search], so a part
/// that asks Ink's glyphs for search draws it too.
abstract final class InkGlyphs {
  static const notes = RawGlyph('ink.notes');

  static const glyphs = RawGlyphs({notes: _notes, RawGlyph.search: _lens});

  static Widget _notes(BuildContext context) => const InkPen(InkStroke.lines);
  static Widget _lens(BuildContext context) => const InkPen(InkStroke.lens);
}

const inkDestinations = [
  RawNavigationDestination(label: 'Notes', icon: InkGlyph(InkGlyphs.notes)),
  RawNavigationDestination(label: 'Search', icon: InkGlyph(RawGlyph.search)),
];

/// One of Ink's glyphs, by role, in the [IconTheme]'s size and colour.
class InkGlyph extends StatelessWidget {
  const InkGlyph(this.glyph, {super.key});

  final RawGlyph glyph;

  @override
  Widget build(BuildContext context) => InkGlyphs.glyphs.build(context, glyph);
}

/// What Ink's pen draws.
enum InkStroke { lines, lens }

/// A pen drawing in the [IconTheme]'s size and colour.
class InkPen extends StatelessWidget {
  const InkPen(this.stroke, {super.key});

  final InkStroke stroke;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final side = icon.size ?? 24;
    return CustomPaint(
      size: Size.square(side),
      painter: _PenPainter(
        stroke,
        icon.color ?? const Color(0xFF000000),
        side / 24,
      ),
    );
  }
}

class _PenPainter extends CustomPainter {
  _PenPainter(this.stroke, this.color, this.scale);

  final InkStroke stroke;
  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(scale);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    switch (stroke) {
      case InkStroke.lines: // Three ruled lines.
        for (final y in [7.0, 12.0, 17.0]) {
          canvas.drawLine(Offset(5, y), Offset(19, y), pen);
        }
      case InkStroke.lens: // A lens and its handle.
        canvas
          ..drawCircle(const Offset(10, 10), 5, pen)
          ..drawLine(const Offset(14, 14), const Offset(19, 19), pen);
    }
  }

  @override
  bool shouldRepaint(_PenPainter oldDelegate) =>
      oldDelegate.stroke != stroke ||
      oldDelegate.color != color ||
      oldDelegate.scale != scale;
}
```

A page pushes onto its own destination's stack with `Navigator.of(context).push`; a page pushed on the app's root
navigator (`Navigator.of(context, rootNavigator: true)`) covers the whole shell, as a full-screen editor does.

A change of destination switches at once, as Material's `NavigationBar` over an `IndexedStack` does. A look whose
design moves between destinations gives `transitionBuilder` (and `transitionDuration`): it gets each branch's coming
in (`animation`) and going out (`secondaryAnimation`), as a page route's transition does. Both branches are painted
only while it runs, the one going out taking no pointer, focus or screen reader, and reduced motion switches at once.

Toasts come from one `RawToaster` above the app's navigator (in `WidgetsApp.builder`, `MaterialApp.builder`, or the
look's host there), raised with `RawToaster.of(context).show(RawToast(...))` (or the look's `show…Toast`) from
anywhere under it, a destination's page included. Being above every destination's navigator, a toast raised on one
destination stays through a switch to another. The shell keeps its bar, header and rail clear of toasts; a look's
screen keeps its footer clear; an app's own footer wraps it, with its padding, in `RawToasterKeepClear`, and a key
floating on the page's padding takes `edge: RawKeepClearEdge.bottom`. A toast raised into a navigator's overlay
instead lives and dies with that navigator: it goes when its destination is switched away, and it does not know the
bars. While a modal route stands over the page (a dialog, a sheet, a menu that blocks: a route that is not opaque, on
the app's navigator or a destination's), the toasts step aside: they fade out, take no tap, focus or screen reader,
and their time waits, so the modal's question is the only one asked. They come back with the time they had left when
it closes, and one raised meanwhile waits for it; an Undo keeps its action however long the modal stays. A popover
that does not block, and a page pushed over the page, leave them as they are.

A sheet opened over the shell stands on the shell's bar only. A bottom sheet on the root navigator
(`RawBottomSheetRoute`) ends at the top of the bar and covers a page's footer, one kept clear for toasts on the bar
or one at the screen's foot on a pushed page with the bar gone; a side sheet (`RawSideSheetRoute`) runs down to it;
the bar keeps the bottom inset under them, and their barrier covers it, so a tap on the bar closes the sheet. A
keyboard taller than the bar lifts a bottom sheet over it; a key floating with `edge: RawKeepClearEdge.bottom` does
not. A sheet on a destination's own navigator stands above the bar already. A full-screen sheet (`RawSheetRoute`)
and a dialog cover the bar.

## Flutter's conventions

The behaviours take what Flutter's own widgets take, under Flutter's names:
- A controller (`TextEditingController`, `ScrollController`, `MenuController`, or one of this package's
  `ChangeNotifier`s) and a `FocusNode` are optional where a behaviour can keep its own: without one it makes its
  own and disposes it, and it never disposes one it was given. A behaviour whose controller holds its model (a
  calendar's dates, a table's rows, a tree's nodes, a colour shared by an area and its sliders) or shares it with
  your scroll view takes it as required, as `TabBarView` needs one when no `DefaultTabController` is above it.
- A single tab stop takes `focusNode` and `autofocus`. A behaviour of many stops (a toggle group, a menubar, a
  table, a tree) keeps one node per item, as `SegmentedButton` and `MenuBar` do.
- A value comes with `onChanged`, and a null `onPressed` or `onChanged` disables, with no second switch, as
  `Slider`'s does: a value control (`RawDateField`, `RawNumberField`, `RawSlider`, `RawRangeSlider`, `RawSegmentedButton`
  and the others) requires it, null included. Where a controller holds the value (`RawTabGroup`, `RawSplitView`,
  `RawOtpField`, `RawCalendarDatePicker`) it is optional, a listener beside the controller's. `RawTagInput` has no
  disabled state, so its `onChanged` is never null. Two keep a switch of their own, as `ListTile` and `TextField`
  do: `RawButton.enabled` (a busy button keeps its focus and reads as enabled while it ignores presses, so it is a
  `bool?` whose null follows `onPressed`) and `RawCommand.enabled` (a palette given `onSelected` runs commands that
  carry no `onPressed` of their own).
- An event is named as it has happened, as Flutter names them: `onChanged`, `onSubmitted` (`RawForm`,
  `RawOtpField`), `onFocusChange` (`RawFocusShown`, torn off for a `Focus`).
- A behaviour is named `Raw*` for what it does, never for a Flutter bug it works round: `RawRadioGroupTraversal` and
  `RawTooltipFocusTrigger` stay when Flutter's floor has the fixes, and their bodies defer to Flutter's. A render
  object keeps Flutter's family name (`RenderCapCenter`, `RenderTapTargetPadding`), as do
  `SwipeBackPageTransitionsBuilder` and `DefaultRawWidgetsLocalizations`.
- A builder that may need more facts later takes a details object (`RawTabDetails`, `RawSplitButtonDetails`,
  `RawScrollbarThumbDetails`) or the part's `WidgetState`s (`RawScrollAreaFrameBuilder`), so a new fact is a new
  field or state, not a new argument. A builder whose arguments are the whole of what it paints (an option and its
  states, a divider's axis) keeps them.
- What a builder paints (a split button's label and its actions, a menu entry, a command, a toast, a table's column,
  a shell's tab) carries its words as a `String`, which type-ahead, search and a screen reader read, and may carry a
  widget to paint in their place (`labelWidget`, `leading`, a toast's `messageWidget`), as Flutter's
  `DropdownMenuEntry` pairs `label` with `labelWidget`. A glyph is a widget (`RawTab.icon`,
  `RawNavigationDestination.icon`).

## Accessibility

Controls expose their label, value, role and available actions to assistive technology. Keyboard navigation follows the reading direction. Use a builder’s `WidgetState` values to show focus, press, selection and disabled states. Motion follows the platform’s reduced-motion preference.

A part shows its focus as a browser's `:focus-visible` decides: after a key, not after a press or a click, until the next key. A look's own pressable on a bare `FocusableActionDetector` shows it the same way through `RawFocusShown`, given the detector's `onFocusChange`; Flutter's highlight mode alone, which a mouse leaves traditional, keeps a ring on a row a click focused, and the detector's `onShowFocusHighlight` never comes on a touch platform once a mouse has connected before any input (Flutter reads the mode as the detector is built).

## Motion

A motion token is a `RawMotion`: a spring (`RawMotion.spring`, a damping ratio and a stiffness, run through
`rawSpring` and `springTo`), a duration on a curve (`RawMotion.timed`, as Flutter's `AnimationStyle` holds one;
`RawMotion.fromAnimationStyle` takes Flutter's own), or `RawMotion.none`. A look keeps its tokens on its theme, a
part takes its own through `RawStyle.motion`, and `RawMotion.drive` runs one on a controller. A part that animates by
time (an `AnimatedContainer`, an `AnimatedOpacity`) takes `RawMotion.durationOf(token, mode: mode)` and
`RawMotion.curveOf(token, mode: mode)`: a timed token's own, or a spring's settling time and its own path, so it moves
as `drive` would. `RawCarousel.motion` (a turn) and `RawAdaptiveShell.branches`' `transitionMotion` (a change of
destination) take one too. The other durations are timings, not motion (a tooltip's open delay, a carousel's autoplay
interval, a field's debounce).

How much moves is a `RawMotionMode`: `full`, `reduced` or `off`. An app asks for one below a `RawMotionScope`
(`off` for a test's screenshots, a kiosk or its own setting); the reader's Reduce Motion still holds, and
`RawMotionScope.of(context)` gives the stricter of the two. Under `reduced`, `RawMotionPolicy.of(context)`
critically damps every spatial spring (one that moves, resizes or reshapes something) at its own stiffness, so nothing
overshoots or bounces; a timed token keeps its time on a curve that does not overshoot; and every effects motion
(opacity, colour) becomes a short fade, critically damped at a stiffness of at least 3800
(`RawMotionPolicy.reducedEffectsStiffness`), settled within 150 ms. Neither is cut to an instant change, which reads
as a flash. Under `off`, every part lands at its end at once.

Whether motion is reduced (by the reader or by an app's scope) is one read, `rawReduceMotionOf(context)`, and every
part of ui_core reads it. The platforms ask differently:

| Platform | The setting | What Flutter sets |
| --- | --- | --- |
| Android | Remove animations | `MediaQuery.disableAnimationsOf` |
| Web | `prefers-reduced-motion` | both |
| iOS | Reduce Motion | only dart:ui's `AccessibilityFeatures.reduceMotion`, which MediaQuery does not carry |

So `MediaQuery.disableAnimationsOf(context)` alone misses an iPhone with Reduce Motion on; read
`rawReduceMotionOf(context)` (or `RawMotionPolicy.of(context)`) instead. A widget that read it builds again
when either setting changes. iOS's change comes as a build, not as `didChangeDependencies`, so read it in `build`
or as you act, not once in `didChangeDependencies`.

### A look's page transitions

An app on a `WidgetsApp` host, as "Start a new app" builds it, pushes `RawPage` (`RawPageRoute` for
`Navigator.push`) with the look's builder, as the end of this section shows. An app hosted in a `MaterialApp` pushes
Flutter's `MaterialPageRoute`, which plays the push its Material theme names and never reads a theme a look builds for
itself: on a Mac it plays the Cupertino slide. So a look exposes its push as a map of widgets-level
`PageTransitionsBuilder`s, which a `RawPage` takes one of and a Material theme's `PageTransitionsTheme` takes whole:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class ComicPageTransitionsBuilder extends PageTransitionsBuilder {
  const ComicPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

const Map<TargetPlatform, PageTransitionsBuilder> comicPageTransitions = {
  TargetPlatform.android: ComicPageTransitionsBuilder(),
  // iOS's swipe back from the screen's edge, round the look's push.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    ComicPageTransitionsBuilder(),
  ),
  TargetPlatform.macOS: ComicPageTransitionsBuilder(),
  // ...
};
```

On iOS a page pops with a swipe from the screen's leading edge, and the swipe lives in Cupertino's page transition,
which a look's own push replaces. `SwipeBackPageTransitionsBuilder` keeps it round any builder: while a finger
drives the swipe, the page follows it and the page under it shows, as on every iOS screen; otherwise the look's push
and pop play. `rawSwipeBack(map)` wraps a map's iOS entry the same way, for a map built at run time.

In an app hosted in a `MaterialApp`, the map goes in the app's `ThemeData`:

```dart
import 'package:material_ui/material_ui.dart';

import 'comic_page_transitions.dart';

Widget comicApp({required Widget home}) => MaterialApp(
  theme: ThemeData(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: comicPageTransitions,
    ),
  ),
  home: home,
);
```

`example/test/page_transitions_test.dart` holds it: under that theme, Flutter's `MaterialPageRoute` plays the look's
push on every platform, and without it a Mac's plays the Cupertino slide; on iOS, a swipe from the left edge past half
way pops the page, and one let go short of it settles back. A look's example copies the test with its own map.

An app that builds its own routes, or a router's page list, takes `RawPage` (`RawPageRoute` for `Navigator.push`), as a
Material app takes `MaterialPage`: given the look's bare builder, it adds iOS's swipe back once, on iOS only, and fades
under Reduce Motion. `RawBottomSheetPage` puts a `RawBottomSheetRoute` in the same page list. A screen's bar reads
where the screen stands from `RawRoutePresentation.of(context)`, a root, a pushed page or a sheet, and the words its back
or close control says from `dismissLabel(context)`, in the app's language.

## Haptics

The moments a behaviour marks with a haptic are one table, `RawHaptics`: `selectionChanged` (a wheel's row crossing
its centre, a slider's thumb crossing a division, a rating's step while dragged), `longPress` (a long press that opened
something) and `thresholdCrossed` (a drag passing the point where letting go acts). Each is a callback that defaults
to the platform's own feedback; null plays nothing. A `RawHapticsScope` swaps the table for its subtree:
`RawHaptics.silent()` for none, or your own callbacks. Under flutter_test nothing plays; a test that checks a
haptic gives a scope a table that records.

## Styling a part

A look's parts take a `style:` of one shape, `RawStyle`, as Material's buttons take a `ButtonStyle`. Each look names it
as its own (`ComicStyle`, `FrostedStyle`), so a style is written and read the same way in every look. Its slots, each
resolved for the part's states where a state can change it:

- colours: `fill`, `foreground`, `iconColor`, `edge` and `overlay`;
- the outline: `side` (its width honoured), and `shape` (any `OutlinedBorder`, as given), `borderRadius` (radii in
  the look's corner style) or `corners` (steps on the look's scale), the first given winning ("A part's own corners");
- size and place: `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `alignment`, and `tapTargetSize`, the least
  tap area (`Size.zero`: the face alone; null: the scope's floor);
- type: `textStyle` and `iconSize`;
- `mouseCursor`; `depth`, the look's own relief (1 its design, 0 flat), and `shadows`, raw shadows that win over it;
- `motion`, the part's transitions (`RawMotion.none`: none);
- `backgroundBuilder` and `foregroundBuilder`, drawn under and over the content, as `ButtonStyle`'s are;
- `slots`: a look's own (a relief, a glow), each keyed by a `RawStyleSlot` and read with `RawStyleOf.slot`, so no look
  subclasses `RawStyle` for one.

A part reads each slot from its `style:`, then its component theme's, then the look's theme-wide style, then the
look's default: the first layer that sets it wins, state by state. `RawStyleOf` reads the layers at a part's states.
`RawStyle.from` builds a style from single values, as `ButtonStyle.styleFrom` does: each colour as given at rest,
and hovered, focused, pressed and disabled from `RawStateTones` (Material's state layer by default, HCT tones, or a
look's own rule); a look's `styleFrom` calls it with its own tones. Every value is drawn as given.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// Ink's own slot, on any part's style: how far a part stands out.
double _blend(double a, double b, double t) => a + (b - a) * t;
const inkRelief = RawStyleSlot<double>('ink.relief', lerp: _blend);

/// Ink's button as it ships: the last layer, under every style given.
final inkButtonDefaults = RawStyle(
  backgroundColor: const WidgetStatePropertyAll(Color(0xFF1E293B)),
  foregroundColor: const WidgetStatePropertyAll(Color(0xFFFFFFFF)),
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  motion: const RawMotion.spring(dampingRatio: 0.9, stiffness: 1400),
  slots: {
    inkRelief: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed) ? 0.0 : 1.0,
    ),
  },
);

/// An app's button in its own colours: a look's `styleFrom` is
/// `RawStyle.from` in the look's own state tones.
final saveStyle = RawStyle.from(
  backgroundColor: const Color(0xFF0F766E),
  foregroundColor: const Color(0xFFFFFFFF),
  borderRadius: const BorderRadius.all(Radius.circular(6)),
);

/// What Ink's button draws at [states]: its own style, then the button
/// theme's, then the theme-wide style, then Ink's defaults; each slot from
/// the first layer that sets it.
({Color? fill, double relief, RawMotion? motion}) inkButtonAt(
  Set<WidgetState> states, {
  RawStyle? style,
  RawStyle? buttonTheme,
  RawStyle? theme,
}) {
  final look = RawStyleOf([
    style,
    buttonTheme,
    theme,
    inkButtonDefaults,
  ], states);
  return (
    fill: look.backgroundColor,
    relief: look.slot(inkRelief) ?? 1,
    motion: look.motion,
  );
}
```

## A look's theme in 2.0

A look's theme keeps its own API, its names and its knobs, and holds what every look needs as ui_core's types, so an
app opens each the same way in every look, and each lerps with the theme:

- its shapes, `RawShapeScheme` ("Shapes a look can open"), with `RawCornerStyles` for a style per corner,
  `RawDashedBorder` for a dashed side, `RawLitEdge` for a lit rim and `RawPattern` for lines, a crosshatch or dots;
- its glyphs, `RawGlyphs` by role (`RawGlyphs.icons` from an icon font, `RawGlyphs.text` from characters), which an
  app swaps role by role with `merge`;
- its typefaces, `RawTypeface` (a family, its package, its fallbacks and its cap height, which
  `RawTypeface.fromAsset` reads from the font), under a `RawTypefaceScope` so every `RawCapCenter` and `RawLabel`
  centres an app's face by its own capitals;
- its motion tokens, `RawMotion`, run under the mode in force ("Motion");
- its tap targets, density and spacing, `RawTapTargets`, `RawDensity` and `RawSpacing`;
- its parts' styles, a `RawStyle` per component theme;
- its own tokens and an app's, `RawThemeExtension`s in a `RawThemeExtensions`, found by type.

A preset is code an app copies, never a constructor of ui_core's: a look's docs write each preset out, and an app
pastes it and changes what it likes. Untouched, a look draws as it is designed; nothing in ui_core holds a value an
app gives to the look's ranges.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Ink's theme: its own names, and the pieces every look holds as
/// ui_core's types, each lerped with the theme and open to an app.
class InkTheme {
  const InkTheme({
    this.shapes = const RawShapeScheme(),
    this.glyphs = RawGlyphs.empty,
    this.body = const RawTypeface(family: 'Inter', capHeight: 0.728),
    this.press = const RawMotion.spring(dampingRatio: 0.9, stiffness: 1400),
    this.targets = RawTapTargets.fallback,
    this.density = RawDensity.standard,
    this.spacing = RawSpacing.fallback,
    this.extensions = RawThemeExtensions.empty,
  });

  final RawShapeScheme shapes;
  final RawGlyphs glyphs;
  final RawTypeface body;
  final RawMotion press;
  final RawTapTargets targets;
  final RawDensity density;
  final RawSpacing spacing;
  final RawThemeExtensions extensions;

  static InkTheme lerp(InkTheme a, InkTheme b, double t) => InkTheme(
    shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
    glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
    body: RawTypeface.lerp(a.body, b.body, t),
    press: RawMotion.lerp(a.press, b.press, t) ?? b.press,
    targets: RawTapTargets.lerp(a.targets, b.targets, t),
    density: RawDensity.lerp(a.density, b.density, t),
    spacing: RawSpacing.lerp(a.spacing, b.spacing, t),
    extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
  );

  /// What ui_core's parts read from the tree: the faces' cap heights, the
  /// tap floors and the spacing grid.
  Widget wrap(Widget child) => RawTypefaceScope(
    typefaces: [body],
    child: RawTapTargetScope(
      targets: targets,
      child: RawSpacingScope(spacing: spacing, child: child),
    ),
  );
}

/// A preset is code an app copies: Ink's quiet look, written out.
const inkQuiet = InkTheme(
  shapes: RawShapeScheme(corners: RawCornerScale(medium: 4), stroke: 1),
  press: RawMotion.timed(duration: Duration(milliseconds: 120)),
  density: RawDensity.compact,
);
```

## Words

The words a behaviour says on its own ("Close sheet", "Slide 2 of 5", a sorted column's hint) come from
`RawWidgetsLocalizations`, each also a parameter on its behaviour. So do the general words a look shows or says by
itself (Cancel, Close, Today, Next month, Select date, "2 of 5", "3 items selected"), under `MaterialLocalizations`' names where
Flutter has the word: a look reads them from `RawWidgetsLocalizations.of(context)` rather than writing English. English
is the default, with nothing to set up under `MaterialApp`, `CupertinoApp` or `WidgetsApp`.

ui_core speaks 30 languages (`RawWidgetsLocalizations.supportedLocales`): its dates, plurals and digits come from
Unicode CLDR, as Flutter's do, and its words are Material's own translations where Material has the word. Opt in
with its delegate beside Flutter's, from `flutter_localizations` (add `flutter_localizations: sdk: flutter` to your
pubspec):

```dart
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ui_core/ui_core.dart';

const localizationsDelegates = [
  RawWidgetsLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];
const supportedLocales = RawWidgetsLocalizations.supportedLocales;
```

Pass them to your app's `localizationsDelegates` and `supportedLocales` (`WidgetsApp`, `CupertinoApp` or
`MaterialApp`). `GlobalWidgetsLocalizations` gives Arabic, Hebrew, Persian and Urdu their direction. A Material app
adds `material_ui`'s `GlobalMaterialLocalizations.delegates` too (the Material, Cupertino and Widgets delegates for
your app's own Flutter widgets), without which a Material `TextField` under a language other than English asserts.
A look supplies its own Material and Cupertino words in the app's language: it is drawn with `material_ui` and
`cupertino_ui`, whose words are types of their own, and loads them itself. A locale ui_core does not speak gets English. For a language of your own, or
words of your own, extend `DefaultRawWidgetsLocalizations`, override the words you translate, and add a delegate for
your subclass to `localizationsDelegates`; a word added in a later version then stays English until you
translate it. A date or time picker's title (`datePickerHelpText`, `timePickerDialHelpText`) is read through
`RawPickerWords` and overridden in the same subclass. `RawWidgetsLocalizations` also says the day a week starts on (`firstDayOfWeek`), which a calendar follows unless told
otherwise.

For number and chart labels, use `formatDecimal`, `parseDecimal` and `formatPercent`. Date and time controls use the locale’s calendar order, digits, separators and first day of the week.

Dates follow the app's locale as `MaterialLocalizations`' do. English writes the month first, as American English
does ("Nov 9, 2026", a date field's M/d/y), with or without the delegate. The English of a region Material speaks
(Australia, Canada, Britain, Ireland, India, New Zealand, Singapore, South Africa) writes its own: British English
"9 Nov 2026" and dd/MM/y, its week from Monday, its time on a 24-hour clock. Flutter resolves a device's locale to one
the app lists, so an app that serves a region lists it:
`[...RawWidgetsLocalizations.supportedLocales, Locale('en', 'GB')]`.

To write dates one way of your own, whatever the locale, extend `DefaultRawWidgetsLocalizations`, override
`formatMediumDate` and `dateFieldPattern` together (a shown day and a typed one in one order), and list your
delegate first in `localizationsDelegates`:

```dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class AppWords extends DefaultRawWidgetsLocalizations {
  const AppWords();

  @override
  String formatMediumDate(DateTime date) =>
      '${date.day} ${formatShortMonth(date)} ${date.year}';

  @override
  String get dateFieldPattern => 'dd/MM/y';
}

/// Loads [AppWords] for English; other languages fall to the next delegate.
class AppWordsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const AppWordsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(const AppWords());

  @override
  bool shouldReload(AppWordsDelegate old) => false;
}

const appDelegates = [AppWordsDelegate(), RawWidgetsLocalizations.delegate];
```

## A look's palette

People name a palette (navy and white, black and gold, a pastel), and a look's own colour API takes it in its own
words. `RawPalette` gives that API its numbers in HCT, the colour space `ColorScheme.fromSeed` builds its
tones in: `readableTone` walks a colour in its own hue until it reads on every ground it is painted on,
`accentFill` gives a filled control's colour and its label's ink (the ink following the brightness, as Material's
on-primary does, or keeping the named colour as the fill, by `RawAccentRule`), and `RawNeutralTones` gives the tones of a tinted ground, a cream's night
a charcoal, never brown. `mostReadable` picks the ink of a few that reads best on a ground. ui_core holds no contrast
number of its own and never moves a colour an app sets: `readableTone` and `accentFill` take the ratio the caller
chose. ui_core_test's `DesignContrastCheck` measures a screen on request, a report with no default floor.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

const brand = Color(0xFF1B3A6B);
const page = Color(0xFFFFFFFF);
const panel = Color(0xFFF2F4F8);

// The ratio is the app's own choice: ui_core has no number of its own.
final words = RawPalette.readableTone(brand, on: [page, panel], ratio: 3);
final button = RawPalette.accentFill(
  brand,
  brightness: Brightness.dark,
  ratio: 3,
);
final ink = RawPalette.mostReadable(
  [page, const Color(0xFF111111)],
  on: [brand],
);
```

A look offers its palettes by name as `RawNamedPalette`s: an `id` the app stores, a `label` a picker shows, and a few
swatches by day and by night. An app builds its own picker from them:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Widget paletteRow(RawNamedPalette palette, Brightness brightness) => Row(
  children: [
    for (final colour in palette.swatchesFor(brightness))
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 4),
        child: SizedBox.square(dimension: 16, child: ColoredBox(color: colour)),
      ),
    const SizedBox(width: 8),
    Text(palette.label),
  ],
);
```

## Shapes a look can open

A look may open its corners, its line weight and its depth to an app, as Material 3 opens its shape scale.
`RawShapeScheme` holds three things:

- a `RawCornerScale`: a radius per step (none, extra small, small, medium, large, extra large and full, with Material
  3's numbers by default) and one `RawCornerStyle` for every corner (round, continuous, bevel, notch, step or
  concave);
- a `stroke`;
- a `depth`.

A null `stroke` or `depth` is "not opened": the look draws its own constant. A value given is drawn as given, a stroke
on a look that has none of its own included.

`RawCornerBorder` is the `ShapeBorder` a style draws:

- A round corner at rest draws and clips as an `RRect`, Flutter's fast path.
- A `ShapeBorderTween` between two styles morphs the corner. Flutter's borders of two kinds switch halfway instead.
- `inset` gives the face inside a frame with its corners concentric, and `outset` gives a focus ring's outline
  around it. `RawCornerBorder.maybeFrom` takes Flutter's rounded, superellipse, bevelled and stadium borders too, so a
  look insets an app's border concentrically.

A look's design keeps its scheme in ranges, which it writes down as a `RawShapeRanges`: the styles its presets use
and a `RawBand` per value, for its docs, an editor's sliders and its own preset tests (`describe`). Nothing applies
them: an app that passes a radius past a range, or a style the look never uses, gets exactly that.

A look puts the scheme on its theme data and lerps it in its theme's lerp. Its theme's API stays its own. A sketch:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class InkThemeData {
  /// Ink's theme: the app's [shapeScheme], drawn as given.
  const InkThemeData({this.shapeScheme = const RawShapeScheme()});

  /// Ink's design, for its docs and an editor's sliders: round or
  /// continuous corners, a medium corner from 8 to 16, a stroke from 1 to 2.
  /// Nothing holds an app's scheme to it.
  static const shapeRanges = RawShapeRanges(
    styles: {RawCornerStyle.round, RawCornerStyle.continuous},
    medium: RawBand(8, 16),
    stroke: RawBand(1, 2),
  );

  final RawShapeScheme shapeScheme;

  /// A card's outline.
  ShapeBorder get card => shapeScheme.corners.border(RawCorner.medium);

  static InkThemeData lerp(InkThemeData a, InkThemeData b, double t) =>
      InkThemeData(
        shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      );
}
```

### A part's own corners

An app can give one part its own shape three ways, in this order:

- `shape`: any `OutlinedBorder`, drawn as given, as Material's `ButtonStyle.shape` is;
- `borderRadius`: a radius per corner (`BorderRadius` or `BorderRadiusDirectional`), drawn in the look's corner style;
- `corners`: a step of the look's scale per corner (`RawCorners`), so it follows the theme. A corner it leaves out keeps
  the part's own. `RawCorners.vertical` and `RawCorners.horizontal` give a symmetric pair.

Every corner given is drawn: a look never ignores one. Start and end mirror in a right-to-left app.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// An app: a card with two diagonal corners cut, the others square.
const cut = RawStyle(
  corners: WidgetStatePropertyAll(
    RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
  ),
);

// A look's card: an app's shape as given, else its radii in the look's
// corner style, else its steps over the card's own (medium), on the look's
// scale. The default card (nothing given) keeps its medium step.
ShapeBorder cardShape(RawShapeScheme scheme, RawStyle? style) {
  final look = RawStyleOf([style], const {});
  final radius = look.borderRadius;
  if (look.shape case final shape?) return shape;
  if (radius != null) {
    return RawCornerBorder(style: scheme.corners.style, borderRadius: radius);
  }
  const own = RawCorners.all(RawCorner.medium);
  return scheme.corners.borderOf(
    (look.corners ?? const RawCorners()).over(own),
  );
}
```

A theme's lerp switches `corners` halfway, as `ButtonStyle.lerp` does with what it cannot blend. A part whose design
moves its shapes morphs the border it resolves to (a `ShapeBorderTween`), so the corners move each frame.

## A look's forms

A form is one column of fields, and every field in it takes the column's width: a text entry, a select, a date field,
a segmented choice and a slider's track all reach the column's edges, as Material's form fields do. A select or a date
field hugs its value only on its own, in a toolbar or a filter row. The column keeps a measure (at most 720 wide on a
screen 600 or wider) and one gap between its fields, on the look's spacing grid. Inside each field,
`RawInputDecorator`'s builder places the label, the control and the help or the error under it, so the rhythm is the
field's, not each screen's. `RawForm` and `RawFormField` validate any control as a `TextFormField` does (an error the server sent back for the value goes in `RawFormField.forceErrorText`), and
`RawWidgetsLocalizations.formatMediumDate` shows a chosen day ("Mar 3, 2025" in English, "3 Mar 2025" in British
English: with the year, in the locale's order)
wherever a field or a list shows one. An optional date is a picker whose value is `DateTime?` and whose `onChanged`
takes null: its calendar opens with no day struck (`RawCalendarController(selectedDate: null)`), its Done commits
`selectedDate` (null when none was struck, never the keyboard's day), and its Clear calls `controller.clear()` and
`onChanged(null)`; `RawDateField` empties with Backspace and reports null.

```dart
import 'package:flutter/widgets.dart';

class InkFormColumn extends StatelessWidget {
  const InkFormColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: children,
      ),
    ),
  );
}
```

## Tap targets, density and spacing

A look declares the floors its controls stand at once, as a theme does: `RawTapTargetScope` holds
`RawTapTargets` (40 by 40 for a finger, 24 by 24 for a pointer, unless the look says otherwise), and
`RawTapTargetPadding` lays a control out at the floor, as Material's padded tap target size does: its face keeps its
size, aligned where you say (centred by default), and the room round it takes the taps and is what a screen reader
outlines and Flutter's tap-target guideline measures, so the hit area, the semantics and the layout agree. Whether a finger or a pointer
reaches the controls is `RawInput`, by platform unless the look decides. `RawDensity` tightens a control's
face in steps (-4 to 4), never its target: a compact face stands in the same target, with more room round it.
Chips and tags smaller than the floor go in a `RawChipGroup`, which wraps them as `Wrap` does but puts its spacing
between their faces, their targets taking the room between, so a row of small chips does not stand twice as far apart.

`RawSpacingScope` declares the grid a look's spacing stands on (`RawSpacing`, 4 pt by default; a look whose values
sit on 2 pt declares 2), read by `RawSpacing.of`.

## Testing your design system

Add `ui_core_test` to your test dependencies to check rendered screens for what is wrong in any design: roles and
names, radio groups, tap targets, cursors, labels centred on their faces, clipped words, cut shadows, contrast, and the
room a label keeps from its face's edges. Mark a visible face that blends into its background with `RawKeylineFace`,
so the checks read it as a face. [ui_core_test on pub.dev](https://pub.dev/packages/ui_core_test)

## Lining controls up

Controls that share a line drift apart in ways no one control's test sees: two controls of "the same size" a few
pixels apart, a label a pixel low, a field that shrinks on desktop. ui_core_test's label check finds a label off its
face's centre from the drawn pixels (its README says how it reads a screen). What keeps a line straight:
- one control height per size and density, taken by every control that can share a line;
- content centred in a box of that height, rather than padding added to a line height;
- even leading (`TextLeadingDistribution.even`) on control labels, so a label's line box is centred on its glyphs;
- a row that centres its controls, never one aligned to the bottom or the top;
- one density, the design system's, on every platform;
- a text entry that is an `EditableText` (as the text field recipe builds it) inside the design system's own box, its
  one line centred by alignment, and its icons, counter, help and error the design system's own widgets.

Good to know: a look drawn with material_ui pins its theme's `ThemeData.visualDensity`, which is compact on desktop
unless the theme says otherwise (tests run as Android, so no test sees it). A Material `TextField` in such a look is
validated by the design system's own `FormField`, never a `TextFormField`, which builds a decoration even when given
none, and its decoration is null or collapsed with `contentPadding`, `constraints`, `isDense` and
`visualDensity` all set: a decoration field left unset is filled from the platform and the host theme.

`RawControlBox` is that box for a control, its content centred and its text given even leading.
`RawTextEntryBox` is the same for a text entry: one line centred, several starting where one stands, the hint on
the typed text's baseline. Both paint nothing.

A label centred by its line box still looks off: the box is the font's ascent and descent, not its capitals, and the
engine puts the baseline on a whole pixel, so the capitals land a pixel or two from the middle, by a different amount
in each typeface and size. `RawCapCenter` wraps a one-line label, keeps its size, and draws it so that its
capitals' middle, where the engine will draw it, is its box's middle: whatever centres the box (a row, a button's
face, a tab, a title bar) then centres the capitals, within half a device pixel (an engine that hints the font, such
as FreeType, also snaps the capitals' top to the pixel grid, which can add up to half a pixel). It takes the
typeface's cap height as
a fraction of its font size (`capHeightFactor`, the font's OS/2 cap height over its units per em). An icon beside
the label is not moved. Around a one-line text entry (an `EditableText`, a `TextField`, or a `RawTextEntryBox`) it does the same for the typed
text and the hint, and the caret, the selection and taps move with them.

What the eye compares in a row is the capitals: a 13 px button label and a 14 px field's text look level when their
capitals' middles are, whatever their baselines. A design system whose labels and entries are wrapped in
`RawCapCenter` holds them on a row's centre line to half a device pixel.

A card's contents drift the same way across rows: a title at 16, rows' words at 26, a checkbox at 22, a chevron that
stops short of the switches above it. A keyline is the line what starts a row (or ends one) sits on. A design
system's card and section widgets put `RawKeylineRegion` around their content (it lays out and paints nothing,
and names any nested level the card means, such as words after an avatar, or says why controls that share a row there
differ in height, `mixedHeights`), for a keyline review of your own to read every card's keylines on a screen; no
check in ui_core_test reads it. A face its pixels cannot show (one the colour of the ground, a pane of glass), or a
picture with things placed on it, wears `RawKeylineFace`. A page that shows examples in a column marks each section
with `startAligned: true`.

## Who disposes what

A controller or focus node you pass in is yours to dispose: a behaviour never disposes what it is given. Each
parameter's documentation says what the behaviour does given none (most make their own, and dispose it).

## Libraries

ui_core is one library, `package:ui_core/ui_core.dart`: the behaviours, motion, the words, a part's style
(`RawStyle`), the shapes a look opens (`RawShapeScheme`, `RawCornerBorder`, `RawShapeRanges`), the paint helpers
(`RawDashedBorder`, `RawLitEdge`, `RawPattern`), glyphs (`RawGlyphs`), typefaces (`RawTypeface`), theme extensions
(`RawThemeExtensions`), `RawCapCenter`, which centres a label by its capitals, `RawKeylineRegion`, which marks a card's
keylines, `RawKeylineFace`, which marks a face its pixels cannot show, and `RawShellInsets`, the bottom inset a shell's
bar asks its pages to keep clear.

What a look's tooling needs beside it are packages of their own:

- `ui_core_host`: the scaffold contract the look packages share (a look's tabs, its main action, the ground a page
  stands on, the preview frame and platform) and `MediaSlotImage`, for tools that build whole apps in a look. An app
  reaches it through a look's host library.
- `ui_core_inventory`: the checklist of components an ordinary app expects from a design system, and
  `RawInventoryGallery`, which lists a design system's answers to it. A look's package builds its inventory and gallery
  on it and re-exports them; an app imports it only to show a look's gallery.
- `ui_core_test`: the checks.

## Requirements and versions

ui_core needs Flutter 3.47 or later (Dart 3.13), and depends on Flutter alone.

The library follows semantic versioning. From 1.0.0 a breaking change waits for the next major release: a name
renamed in a minor keeps its old name, deprecated, until then, and `dart fix --apply` moves it (`lib/fix_data.yaml`,
which holds the current major's changes). A minor release adds; a patch never changes the API. Raising the Flutter
floor is a minor release, never a patch, with a CHANGELOG line. Moving from 2.x to 3.0, the CHANGELOG's "Moving from
2.x" says how for each change, and `dart fix --apply` makes the one it can. Move a 1.x app to 2.x first: 2.x's
`dart fix` makes 2.0's changes.
