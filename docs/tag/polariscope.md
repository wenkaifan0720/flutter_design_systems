# Tag in Polariscope

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/polariscope.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/polariscope.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/polariscope.md) for a state of the whole page.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Label a draft

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class LabelDraft extends StatefulWidget {
  const LabelDraft({super.key});
  @override
  State<LabelDraft> createState() => _LabelDraftState();
}

class _LabelDraftState extends State<LabelDraft> {
  bool published = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PolariscopeTag(
          label: published ? 'Published' : 'Draft',
          tone: published ? PolariscopeTone.success : PolariscopeTone.neutral,
        ),
        const SizedBox(height: 12),
        PolariscopeButton(
          onPressed: () => setState(() => published = !published),
          child: Text(published ? 'Return to draft' : 'Publish'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The tag's words.
- `tone`: A dot of status ink before the words: neutral shows none.
- `icon`: A glyph before the words.
- `onDeleted`: Shows a remove key; called when it is pressed.

API: [PolariscopeTag](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
