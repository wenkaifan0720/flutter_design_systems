# Link: `Win95Link`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`Win95Button`](button.md) for something that happens on this screen.

## How it is made

`Win95Link(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader; the text when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `required Widget child`: The text, in one line.

Used with it: [`Win95PageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => Win95Link(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      Win95PageRoute<void>(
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
                Win95Link(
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
```
