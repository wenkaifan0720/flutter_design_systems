# Multi-select in Pixel

A multi-select is a field that holds several answers from a list.

**Use it** for labels, people or other items from a list too long to show.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/pixel_art.md) for a few answers that can all be in view.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/pixel_art.md) for one answer.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/pixel_art.md) for a few filters above a list.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Tag a draft

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelTagInput<String>(
          labelText: 'Labels',
          options: const ['Work', 'Home', 'Travel'],
          values: labels,
          onChanged: (next) => setState(() => labels = next),
        ),
        const PixelGapY(6),
        PixelText(
          labels.isEmpty ? 'No labels' : 'Draft labels: ${labels.join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: TagDraft()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `options`: The options it suggests while the user types.
- `values`: The values, in order.
- `onChanged`: Called with the new tags.
- `onCreate`: Makes a value from the typed text, or returns null to refuse it.

API: [PixelTagInput](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTagInput-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field: typing narrows the list, and Enter adds the marked answer. Backspace in the empty field goes to the answers, and once more removes one. In the others the list is one of rows to check, without typing.
- **Screen readers.** Each answer is read with its name and can be removed.
- **Direction and type.** The answers run from the reading start and take more lines as they are added.
