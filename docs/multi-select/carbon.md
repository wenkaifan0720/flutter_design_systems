# Multi-select in IBM Carbon

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/carbon.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/carbon.md) for a few filters above a list.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Tag a draft

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonTagInput<String>(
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
  const CarbonApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `values`: The values that are chosen.
- `onChanged`: Called with the new values.
- `options`: The options.
- `onCreate`: Makes a value from a typed text; null allows only the `options`.
- `displayStringForOption`: The text of a value.
- `optionBuilder`: Builds what the list shows for an option, in place of its text.
- `search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `debounceDuration`: How long typing must pause before `search` runs; null runs it at once.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `semanticLabel`: The name for a screen reader; null uses `labelText`.
- `hintText`: Shown while it is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `maxTags`: How many tags are allowed; null for no limit.
- `focusNode`: The focus node; null creates one.
- `style`: The style of the field, over `CarbonThemeData.tagInputStyle` and `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.
- `menuStyle`: The style of the list, over `CarbonThemeData.menuStyle`, as `CarbonSelect.menuStyle`.

API: [CarbonTagInput](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
