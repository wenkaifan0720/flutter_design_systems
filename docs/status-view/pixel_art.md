# Status view in Pixel

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/pixel_art.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/pixel_art.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/pixel_art.md) for one piece of work among others.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Retry a file list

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

void main() => runApp(
  const PixelApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: Its headline.
- `tone`: What it shows: info, success, warning or danger; none for a plain state.
- `message`: More text.
- `icon`: A glyph in place of the tone's own.
- `actions`: What to do about it: keys.
- `compact`: Whether it sits in a row, for a narrow slot.

API: [PixelStatusView](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
