# Search field in Adobe Spectrum

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/spectrum.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette/spectrum.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/spectrum.md) for an answer that is kept.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Find a title

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumSearchField(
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
  const SpectrumApp(
    home: Center(child: FindTitle()),
  ),
);
```

## Parameters

- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `semanticLabel`: The name for a screen reader; `labelText` when null, or "Search" in the app's language without one.
- `onChanged`: Called with the text when it changes, also when it is cleared.
- `onSubmitted`: Called with the text when Enter is pressed.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when it first appears.

API: [SpectrumSearchField](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSearchField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field while the list under it gets shorter. Where a design system folds the field into a button, Enter opens it.
- **Screen readers.** Say in words how many matches there are, and that there are none.
- **Direction and type.** The field’s icon stands at the reading start.
