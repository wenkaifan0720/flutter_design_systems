# Combobox in Fluent

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/fluent2.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/fluent2.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/fluent2.md) for narrowing a list on the page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Find a city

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: FindCity()),
  ),
);
```

## Take a value that isn’t in the list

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: FontSize()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader; when null, the surrounding form field's label.
- `options`: The options, in order.
- `onChanged`: Called with the value of the chosen option; null disables it.
- `onCreate`: Makes a value of a text that is no option, or returns null to refuse it: `onCreate: double.tryParse`.

API: [Fluent2Combobox](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Combobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
