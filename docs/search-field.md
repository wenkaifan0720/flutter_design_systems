# Search field

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for an answer that is kept.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cupertino.md).

## Find a title

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceSearchField(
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
  const ApplianceApp(
    home: Center(child: FindTitle()),
  ),
);
```

## Parameters

- `hintText`: Prompt shown before a query is entered.
- `onChanged`: Filters the titles as the query changes.

API: [ApplianceSearchField](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceSearchField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to search. If the look shows a search entry, activate it to reach the editor, then type. The list filters as you edit, so you can keep your place in the field.
- **Screen readers.** Read past the editable query to reach the matching titles. A query with no matches shows an explicit empty result.
- **Direction and type.** Try RTL and large text to inspect the search affordance and the wrapping titles.
