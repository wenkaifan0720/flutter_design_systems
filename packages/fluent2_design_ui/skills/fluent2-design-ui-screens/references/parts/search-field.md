# Search field: `Fluent2SearchBox`

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [`Fluent2Combobox`](combobox.md) for one answer in a form, from a long list.
- [`Fluent2TextField`](text-field.md) for an answer that is kept.

## How it is made

`Fluent2SearchBox(…)`

- `String? value`: The text.
- `ValueChanged<String>? onChanged`: Called with the new value; null disables it.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user submits it with the keyboard.
- `VoidCallback? onEditingComplete`: Called when the user presses Enter, in place of `onSubmitted`.
- `VoidCallback? onClear`: Called when the clear button is pressed, after `onChanged` with an empty text.
- `FutureOr<Iterable<Fluent2SearchSuggestion>> Function(String)? suggestions`: Finds the suggestions for the text: at once, or on a server.
- `Duration? debounceDuration`: How long to wait after the last key before `suggestions` is called; null calls it on every change.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? hintText`: Shown while it is empty; "Search" in the app's language when null.
- `Widget? hint`: Shown instead of `hintText`, which still names the field for a screen reader.
- `String? semanticLabel`: The name for a screen reader; the hint when null.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `onEditingComplete == null || (onSubmitted == null && suggestions == null)`.

## Its pieces

`Fluent2Icon(icon, …)`: A Fluent icon that can be drawn filled.

- `IconData icon`: The regular icon.
- `IconData? filled`: The filled icon; Fluent's own for `icon` when null.
- `double? size`: The size; the `IconTheme`'s when null.
- `Color? color`: The colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader; when null it is left out, which is right beside a visible label.

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`Fluent2SearchSuggestion(label, …)`: A suggestion under a `Fluent2SearchBox`.

- `String label`: The label, which the field shows once it is selected.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `String? secondary`: A second, grey text at the end.
- `VoidCallback? onSelected`: Called when it is selected; null calls `Fluent2SearchBox.onSubmitted` with `label`.

## Find a title

Type “field” to find two titles, then “travel” to find one. Clear the field to see all three again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});

  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  String query = '';

  Iterable<String> get matches =>
      titles.where((title) => title.toLowerCase().contains(query));

  void filter(String value) =>
      setState(() => query = value.trim().toLowerCase());
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SearchBox(
          semanticLabel: 'Find a title',
          hintText: 'Search titles',
          onChanged: filter,
        ),
        const SizedBox(height: 12),
        Text(
          matches.isEmpty ? 'No matching titles' : matches.join('\n'),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
```

## Suggest while people type

Type “b” and choose one of the settings, or press Enter to search for the text.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SuggestSettings extends StatefulWidget {
  const SuggestSettings({super.key});

  @override
  State<SuggestSettings> createState() => _SuggestSettingsState();
}

class _SuggestSettingsState extends State<SuggestSettings> {
  static const settings = {
    'Background': 'Personalization',
    'Battery': 'System',
    'Bluetooth': 'Devices',
    'Display': 'System',
    'Night light': 'System',
  };
  String query = '';
  String? result;

  Iterable<Fluent2SearchSuggestion> suggest(String text) => [
    if (text.isNotEmpty)
      for (final MapEntry(key: name, value: page) in settings.entries)
        if (name.toLowerCase().contains(text.toLowerCase()))
          Fluent2SearchSuggestion(
            name,
            icon: const Fluent2Icon(Fluent2Icons.settings),
            secondary: page,
            onSelected: () => setState(() => result = 'Opened $name'),
          ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SearchBox(
          hintText: 'Search settings',
          value: query,
          onChanged: (text) => setState(() => query = text),
          onSubmitted: (text) =>
              setState(() => result = 'Searched for “$text”'),
          suggestions: suggest,
        ),
        const SizedBox(height: 12),
        Text(result ?? 'Nothing opened yet'),
      ],
    ),
  );
}
```
