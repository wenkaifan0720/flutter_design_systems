# Multi-select in Fluent

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/fluent2.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/fluent2.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/fluent2.md) for a few filters above a list.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Tag a draft

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2MultiSelect<String>(
          semanticLabel: 'Labels',
          options: const [
            Fluent2Option('Work', 'Work'),
            Fluent2Option('Home', 'Home'),
            Fluent2Option('Travel', 'Travel'),
          ],
          selected: labels,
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
  const Fluent2App(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader; when null, the surrounding form field's label.
- `options`: The options, in order.
- `selected`: The values of the chosen options, in the order they were chosen.
- `onChanged`: Called with the new values; null disables the field.

API: [Fluent2MultiSelect](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2MultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
