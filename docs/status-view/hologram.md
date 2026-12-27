# Status view in Hologram

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/hologram.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hologram.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/hologram.md) for one piece of work among others.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Retry a file list

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        ? HologramStatusView(
            tone: HologramTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              HologramButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              HologramButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: What happened, in a few words.
- `message`: What to do about it.
- `tone`: Colours the ring and glyph: a failure in danger, a success in success.
- `icon`: Its glyph; the tone's when null.
- `actions`: Buttons under the words.
- `compact`: Whether it sits in a small place: a card or a list.

API: [HologramStatusView](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramStatusView-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
