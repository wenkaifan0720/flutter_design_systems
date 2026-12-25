# Multi-select in Civic

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/civic.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/civic.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/civic.md) for a few filters above a list.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Tag a draft

Type to narrow the answers; the arrow keys move through them and Enter adds one. Each chosen answer has its own remove button.

```dart
import 'package:civic_ui/civic_ui.dart';

class TagDraft extends StatefulWidget {
  const TagDraft({super.key});
  @override
  State<TagDraft> createState() => _TagDraftState();
}

class _TagDraftState extends State<TagDraft> {
  List<String> labels = ['Work'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicMultiSelect<String>(
        labelText: 'Labels',
        options: const ['Home', 'Travel', 'Work'],
        values: labels,
        onChanged: (next) => setState(() => labels = next),
      ),
      Text(labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The answers chosen, in order.
- `onChanged`: Receives the answers after one is added or removed.
- `options`: The answers offered; typing narrows them.
- `labelText`: Asks the question.
- `helperText`: Says more under the question.
- `deleteLabel`: Says the button that removes an answer.

API: [CivicMultiSelect](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
