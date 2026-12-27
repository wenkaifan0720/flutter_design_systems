# Date picker

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-range-picker.md) for a first and a last day.
- [Date-time picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-time-picker.md) for a day and a time together.
- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar.md) for a month that stays in view.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/cupertino.md).

## Set a due date

```dart
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  var due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceDateField(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            currentDate: DateTime(2026, 11, 12),
          ),
          const SizedBox(height: 12),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SetDueDate()),
  ),
);
```

## Parameters

- `value`: Selected due date.
- `firstDate`: Earliest available date.
- `lastDate`: Latest available date.
- `onChanged`: Receives the chosen day.

API: [ApplianceDateField](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceDateField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field or calendar. Use the calendar’s month controls to browse, or type into each part of a date input.
- **Screen readers.** Inspect the day names, selected date or labelled date fields. Read the date in those fields or in the summary below the calendar.
- **Direction and type.** Switch direction to see how the date parts and month controls line up. At phone width, scroll the page to reach a tall calendar.
