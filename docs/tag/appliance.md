# Tag in Appliance

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/appliance.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/appliance.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/appliance.md) for a state of the whole page.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Label a draft

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTag(
          Text(published ? 'Published' : 'Draft'),
          tone: published ? ApplianceTagTone.ready : ApplianceTagTone.neutral,
        ),
        const SizedBox(height: 12),
        ApplianceButton(
          child: Text(published ? 'Return to draft' : 'Publish'),
          onPressed: () => setState(() => published = !published),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The label: a `Text`, shown in capitals, or any widget.
- `tone`: What it says, which sets its light.
- `style`: Its style, over `ApplianceThemeData.tagStyle`.

API: [ApplianceTag](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceTag-class.html)

## Shared behaviour

- **Keyboard and focus.** A tag is a label and takes no focus.
- **Screen readers.** It is read as the words it shows. Say the state in words: colour alone doesn’t.
- **Direction and type.** It follows the reading direction and grows with larger text.
