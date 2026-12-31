# Arriving text: `Fluent2ArrivingText`

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [`Fluent2Skeleton`](skeleton.md) while nothing has come yet.
- [`Fluent2MessageBubble`](chat-bubble.md) for a message that arrives whole.

## How it is made

`Fluent2ArrivingText(text, …)`

- `String text`: The text so far.
- `required bool done`: Whether the text is complete.
- `bool isNew = false`: Whether the first words fade in too, as for the next paragraph of the same text.
- `TextStyle? textStyle`: The text style, over the `DefaultTextStyle`.

`Fluent2ArrivingText.rich(…)`: Shows `span`, the whole text so far, which can have several styles. Also takes `InlineSpan span`. Without `text`.

Used with it: [`Fluent2Button`](button.md), [`Fluent2ButtonAppearance`](button.md).

## Read live captions

Press Listen and read along. A word appears once it is whole, and the lines above it stay where they are.

```dart
import 'dart:async';
import 'dart:math';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2ArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}
```
