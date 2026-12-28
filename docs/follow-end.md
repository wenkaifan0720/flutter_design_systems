# Followed list

A followed list stays at its newest row while rows come in, and lets go as soon as the reader looks elsewhere in it. A button then leads back and counts what is new.

**Use it** for rows that keep coming at the end, such as a chat or a log.

**Use instead:**

- [Animated rows](https://wenkaifan0720.github.io/flutter_design_systems/docs/animated-rows.md) for rows that come and go anywhere in a list.
- [Scroll area](https://wenkaifan0720.github.io/flutter_design_systems/docs/scroll-area.md) for a list that stays as it is.
- [Pull to refresh](https://wenkaifan0720.github.io/flutter_design_systems/docs/pull-to-refresh.md) for news people ask for themselves.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end/cupertino.md).

## Read messages as they come

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
            child: AntFollowEnd(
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
          AntButton(
            onPressed: () => setState(() => messages++),
            child: const Text('Receive a message'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadMessages()),
  ),
);
```

## Parameters

- `controller`: The controller `child` scrolls on.
- `child`: Any vertical scroll view on `controller`, its newest row last.
- `keepInView`: The key of the row that following doesn't push out of the view, the last question of a chat; the next question's key follows anew. Null: the list always follows its end, as a log or a feed does.
- `alignment`: Where the button stands over the list, as far from every edge. At `AlignmentDirectional.bottomEnd` it leaves the middle free, for rows with buttons of their own.
- `newCount`: How many rows came since the reader let go of the end (`onFollowingChanged`); 0 shows no count.
- `onFollowingChanged`: Told when the list lets go of its end, and when it follows again.

API: [AntFollowEnd](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntFollowEnd-class.html)

## Shared behaviour

- **Keyboard and focus.** Scrolling with the keys lets go of the end as the wheel, a finger or the scroll bar does. The button is a Tab stop while it shows.
- **Screen readers.** The button says "Go to the newest", or how many rows are new.
- **Long answers.** In a chat, give `keepInView` the key of the last question: the list then stands still once that question is at the top, so a long answer is read from its start.
- **The button's place.** It stands in the middle of the list's foot. Where the last row has buttons of its own, `alignment: AlignmentDirectional.bottomEnd` moves it to the side.
- **Motion.** With Reduce Motion the list is at its new end at once.
- **Direction and type.** Selecting text also keeps the list where it is, so what is being read or copied never moves.
