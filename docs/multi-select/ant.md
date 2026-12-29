# Multi-select in Ant Design

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/ant.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ant.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/ant.md) for a few filters above a list.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Tag a draft

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMultiSelect<String>(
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
  const AntApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: What it holds.
- `onChanged`: Called with what it holds as a tag comes or goes; null turns it off.
- `options`: The choices.
- `search`: Finds the choices for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `displayStringForOption`: A choice's words; typing is matched with them.
- `onCreate`: Makes a choice of what was typed, or null to refuse it; without it only `options` can be taken.
- `maxCount`: The most it holds; any number when null.
- `separators`: The letters that end a tag, besides Enter.
- `labelText`: Its name, over it.
- `hintText`: What stands in it while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.

API: [AntMultiSelect](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntMultiSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field. Typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
