# Search field in HyperOS

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/hyper.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/hyper.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hyper.md) for an answer that is kept.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Find a title

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperSearchField(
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
  const HyperApp(
    home: Center(child: FindTitle()),
  ),
);
```

## Parameters

- `controller`: The controller of the text. By default the field has its own.
- `focusNode`: The focus node of the field.
- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `semanticLabel`: The name of the field for a screen reader. Without a label it is "Search".
- `onChanged`: Called with the text as it changes. The text is empty when it is cleared.
- `onSubmitted`: Called when the search key on the keyboard is pressed.
- `enabled`: Whether the field can be used.
- `autofocus`: Whether it takes the focus when it appears.
- `style`: The levers for this field: `corners: 0` makes it square.

API: [HyperSearchField](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSearchField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to search. If the look shows a search entry, activate it to reach the editor, then type. The list filters as you edit, so you can keep your place in the field.
- **Screen readers.** Read past the editable query to reach the matching titles. A query with no matches shows an explicit empty result.
- **Direction and type.** Try RTL and large text to inspect the search affordance and the wrapping titles.
