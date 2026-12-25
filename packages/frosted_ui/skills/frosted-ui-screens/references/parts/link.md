# Link: `FrostedLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`FrostedButton`](button.md) for something that happens on this screen.

## How it is made

`FrostedLink(text, …)`

- `String text`: Destination name shown to the reader.
- `required String link`: The text of `text` that are the link.
- `required VoidCallback? onPressed`: Opens the guide or returns to the library.
- `Key? linkKey`: A key for the link, where a tap lands: an app's walk names it by it.
- `TextAlign textAlign = TextAlign.start`: How the text aligns across their lines.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`FrostedPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => FrostedLink(
    'Reading guide',
    link: 'Reading guide',
    onPressed: () => Navigator.of(context).push<void>(
      FrostedPageRoute<void>(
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
                FrostedLink(
                  'Back to library',
                  link: 'Back to library',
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
