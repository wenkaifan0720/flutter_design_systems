# Link in Liquid Glass

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md) for something that happens on this screen.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read the guide

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => GlassLink(
    onPressed: () => Navigator.of(context).push<void>(
      GlassPageRoute<void>(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Borrow a book for up to three weeks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                GlassLink(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to library'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    child: const Text('Reading guide'),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called after a tap, Enter or Space.
- `child`: Its words, usually a `Text` with no colour of its own.
- `style`: The style of its words, under the link's colour and line; the `DefaultTextStyle`'s when null.
- `semanticLabel`: Where it goes, as a screen reader says it; its words when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [GlassLink](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
