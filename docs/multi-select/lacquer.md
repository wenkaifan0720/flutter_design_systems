# Multi-select in Art Deco

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/lacquer.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/lacquer.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/lacquer.md) for a few filters above a list.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Tag a draft

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          displayStringForOption: (name) => name,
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
  const LacquerApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The tags, in order.
- `onChanged`: Called with the new tags; a disabled input ignores it.
- `options`: Suggestions, filtered by the text typed.
- `search`: Finds the suggestions for a query itself.
- `onCreate`: Makes a tag of typed text, or null to refuse them; null: only suggestions become tags.
- `displayStringForOption`: A value's text; null: its `toString`.
- `isOptionEnabled`: Whether a suggestion can be taken; null: all can.
- `maxTags`: The most tags it holds; null: any.
- `debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `controller`: The line's text, when the caller reads or sets them.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it holds no tag.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `enabled`: Whether it takes input.
- `semanticLabel`: Its name to a screen reader; null: `labelText`.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`: `backgroundColor` the field.

API: [LacquerTagInput](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
