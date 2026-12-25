# Link in Retro Desktop

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/retro_desktop.md) for something that happens on this screen.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read the guide

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopLink(
      Text('Reading guide'),
      onPressed: () => Navigator.of(context).push<void>(
        RetroDesktopPageRoute<void>(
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
                  RetroDesktopLink(
                    Text('Back to library'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `label`: Destination name shown to the reader.
- `onPressed`: Opens the guide or returns to the library.

API: [RetroDesktopLink](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
