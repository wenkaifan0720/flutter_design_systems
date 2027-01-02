# Multi-select in Windows 95

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/windows_95.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/windows_95.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/windows_95.md) for a few filters above a list.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Tag a draft

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95TagInput<String>(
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
  const Win95App(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The values that are chosen.
- `onChanged`: Called with the values after each change.
- `options`: What can be chosen.
- `search`: Finds the options for a text, perhaps on a server, instead of `options`.
- `debounceDuration`: How long the typing must rest before `search` is called.
- `displayStringForOption`: The text for a value.
- `onCreate`: Makes a value of a text that isn't among the options.
- `maxTags`: The most values that can be chosen; null for any number.
- `separators`: What ends a value while the user types or pastes, besides Return.
- `controller`: The text that is being typed; null lets the field keep it.
- `labelText`: The label above the field.
- `hintText`: What the field shows when nothing is chosen.
- `helperText`: What helps to choose, in small letters under the field.
- `errorText`: What is wrong with the values, in red under the field.
- `enabled`: Whether the field can be used.

API: [Win95TagInput](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95TagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
