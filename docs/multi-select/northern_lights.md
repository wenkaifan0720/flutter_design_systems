# Multi-select in Northern Lights

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/northern_lights.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/northern_lights.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/northern_lights.md) for a few filters above a list.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Tag a draft

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraTagInput<String>(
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
  const AuroraApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The values.
- `onChanged`: Called with the new values when a tag is added or removed.
- `options`: The options that typing finds.
- `search`: Finds the options for what is typed, such as on a server, in place of `options`.
- `debounceDuration`: How long to wait after the last letter before `search` is called; null calls it at every letter.
- `displayStringForOption`: The text of a value.
- `onCreate`: Makes a value from what was typed, or returns null if it can't be one.
- `maxTags`: The greatest number of tags; null for no limit.
- `separators`: The characters that end a tag, besides Enter.
- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `enabled`: Whether it can be used.

API: [AuroraTagInput](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
