# Search field

A search field narrows a list to what matches the words typed into it.

**Use it** for a list too long to look through.

**Use instead:**

- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox.md) for one answer in a form, from a long list.
- [Command palette](https://wenkaifan0720.github.io/flutter_design_systems/docs/command-palette.md) for finding a command by its name.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for an answer that is kept.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cupertino.md).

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
- **Direction and type.** The field’s icon is at the reading start.
