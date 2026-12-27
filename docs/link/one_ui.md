# Link in One UI

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/one_ui.md) for something that happens on this screen.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Read the guide

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => OneLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      OnePageRoute<void>(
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
                OneLink(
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
  const OneApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called when the link is pressed. Null disables it.
- `child`: The text of the link, usually a `Text`.
- `focusNode`: The focus node of the link.
- `autofocus`: Whether it takes the focus when it appears.
- `semanticLabel`: What a screen reader reads instead of the text.

API: [OneLink](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
