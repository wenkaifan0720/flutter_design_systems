# Search field in Cupertino (Flutter)

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/cupertino.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/cupertino.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cupertino.md) for an answer that is kept.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Find a title

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoSearchTextField(
          placeholder: 'Search titles',
          onChanged: (value) =>
              setState(() => query = value.trim().toLowerCase()),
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
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: FindTitle())),
  ),
);
```

## Parameters

- `controller`: Holds and edits the query.
- `placeholder`: The placeholder shown while the field is empty.
- `onChanged`: Called with the query after each edit, and with an empty one when it is cleared.
- `onSubmitted`: Called with the query when the user submits it.
- `onSuffixTap`: Replaces the clear button's default of emptying the field.
- `suffixMode`: When the clear button shows.

API: [CupertinoSearchTextField](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoSearchTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field while the list under it gets shorter. Where a design system folds the field into a button, Enter opens it.
- **Screen readers.** Say in words how many matches there are, and that there are none.
- **Direction and type.** The field’s icon stands at the reading start.
