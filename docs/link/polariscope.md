# Link in Polariscope

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md) for something that happens on this screen.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Read the guide

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => PolariscopeLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      PolariscopePageRoute<void>(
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
                PolariscopeLink(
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
  const PolariscopeApp(
    home: Center(child: ReadGuide()),
  ),
);
```

## Parameters

- `onPressed`: Called when pressed; null disables it.
- `child`: The text.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.
- `semanticLabel`: The name for a screen reader; the text when null.

API: [PolariscopeLink](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter follows it.
- **Screen readers.** It is read as a link. Let its words say where it leads: "here" says nothing.
- **Direction and type.** It follows the reading direction and wraps with the text round it.
