# Followed list in Liquid Glass

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows/liquid_glass.md) for rows that come and go anywhere in a list.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area/liquid_glass.md) for a list that stays as it is.
- [Pull to refresh](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh/liquid_glass.md) for news people ask for themselves.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Read messages as they come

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

void main() => runApp(
  const GlassApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `controller`: The scroll controller of the list.
- `newCount`: How many rows came while the user was elsewhere in the list.
- `onFollowingChanged`: Called when the list lets go of its end, and when it follows again.
- `keepInView`: The key of a row that new rows don't push out of the view, such as the last question of a chat; null: the end is always followed.
- `alignment`: Where the button is over the list.
- `margin`: How far the button is from the edges of the list.
- `child`: The list.

API: [GlassFollowEnd](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassFollowEnd-class.html)

## Shared behaviour

- **Keyboard and focus.** Scrolling with the keys lets go of the end as the wheel, a finger or the scroll bar does. The button is a Tab stop while it shows.
- **Screen readers.** The button says "Go to the newest", or how many rows are new.
- **Long answers.** With the last question of a chat in `keepInView`, the list stands still once that question is at the top.
- **The button's place.** Where the last row has buttons of its own, `alignment: AlignmentDirectional.bottomEnd` moves it to the side.
- **Motion.** With Reduce Motion the list is at its new end at once.
- **Selecting text.** The list also stays where it is while somebody selects text in it.
