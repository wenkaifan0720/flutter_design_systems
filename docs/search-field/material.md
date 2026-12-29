# Search field in Material (Flutter)

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/material.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/material.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material.md) for an answer that is kept.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Find a title

```dart
import 'package:material_ui/material_ui.dart';

class FindTitle extends StatefulWidget {
  const FindTitle({super.key});
  @override
  State<FindTitle> createState() => _FindTitleState();
}

class _FindTitleState extends State<FindTitle> {
  static const titles = ['Field notes', 'Field guide', 'Travel diary'];
  final controller = TextEditingController();
  String query = '';

  Iterable<String> get matches =>
      titles.where((title) => title.toLowerCase().contains(query));

  void filter(String value) =>
      setState(() => query = value.trim().toLowerCase());

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SearchBar(
          controller: controller,
          hintText: 'Search titles',
          leading: const Icon(Icons.search),
          trailing: [
            if (query.isNotEmpty)
              IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close),
                onPressed: () {
                  controller.clear();
                  filter('');
                },
              ),
          ],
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
  const MaterialApp(
    home: Scaffold(body: Center(child: FindTitle())),
  ),
);
```

## Parameters

- `controller`: Holds and edits the query.
- `hintText`: The text shown while the bar is empty.
- `leading`: A widget before the query, usually a search Icon.
- `trailing`: Widgets after the query, such as a clear button.
- `onChanged`: Called with the query after each edit.
- `onSubmitted`: Called with the query when the user submits it.

API: [SearchBar](https://pub.dev/documentation/material_ui/latest/material_ui/SearchBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field while the list under it gets shorter. Where a design system folds the field into a button, Enter opens it.
- **Screen readers.** Say in words how many matches there are, and that there are none.
- **Direction and type.** The field’s icon stands at the reading start.
