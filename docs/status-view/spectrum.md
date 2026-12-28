# Status view in Adobe Spectrum

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [Empty state](https://wenkaifan0720.github.io/flutter_design_systems/docs/empty-state/spectrum.md) for a list with nothing in it yet.
- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/spectrum.md) when the rest can still be used.
- [Work mark](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/spectrum.md) for one piece of work among others.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Retry a file list

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        ? SpectrumIllustratedMessage(
            illustration: const SpectrumIllustration(
              SpectrumIllustrations.alertNotice,
            ),
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              SpectrumButton(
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
              SpectrumButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: RetryFileList()),
  ),
);
```

## Parameters

- `title`: What happened, in a few words.
- `message`: What to do next.
- `illustration`: The picture above the words, usually a `SpectrumIllustration`.
- `actions`: Buttons under the message.
- `size`: How large the picture and the words are.
- `direction`: The picture above the words, or beside them.

API: [SpectrumIllustratedMessage](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumIllustratedMessage-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the retry action and activate it. The recovered list includes a reset action.
- **Screen readers.** Read the failure heading, the reason and the retry action in order. After retrying, read the item that replaced them.
- **Direction and type.** The message follows reading direction and can occupy more lines at larger text sizes.
