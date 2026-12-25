# Multi-select in Streamline

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/streamline.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/streamline.md) for a few filters above a list.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Tag a draft

Each row is a push-latch: a press, Space or Enter flips it and the list stays open; Escape or a press outside closes it.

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

- `items`: The choices, each a `StreamlineSelectItem`.
- `values`: The chosen values.
- `onChanged`: Called with the values chosen after a row flips; null turns it off.
- `label`: The engraved label above it.
- `hintText`: Shown while nothing is chosen.
- `helperText`: Help below it.
- `errorText`: What is wrong, below it; the red jewel lights.

API: [StreamlineMultiSelect](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
