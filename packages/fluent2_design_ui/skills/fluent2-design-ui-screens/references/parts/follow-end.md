# Followed list: `Fluent2FollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`Fluent2AnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`Fluent2ScrollArea`](scroll-area.md) for a list that stays as it is.
- [`Fluent2RefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`Fluent2FollowEnd(…)`

- `required ScrollController controller`: The scroll controller of `child`.
- `required Widget child`: A vertical list that uses `controller`, with the newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that stays in view while the list follows, such as the last question in a chat, so that a long answer can be read from its start.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button is.
- `int newCount = 0`: How many rows are new since the user scrolled up, shown on the button; 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called with false when the user leaves the end, and with true when the list follows it again.
- `String? semanticLabel`: The name of the button for a screen reader; one in the app's language when null.
- `String Function(int)? newLabel`: The text on the button for a number of new rows; one in the app's language when null.

Used with it: [`Fluent2Button`](button.md), [`Fluent2ButtonAppearance`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  final scroll = ScrollController();
  int messages = 12, seen = 12;
  bool atEnd = true;

  @override
  void dispose() {
    scroll.dispose();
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
          SizedBox(
            height: 180,
            child: Fluent2FollowEnd(
              controller: scroll,
              newCount: atEnd ? 0 : messages - seen,
              onFollowingChanged: (following) => setState(() {
                atEnd = following;
                seen = messages;
              }),
              child: ListView.builder(
                controller: scroll,
                itemCount: messages,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('Message ${i + 1}'),
                ),
              ),
            ),
          ),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```
