# Multi-select in Streamline

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/streamline.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/streamline.md) for a few filters above a list.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Tag a draft

A press on a row checks or clears it, and the list stays open until Escape or a press outside.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});

  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  static const options = ['Work', 'Home', 'Travel'];
  Set<String> labels = {'Work'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreamlineMultiSelect<String>(
          label: 'Labels',
          hintText: 'No labels',
          items: [
            for (final o in options) StreamlineSelectItem(value: o, label: o),
          ],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const SizedBox(height: 12),
        Text(
          labels.isEmpty
              ? 'No labels'
              : 'Draft labels: ${options.where(labels.contains).join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `items`: The options, in order.
- `values`: The chosen values.
- `onChanged`: Called with the new set of values; null disables the select.
- `label`: The label above it.
- `hintText`: Shown while nothing is chosen.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.

API: [StreamlineMultiSelect](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
