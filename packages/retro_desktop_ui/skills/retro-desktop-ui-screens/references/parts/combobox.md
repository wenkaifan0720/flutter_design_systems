# Combobox: `RetroDesktopCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`RetroDesktopSelect`](select.md) for a list short enough to look through.
- [`RetroDesktopSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`RetroDesktopCombobox<T>(…)`

- `List<T> options = const []`: The options.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `Duration? debounceDuration`: How long to wait after typing before `search` is called; null doesn't wait.
- `String Function(T)? displayString`: The text of an option; null takes its `toString`.
- `Widget Function(BuildContext, T, Set<WidgetState>)? optionBuilder`: Builds a widget for an option in the list.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Called with the option that is chosen.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `bool requireSelection = false`: Whether it must be one of the options: any other text is removed when the field loses the focus.
- `bool enabled = true`: Whether it can be used.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopCombobox<String>(
            labelText: 'Destination',
            options: const ['Lima', 'Lisbon', 'Oslo'],
            value: city,
            onSelected: (option) => setState(() => city = option),
          ),
          const SizedBox(height: 12),
          Text(city == null ? 'No destination chosen' : 'Destination: $city'),
        ],
      ),
    ),
  );
}
```
