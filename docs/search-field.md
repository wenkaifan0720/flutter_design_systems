# Search field

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for an answer that is kept.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cupertino.md).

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

- `controller`: Its text; its own when null.
- `hintText`: Words in the empty field.
- `labelText`: Its name, over it.
- `semanticLabel`: Its name for a screen reader, where no `labelText` shows one; "Search" in the reader's language when null.
- `allowClear`: Whether a cross empties it.
- `showButton`: Whether a computer's has a button at its end; without one a glass stands before the words.
- `enterButton`: Whether that button is filled with the main colour.
- `onChanged`: Called with the text as it changes.
- `onSubmitted`: Called with the text on Enter and by the button.
- `enabled`: Whether it can be used.

API: [AntSearch](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSearch-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to search. If the look shows a search entry, activate it to reach the editor, then type. The list filters as you edit, so you can keep your place in the field.
- **Screen readers.** Read past the editable query to reach the matching titles. A query with no matches shows an explicit empty result.
- **Direction and type.** Try RTL and large text to inspect the search affordance and the wrapping titles.
