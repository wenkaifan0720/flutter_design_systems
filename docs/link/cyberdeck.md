# Link in Cyberdeck

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cyberdeck.md) for something that happens on this screen.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Read the guide

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckLink(
    label: Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      CyberdeckPageRoute<void>(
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
                CyberdeckLink(
                  label: Text('Back to library'),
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
  const CyberdeckApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `label`: Visible link text.
- `onPressed`: Called when activated; null disables the link.
- `icon`: Optional trailing icon.
- `style`: Overrides, over `CyberdeckThemeData.textButtonStyle`.
- `focusNode`: Optional focus node.
- `autofocus`: Whether to take focus when mounted.

API: [CyberdeckLink](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
