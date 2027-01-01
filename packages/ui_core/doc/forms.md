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

## Filters

A `RawFilter` is what somebody asks of your rows, such as "Due date: before Friday". It is a value of your app: a condition, or a group of
which all or any count. It is equal by its content and becomes JSON, so you can keep it in a database or an address. It knows nothing of a
table, a list or a server.

Name your fields once, and give the same list to the editor, to `matcher` and to `RawFilterGroup.fromJson`:

- **In the app.** `rows.where(filter.matcher(fields))` tests each row with the field's `valueOf`.
- **On a server or in SQL.** Walk the tree with a `switch` over `RawFilterGroup` and `RawFilterCondition`, and read `field`, `operator` and `value`.
  `RawFilterDate.rangeOn` gives the days of "this week" on the day you ask. Keep a last case for operators that come later. An operator with a
  "not" takes in the rows with nothing in the field, which SQL's `NULL` doesn't by itself.
- **From an address.** `fromJson` leaves out what your fields don't have, which can let more rows pass. Tell people so from `onLeftOut`.

`RawFilterEditor` lets people put a filter together, as a bar of chips or as a panel with groups. A design system gives it a builder for each
piece. The editor keeps half a condition to itself, moves the focus when a condition goes, and opens a condition in a popover or, with
`routeBuilder`, in a sheet. For `valueBuilder` return a `RawFilterValue`, which reads what people type and picks the control by the field, and for
the lists of fields, operators, choices and dates use `RawFilterRows`. Both leave the drawing to you.

A condition is a sentence without a verb in the 30 languages of `RawWidgetsLocalizations`, because "is" and "are" would depend on your field's
name. `RawFilterWords` has these texts, and `describe` names a saved filter. In Japanese, Korean, Turkish, Hindi, Bengali and Urdu the value
stands before the operator; `RawFilterConditionDetails.parts` has the controls in that order.

A choice that is loaded while people type has its name from `RawFilterField.optionOf`. Until it is there "…" stands in its place, never the id,
and "Unavailable" once `optionOf` has answered null.
