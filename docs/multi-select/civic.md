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

- `values`: The selected options, in order.
- `onChanged`: Called with the selected options when one is added or removed.
- `options`: The options, in order.
- `labelText`: The label.
- `helperText`: The help text under the label.
- `deleteLabel`: What a screen reader says for removing an option; "Remove" in the app's language when null.

API: [CivicMultiSelect](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
