# Multi-select

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips.md) for a few filters above a list.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cupertino.md).

## Tag a draft

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntMultiSelect<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: What it holds.
- `onChanged`: Called with what it holds as a tag comes or goes; null turns it off.
- `options`: The choices.
- `search`: Finds the choices for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `displayStringForOption`: A choice's words; typing is matched with them.
- `onCreate`: Makes a choice of what was typed, or null to refuse it; without it only `options` can be taken.
- `maxCount`: The most it holds; any number when null.
- `separators`: The letters that end a tag, besides Enter.
- `labelText`: Its name, over it.
- `hintText`: What stands in it while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.

API: [AntMultiSelect](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
