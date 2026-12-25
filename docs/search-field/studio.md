# Search field in Studio

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/studio.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/studio.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/studio.md) for an answer that is kept.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Find a title

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSearchField(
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
  const StudioApp(
    home: Center(child: FindTitle()),
  ),
);
```

## Parameters

- `hintText`: Prompt shown before a query is entered.
- `onChanged`: Filters the titles as the query changes.

API: [StudioSearchField](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioSearchField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to search. If the look shows a search entry, activate it to reach the editor, then type. The list filters as you edit, so you can keep your place in the field.
- **Screen readers.** Read past the editable query to reach the matching titles. A query with no matches shows an explicit empty result.
- **Direction and type.** Try RTL and large text to inspect the search affordance and the wrapping titles.
