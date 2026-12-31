# Arriving text in Adobe Spectrum

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton/spectrum.md) while nothing has come yet.
- [Chat bubble](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/spectrum.md) for a message that arrives whole.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Read live captions

New words fade in where they stand.

```dart
import 'dart:async';
import 'dart:math';

import 'package:spectrum_ui/spectrum_ui.dart';

class ReadCaptions extends StatefulWidget {
  const ReadCaptions({super.key});
  @override
  State<ReadCaptions> createState() => _ReadCaptionsState();
}

class _ReadCaptionsState extends State<ReadCaptions> {
  static const words =
      'The ferry leaves from pier four at ten past six. '
      'Please have your ticket ready, and keep to the left on the stairs.';
  Timer? speaker;
  int come = 0;

  void listen() {
    speaker?.cancel();
    setState(() => come = 0);
    speaker = Timer.periodic(const Duration(milliseconds: 160), (speaker) {
      setState(() => come = min(come + 6, words.length));
      if (come == words.length) speaker.cancel();
    });
  }

  @override
  void dispose() {
    speaker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SpectrumArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          SpectrumButton(
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ReadCaptions()),
  ),
);
```

## Parameters

- `text`: The text so far.
- `done`: Whether the text is complete.
- `isNew`: Whether the first words fade in too, for a paragraph that follows another.
- `textStyle`: The text style, over the `DefaultTextStyle`.

API: [SpectrumArrivingText](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumArrivingText-class.html)

## Shared behaviour

- **Keyboard and focus.** The text takes no focus. Stopping it is up to a button beside it.
- **Screen readers.** The text can be read at any time. It does not announce itself word by word: let the page say when it begins and when it has ended.
- **Motion.** With Reduce Motion the words are there at once.
- **Direction and type.** Words come in from the side reading starts. Give each paragraph a part of its own, so a finished one is never laid out again.
