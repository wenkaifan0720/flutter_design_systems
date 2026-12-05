# Start an app

An app built on ui_core runs in Flutter's `WidgetsApp`, with ui_core's localizations and a theme of its design
system's own, and needs neither Material nor Cupertino. This page builds a small notes app from an empty project,
then lists the conventions every ui_core widget follows.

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
from that theme. `NotesButton` is `RawButton` with a visible box of its own: `RawButton` keeps the press, the keyboard, focus,
hover and what a screen reader hears, `RawTapTargetPadding` gives it the tap target the platform's input needs, and
`RawControlBox` the box's own height. `RawPageRoute` opens the next page with the design's transition, iOS's swipe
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
    this.foreground = const Color(0xFF0F172A),
    this.muted = const Color(0xFFCBD5E1),
  });

  final Color accent;
  final Color accentPressed;
  final Color onAccent;
  final Color page;
  final Color foreground;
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
    // 24 for a pointer), the visible box centred in it.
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
              border: focused
                  ? Border.all(color: theme.foreground, width: 2)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              // The box's own height: 40 under a finger or a pointer.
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
              Text(
                'A note',
                style: TextStyle(fontSize: 24, color: theme.foreground),
              ),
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
  `RawTooltipFocusTrigger` stay when the oldest Flutter ui_core supports has the fixes, and their bodies defer to Flutter's. A render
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

## Who disposes what

A controller or focus node you pass in is yours to dispose: a behaviour never disposes what it is given. Each
parameter's documentation says what the behaviour does given none (most make their own, and dispose it).
