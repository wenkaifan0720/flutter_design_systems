# Followed list in Material 3 Expressive

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/material_expressive.md) for rows that come and go anywhere in a list.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/material_expressive.md) for a list that stays as it is.
- [Pull to refresh](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/material_expressive.md) for news people ask for themselves.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read messages as they come

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
            child: ExpressiveFollowEnd(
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
          ExpressiveFilledButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `controller`: The scroll controller of the list.
- `newCount`: How many rows came while the reader was elsewhere.
- `onFollowingChanged`: Receives whether the list follows its end.
- `child`: The list.

API: [ExpressiveFollowEnd](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveFollowEnd-class.html)

## Shared behaviour

- **Keyboard and focus.** Scrolling with the keys lets go of the end as the wheel, a finger or the scroll bar does. The button is a Tab stop while it shows.
- **Screen readers.** The button says "Go to the newest", or how many rows are new.
- **Long answers.** In a chat, give `keepInView` the key of the last question: the list then stands still once that question is at the top, so a long answer is read from its start.
- **The button's place.** It stands in the middle of the list's foot. Where the last row has buttons of its own, `alignment: AlignmentDirectional.bottomEnd` moves it to the side.
- **Motion.** With Reduce Motion the list is at its new end at once.
- **Direction and type.** Selecting text also keeps the list where it is, so what is being read or copied never moves.
