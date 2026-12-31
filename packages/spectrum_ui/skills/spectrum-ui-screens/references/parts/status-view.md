# Status view: `SpectrumIllustratedMessage`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`SpectrumInlineAlert`](banner.md) when the rest can still be used.
- [`SpectrumWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`SpectrumIllustratedMessage(…)`

- `required Widget title`: The title.
- `Widget? message`: A short text under the title.
- `Widget? illustration`: The picture, usually a `SpectrumIllustration`, which gets its size from the message.
- `List<Widget> actions = const []`: Buttons under the text.
- `SpectrumSize size = SpectrumSize.m`: The size.
- `Axis direction = Axis.vertical`: Whether the picture is above the texts or before them.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md), [`SpectrumIllustration`](page.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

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
```
