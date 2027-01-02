# Link: `MacOs9Link`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`MacOs9Button`](button.md) for something that happens on this screen.

## How it is made

`MacOs9Link(…)`

- `required VoidCallback? onPressed`: Called with a press.
- `required Widget child`: The text, usually a `Text`.
- `String? semanticLabel`: What screen readers say instead of the text.
- `FocusNode? focusNode`: The focus of the link.
- `bool autofocus = false`: Whether it takes the focus when it appears.
- `WidgetStatesController? statesController`: Tells an app the states of the link.

Used with it: [`MacOs9PageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => MacOs9Link(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      MacOs9PageRoute<void>(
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
                MacOs9Link(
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
