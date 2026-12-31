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

- `values`: The values.
- `onChanged`: Called with all the values when a tag is added or removed.
- `options`: The options that are suggested while the user types.
- `displayStringForOption`: The label of a value, which is also what the typed text is compared with.
- `onCreate`: Makes a value from the typed text; null when the text isn't good.
- `maxTags`: The most tags; null for any number.
- `separators`: The characters that end a tag, besides Enter.
- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `enabled`: Whether it can be used.
- `required`: Whether it must be filled in.
- `search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `tagStyle`: The style of the tags, over `foregroundColor`, `textStyle` and `iconColor` of `WeThemeData.chipStyle`.
- `menuStyle`: The style of the list, over `WeThemeData.menuStyle`.

API: [WeTagInput](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
