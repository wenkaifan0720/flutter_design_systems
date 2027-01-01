# ui_core

Widgets without a design, for a Flutter design system of your own. ui_core handles taps, the keyboard, focus, screen
readers and animation, and you draw every state. It depends on Flutter alone and needs neither Material nor Cupertino.

The [design systems in this repository](https://github.com/wenkaifan0720/flutter_design_systems) are built on it and
export what an app needs of it, so an app that uses one of them doesn't have to add it.

## Install

```sh
flutter pub add ui_core
```

For a coding agent there is a
[skill](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/skills/ui_core_design_system) for building a
design system on it.

## A first widget

`RawButton` handles the tap, the keyboard, focus, hover and what a screen reader says. Its builder draws the button, here
in a darker blue while it is pressed and with a border for the keyboard focus. All widgets in ui_core work this way.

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

ui_core's own texts, such as "Next month", are in English. For 30 languages, add them to your app:

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xFF2563EB),
    localizationsDelegates: RawWidgetsLocalizations.delegates,
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    builder: (context, child) => const Placeholder(),
  ),
);
```

## Widgets

| Group | Widgets |
|---|---|
| Actions | button, split button, toggle group, toolbar, slide or hold to confirm |
| Inputs | text field, number field, password field, one-time code, combobox, select, tag input, mentions, checkbox group, radio group, slider, range slider, rating, colour picker, calendar, date and time fields, wheel, ruler and dial pickers, form |
| Navigation | adaptive shell, tabs, pagination, command palette, menu bar, tour |
| Containers | list row, disclosure, accordion, data table, tree, carousel, reorderable list, board, dragging between places, split view, swipe actions, pull to refresh, scroll area, chat message, code block |
| Overlays | popover, menu, context menu, tooltip, dialog, bottom sheet, side sheet, toast, image viewer |
| Feedback | progress, meter, gauge, counter, work mark (the state of a task), sound bars |
| Charts | line, bar, area, scatter and pie chart, heatmap, stat |

[Every widget](doc/widgets.md) lists them with their classes, beside Flutter's nearest one. There are also themes and
styles, palettes, corner shapes, motion and haptics.

## Documentation

- [Start an app](doc/app_setup.md), from an empty project.
- [Recipes](doc/recipes.md): thirteen controls that most designs need.
- [Styles and themes](doc/styles.md), [colour](doc/colour.md), [shapes](doc/shapes.md) and [motion](doc/motion.md).
- [Forms](doc/forms.md), [overlays](doc/overlays.md) and the [app shell](doc/shell.md).
- [Accessibility](doc/accessibility.md), [languages](doc/localization.md) and [testing](doc/testing.md) with
  [ui_core_test](https://pub.dev/packages/ui_core_test).
- [Moving to a new version](doc/migrating.md), and [what a release may change](doc/release_policy.md).
- [API reference](https://pub.dev/documentation/ui_core/latest/)

The [example](example) is a small app built on ui_core alone. The
[components of the design systems](https://wenkaifan0720.github.io/flutter_design_systems/docs/) show each widget drawn
in many ways.

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause.
