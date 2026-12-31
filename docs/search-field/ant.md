# Search field in Ant Design

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/ant.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/ant.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/ant.md) for an answer that is kept.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Find a title

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSearch(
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
  const AntApp(
    home: Center(child: FindTitle()),
  ),
);
```

## Parameters

- `controller`: The controller of the text; null creates one.
- `hintText`: Shown while it is empty.
- `labelText`: The label.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`; "Search" in the app's language when null.
- `allowClear`: Whether a button that deletes the text is shown when there is some.
- `showButton`: Whether it has a button at its end on a desktop.
- `enterButton`: Whether that button is in the main colour.
- `onChanged`: Called with the text when it changes.
- `onSubmitted`: Called with the text when Enter or the button is pressed.
- `enabled`: Whether it can be used.

API: [AntSearch](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSearch-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field while the list under it gets shorter. Where a design system folds the field into a button, Enter opens it.
- **Screen readers.** Say in words how many matches there are, and that there are none.
- **Direction and type.** The field’s icon stands at the reading start.
