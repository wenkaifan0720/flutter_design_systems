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

- `values`: The tags.
- `onChanged`: Called with the new tags.
- `options`: What it offers.
- `onCreate`: Makes a tag of typed text; null takes options only.
- `displayStringForOption`: A tag's label.
- `optionBuilder`: What an option's row shows, in place of its text; the text still filters the list and name the option to a screen reader.
- `labelText`: The label above it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: Text shown while no text is typed.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `maxTags`: The most tags it takes.
- `focusNode`: Its focus node.
- `style`: Overrides for the field, over `CarbonThemeData.tagInputStyle` (then `CarbonThemeData.textFieldStyle`), for its state: its fill, overlay, line, outline, shadows, padding and size, as `CarbonTextField.style` reads them, and the typed text (`RawStyle.foregroundColor`, `RawStyle.textStyle`).
- `menuStyle`: Overrides for the list it opens, over `CarbonThemeData.menuStyle`, as `CarbonSelect.menuStyle` reads them.

API: [CarbonTagInput](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field, type to narrow the options and use the keyboard to choose a match. The field’s selected labels can also be removed.
- **Screen readers.** Read the names of the selected labels and the available choices. The summary lists the labels still attached to the draft.
- **Direction and type.** Add all three labels on a narrow page and switch direction. Try larger text to see how the selected labels share the space.
