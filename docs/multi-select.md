# Multi-select

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips.md) for a few filters above a list.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cupertino.md).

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

- `values`: The values.
- `onChanged`: Called with the new values when a tag is added or deleted; null disables it.
- `options`: The options, in order.
- `search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `displayStringForOption`: The label of an option.
- `onCreate`: Makes a value from the typed text; null when the text isn't good.
- `maxCount`: How many values it can have; null for no limit.
- `separators`: The characters that end a tag, besides Enter.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.

API: [AntMultiSelect](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
