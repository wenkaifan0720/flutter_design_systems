# Tag: `RetroDesktopTag`

A tag is a word or two that says what state or kind an item is.

**Use it** beside an item, for a state such as Draft or Paid.

**Use instead:**

- [`RetroDesktopBadge`](badge.md) for a number.
- [`RetroDesktopChip`](chips.md) for a filter people press.
- [`RetroDesktopBanner`](banner.md) for a state of the whole page.

## How it is made

`RetroDesktopTag(label, …)`

- `Widget label`: The label.
- `Widget? icon`: The icon before it.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Label a draft

The tag says Draft. Publish the item, and the tag changes with it.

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
```
