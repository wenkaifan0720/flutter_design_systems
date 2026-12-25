# Search field in Retro Desktop

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/retro_desktop.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/retro_desktop.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/retro_desktop.md) for an answer that is kept.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Find a title

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSearchField(hintText: 'Search titles', onChanged: filter),
          const SizedBox(height: 12),
          Text(
            matches.isEmpty ? 'No matching titles' : matches.join('\n'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: FindTitle()),
  ),
);
```

## Parameters

- `hintText`: Prompt shown before a query is entered.
- `onChanged`: Filters the titles as the query changes.

API: [RetroDesktopSearchField](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSearchField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to search. If the look shows a search entry, activate it to reach the editor, then type. The list filters as you edit, so you can keep your place in the field.
- **Screen readers.** Read past the editable query to reach the matching titles. A query with no matches shows an explicit empty result.
- **Direction and type.** Try RTL and large text to inspect the search affordance and the wrapping titles.
