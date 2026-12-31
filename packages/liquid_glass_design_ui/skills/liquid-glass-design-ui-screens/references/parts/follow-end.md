# Followed list: `GlassFollowEnd`

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [`GlassAnimatedRows`](animated-rows.md) for rows that come and go anywhere in a list.
- [`GlassRefreshControl`](pull-to-refresh.md) for news people ask for themselves.

## How it is made

`GlassFollowEnd(…)`

- `required ScrollController controller`: The scroll controller of the list.
- `required Widget child`: The list.
- `int newCount = 0`: How many rows came while the user was elsewhere in the list.
- `GlobalKey<State<StatefulWidget>>? keepInView`: The key of a row that new rows don't push out of the view, such as the last question of a chat; null: the end is always followed.
- `ValueChanged<bool>? onFollowingChanged`: Called when the list lets go of its end, and when it follows again.
- `String? semanticLabel`: What a screen reader calls the key; "Go to the newest", in the app's language, when null.
- `String Function(int)? newLabel`: The words for a count of new rows; "3 new", in the app's language, when null.
- `AlignmentGeometry alignment = Alignment.bottomCenter`: Where the button is over the list.
- `EdgeInsetsGeometry? margin`: How far the button is from the edges of the list.
- `Brightness? brightness`: Light or dark glass; the platform's when null.

Used with it: [`GlassButton`](button.md).

## Read messages as they come

Receive a message: the list moves up to show it. Scroll up and receive two more: the list stays where you read, and the button says how many are new. Press it to go back to the newest.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
            child: GlassFollowEnd(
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
          GlassButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}
```
