# Forms and fields

A form is one column of fields, and every field in it takes the column's width: a text entry, a select, a date field,
a segmented choice and a slider's track all reach the column's edges, as Material's form fields do. A select or a date
field hugs its value only on its own, in a toolbar or a filter row. The column keeps a measure (at most 720 wide on a
screen 600 or wider) and one gap between its fields, on the design system's spacing grid. Inside each field,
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

## Sliders

A press on a handle, or on a design system's track that drags it, takes the focus without showing it, so the arrows after it
move that slider, as a browser's range input does; a press on `RawRangeSlider`'s track focuses the thumb it moves, and one anywhere on `RawSlider` focuses it.

A slider's value reaches a screen reader as a whole percentage of its range ("23%" for 12 of 52), as Material's
`Slider` says it. Where the number means something of its own, pass `semanticFormatterCallback` (on
`RawSlider`, `RawValueHandle` and `RawRangeSlider`, as on Material's `Slider`): `(value) => '${value.round()} books'` says
"12 books", and the values Increase and Decrease would reach in the same words. A design system's slider passes it through.
