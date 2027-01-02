# Followed list: `Win95FollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`Win95AnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`Win95ScrollArea`](scroll-area.md) for a list that stays as it is.
- [`Win95RefreshIndicator`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`Win95FollowEnd(…)`

- `required ScrollController controller`: The scroll position of the list.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that must not leave the view, such as the question that a long answer belongs to.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands.
- `int newCount = 0`: How many rows came since the user scrolled away.
- `String Function(int)? newLabel`: Writes `newCount`, if it isn't to be "3 new".
- `ValueChanged<bool>? onFollowingChanged`: Called when the list begins or ceases to stay at its end.
- `String? semanticLabel`: What a screen reader calls the button.
- `required Widget child`: The list.

Used with it: [`Win95Button`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
            child: Win95FollowEnd(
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
          Win95Button(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```
