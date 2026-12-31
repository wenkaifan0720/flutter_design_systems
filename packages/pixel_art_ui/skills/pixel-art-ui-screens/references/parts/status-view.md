# Status view: `PixelStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`PixelBanner`](banner.md) when the rest can still be used.
- [`PixelWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`PixelStatusView(…)`

- `required Widget title`: The title.
- `Widget? message`: What to do about it.
- `PixelIconData? icon`: The icon; that of the `tone` when null.
- `PixelTone? tone`: What it means, which gives the icon its colour; null for grey.
- `List<Widget> actions = const []`: The buttons, in order.
- `bool compact = false`: Whether it is smaller, such as for a card.

## Its pieces

`PixelTone`: `info`, `success`, `warning`, `danger`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});

  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? PixelStatusView(
            tone: PixelTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              PixelButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const PixelGapY(6),
              PixelButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
