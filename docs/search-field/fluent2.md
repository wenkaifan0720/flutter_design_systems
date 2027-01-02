# Search field in Fluent

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/fluent2.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/fluent2.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/fluent2.md) for an answer that is kept.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Find a title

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: FindTitle()),
  ),
);
```

## Suggest while people type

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: SuggestSettings()),
  ),
);
```

## Parameters

- `hintText`: Shown while it is empty; "Search" in the app's language when null.
- `onChanged`: Called with the new value; null disables it.
- `onSubmitted`: Called with the text when the user submits it with the keyboard.
- `suggestions`: Finds the suggestions for the text: at once, or on a server.

API: [Fluent2SearchBox](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SearchBox-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field while the list under it gets shorter. Where a design system folds the field into a button, Enter opens it.
- **Screen readers.** Say in words how many matches there are, and that there are none.
- **Direction and type.** The field’s icon is at the reading start.
