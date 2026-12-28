# Multi-select in WeUI

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/weui.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/weui.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/weui.md) for a few filters above a list.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Tag a draft

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTagInput<String>(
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
  const WeApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: What it holds.
- `onChanged`: Called with what it holds as a tag comes or goes.
- `options`: What typing suggests.
- `displayStringForOption`: The words of a choice; typing is matched with them.
- `onCreate`: Makes a choice of what was typed, or null to refuse it; without it only `options` can be taken.
- `maxTags`: The most tags it takes; null: any number.
- `separators`: The letters that end a tag, besides Enter.
- `controller`: Its text; its own when null.
- `focusNode`: Its focus; its own when null.
- `labelText`: Its name, before what is in it.
- `hintText`: Words in the empty field.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `enabled`: Whether it can be used.
- `required`: Whether it has to be filled in.
- `search`: Finds the suggestions for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `tagStyle`: The tags' look over `WeThemeData.chipStyle`: the grounds and the words.
- `menuStyle`: The list's look over `WeThemeData.menuStyle`.

API: [WeTagInput](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
