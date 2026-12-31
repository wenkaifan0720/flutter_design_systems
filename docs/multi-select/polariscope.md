# Multi-select in Polariscope

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/polariscope.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/polariscope.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/polariscope.md) for a few filters above a list.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Tag a draft

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTagInput<String>(
          label: 'Labels',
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
  const PolariscopeApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The tags.
- `onChanged`: Called with the new list of tags.
- `options`: The options that are suggested while the user types.
- `displayStringForOption`: The text of a tag or an option.
- `onCreate`: Makes a tag of the typed text.
- `maxTags`: The most tags it holds.
- `separators`: The characters that end a tag, besides Enter.
- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `label`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `enabled`: Whether it can be used.

API: [PolariscopeTagInput](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
