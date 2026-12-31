# Multi-select in Hologram

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/hologram.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/hologram.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/hologram.md) for a few filters above a list.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Tag a draft

Where people can add new answers, use a `HologramTagInput`, which takes typed ones.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  Set<String> labels = {'Work'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramMultiSelect<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          labelOf: (label) => label,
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
  const HologramApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `options`: The options.
- `values`: The chosen options.
- `labelOf`: The text of an option.
- `onChanged`: Called with the chosen options after a change; null disables it.
- `labelText`: The label above it.
- `hintText`: Shown while nothing is chosen.
- `style`: The style of the field, over `HologramThemeData.multiSelectStyle` and then `HologramThemeData.textFieldStyle`.

API: [HologramMultiSelect](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
