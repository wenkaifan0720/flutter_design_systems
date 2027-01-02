# Number field in Fluent

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/fluent2.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/fluent2.md) for a value people look for on a scale, such as a weight.
- [Money field](https://wenkaifan0720.github.io/flutter_design_systems/docs/money-field/fluent2.md) for an amount in a currency.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a quantity

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  num copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SpinButton(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: CountCopies()),
  ),
);
```

## Leave the field empty

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AllowNoLimit extends StatefulWidget {
  const AllowNoLimit({super.key});

  @override
  State<AllowNoLimit> createState() => _AllowNoLimitState();
}

class _AllowNoLimitState extends State<AllowNoLimit> {
  num? guests = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SpinButton(
          semanticLabel: 'Most guests',
          hintText: 'No limit',
          min: 1,
          value: guests,
          onChanged: (value) => setState(() => guests = value),
          onClear: () => setState(() => guests = null),
        ),
        const SizedBox(height: 12),
        Text(
          guests == null
              ? 'Any number of guests can come'
              : 'At most $guests guests can come',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: AllowNoLimit()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader; when null, the label of the form field around it.
- `min`: The lowest number; no limit when null.
- `max`: The highest number; no limit when null.
- `value`: The number.
- `onChanged`: Called with the new number; null disables the field.
- `onClear`: Called when the user empties the field; give a null `value` then.
- `hintText`: Shown while it is empty.

API: [Fluent2SpinButton](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SpinButton-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.
