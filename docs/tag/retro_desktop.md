# Tag in Retro Desktop

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [Count badge](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/retro_desktop.md) for a number.
- [Chips](https://wenkaifan0720.github.io/flutter_design_systems/docs/chips/retro_desktop.md) for a filter people press.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/retro_desktop.md) for a state of the whole page.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Label a draft

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RetroDesktopTag(
            Text(published ? 'Published' : 'Draft'),
            icon: Icon(RetroDesktopGlyphs.tag),
          ),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(published ? 'Return to draft' : 'Publish'),
            onPressed: () => setState(() => published = !published),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: LabelDraft()),
  ),
);
```

## Parameters

- `label`: The text on the tag.
- `icon`: An icon before them.

API: [RetroDesktopTag](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Publish or Return to draft. The status tag itself is a label.
- **Screen readers.** Read Draft or Published before and after using the action. Both states have distinct words.
- **Direction and type.** The tag follows the surrounding reading direction. Try the longer Published label at the larger text size.
