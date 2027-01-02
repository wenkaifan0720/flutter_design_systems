# Arriving text: `Win95ArrivingText`

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [`Win95Skeleton`](skeleton.md) while nothing has come yet.
- [`Win95ChatBubble`](chat-bubble.md) for a message that arrives whole.

## How it is made

`Win95ArrivingText(text, …)`

- `String text`: The text so far.
- `required bool done`: Whether all of it has come.
- `bool isNew = false`: Whether what is there at first comes in as well.
- `TextStyle? textStyle`: The type, over that of the text around it.

`Win95ArrivingText.rich(…)`: Creates a text with several styles of which more comes until it is `done`. Also takes `InlineSpan span`. Without `text`.

Used with it: [`Win95Button`](button.md).

## Read live captions

Press Listen and read along. A word appears once it is whole, and the lines above it stay where they are.

```dart
import 'dart:async';
import 'dart:math';

import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95ArrivingText(
            words.substring(0, come),
            done: come == words.length,
          ),
          Win95Button(
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}
```
