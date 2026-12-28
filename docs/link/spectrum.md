# Link in Adobe Spectrum

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/spectrum.md) for something that happens on this screen.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read the guide

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => SpectrumLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      SpectrumPageRoute<void>(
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
                SpectrumLink(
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
  const SpectrumApp(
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

API: [SpectrumLink](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumLink-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the link and press Enter. The destination has its own return link.
- **Screen readers.** Read the destination name before following the link. At the destination, the guide text comes before the way back.
- **Direction and type.** Both screens keep the selected reading direction and text size. The destination text can wrap on a narrow page.
