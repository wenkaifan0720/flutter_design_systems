# Combobox: `Fluent2Combobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`Fluent2Select`](select.md) for a list short enough to look through.
- [`Fluent2MultiSelect`](multi-select.md) for several answers.
- [`Fluent2SearchBox`](search-field.md) for narrowing a list on the page.

## How it is made

`Fluent2Combobox<T>(…)`

- `required List<Fluent2Option<T>> options`: The options, in order.
- `required T? value`: The value of the chosen option; null leaves the field empty.
- `required ValueChanged<T>? onChanged`: Called with the value of the chosen option; null disables it.
- `T? Function(String)? onCreate`: Makes a value of a text that is no option, or returns null to refuse it: `onCreate: double.tryParse`.
- `String? semanticLabel`: The name for a screen reader; when null, the surrounding form field's label.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool invalid = false`: Whether it has a red border for an error.
- `String? empty`: Shown when no option matches.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `FutureOr<Iterable<Fluent2Option<T>>> Function(String)? search`: Finds the options for the typed text, instead of filtering `options`.
- `Duration? debounceDuration`: How long to wait after the last key before `search` runs; null runs it on every change.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2Option<T>(value, label, …)`: An option of a `Fluent2Select` or a `Fluent2Combobox`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `String? secondary`: A second, grey text at the end.
- `bool enabled = true`: Whether it can be selected.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});

  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2Combobox<String>(
          semanticLabel: 'Destination',
          options: const [
            Fluent2Option('Lima', 'Lima'),
            Fluent2Option('Lisbon', 'Lisbon'),
            Fluent2Option('Oslo', 'Oslo'),
          ],
          value: city,
          onChanged: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```

## Take a value that isn’t in the list

Type “11” and press Enter, or leave the field. “Large” is no size, so the field goes back to the last one.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class FontSize extends StatefulWidget {
  const FontSize({super.key});

  @override
  State<FontSize> createState() => _FontSizeState();
}

class _FontSizeState extends State<FontSize> {
  static const sizes = [8, 9, 10, 10.5, 12, 14, 18, 24, 36];
  num size = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2Combobox<num>(
          semanticLabel: 'Font size',
          options: [for (final size in sizes) Fluent2Option(size, '$size')],
          value: size,
          onChanged: (value) => setState(() => size = value),
          onCreate: (text) => switch (num.tryParse(text)) {
            final size? when size >= 1 && size <= 72 => size,
            _ => null,
          },
        ),
        const SizedBox(height: 12),
        Text('Field notes', style: TextStyle(fontSize: size.toDouble())),
      ],
    ),
  );
}
```
