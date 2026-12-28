# Link in WeUI

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/weui.md) for something that happens on this screen.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Read the guide

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => WeLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      WePageRoute<void>(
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
                WeLink(
                  child: const Text('Back to library'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called on a press; null turns it off.
- `child`: The words.
- `focusNode`: Its focus; its own when null.
- `autofocus`: Whether it takes the focus when the page opens.
- `semanticLabel`: What a screen reader says in place of the words.

API: [WeLink](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
