# Combobox: `CyberdeckCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`CyberdeckSelect`](select.md) for a list short enough to look through.
- [`CyberdeckTagInput`](multi-select.md) for several answers.
- [`CyberdeckSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`CyberdeckCombobox<T>(…)`

- `required Iterable<T> options`: The options.
- `ValueChanged<T>? onSelected`: Called with the option that is chosen.
- `T? value`: The chosen option.
- `String Function(T) displayStringForOption = RawAutocomplete.defaultStringForOption`: The text of an option.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty; null takes `RawWidgetsLocalizations.searchFieldLabel`, in the app's language.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while it is empty, in place of `hintText`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds what is in a row of the list; null shows the `displayStringForOption` text.
- `CyberdeckStyle? menuStyle`: The style of its list, over `CyberdeckThemeData.menuStyle`, as `CyberdeckMenu.style`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
