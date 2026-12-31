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
- `options`: The options that are suggested while the user types.
- `search`: Finds the suggestions for a text, in place of filtering `options`.
- `onCreate`: Makes a value from typed text, or returns null to refuse it.
- `displayStringForOption`: The text of a value; its `toString` when null.
- `isOptionEnabled`: Whether a suggestion can be chosen; null means that all can.
- `maxTags`: The most tags; null has no limit.
- `debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while there are no tags.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; `labelText` when null.
- `style`: Its style, over `LacquerThemeData.textFieldStyle`.

API: [LacquerTagInput](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
