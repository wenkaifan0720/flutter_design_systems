# Followed list: `GlossFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`GlossAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`GlossScrollArea`](scroll-area.md) for a list that stays as it is.
- [`GlossPullToRefresh`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`GlossFollowEnd(…)`

- `required ScrollController controller`: The controller of `child`.
- `required Widget child`: A vertical scroll view on `controller`, its newest row last.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that stays in view, such as the last question in a chat; null always follows the end.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button stands over the list.
- `int newCount = 0`: How many rows were added since the reader scrolled away; 0 shows no number.
- `ValueChanged<bool>? onFollowingChanged`: Called when the list stops following its end, and when it starts again.
- `String? semanticLabel`: The name of the button for a screen reader; "Go to the newest" in the app's language when null.
- `String Function(int)? newLabel`: Writes the text of the button for a number of new rows, such as "3 new"; null writes that in the app's language.

Used with it: [`GlossButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
            child: GlossFollowEnd(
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
          GlossButton.filled(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```
