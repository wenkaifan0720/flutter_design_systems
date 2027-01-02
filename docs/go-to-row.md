# Go to a row

A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built.

**Use it** for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough.

**Use instead:**

- [Followed list](https://wenkaifan0720.github.io/flutter_design_systems/docs/follow-end.md) for a list that stays at its newest row by itself.
- [Schedule](https://wenkaifan0720.github.io/flutter_design_systems/docs/schedule.md) for a calendar that goes to a day.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/go-to-row/cupertino.md).

## Open a chat at the first unread message

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class OpenChat extends StatefulWidget {
  const OpenChat({super.key});

  @override
  State<OpenChat> createState() => _OpenChatState();
}

class _OpenChatState extends State<OpenChat> {
  // 600 messages, of which the last 40 are unread.
  static const count = 600, firstUnread = 560;
  static const _texts = [
    'Are we still on for tonight?',
    'I booked the table for six.',
    'Yes, see you there.',
    'The 9:40 train is full. Shall we take the next one, or drive and be there '
        'by noon?',
    'Let us drive.',
  ];

  final rows = RawListController(initialIndex: firstUnread);

  @override
  void dispose() {
    rows.dispose();
    super.dispose();
  }

  Widget message(BuildContext context, int index) {
    final bubble = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: AntChatBubble(
        text: '${index + 1}. ${_texts[index % _texts.length]}',
        side: index % 5 == 2 ? AntChatSide.outgoing : AntChatSide.incoming,
      ),
    );
    if (index != firstUnread) return bubble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('40 unread messages', textAlign: TextAlign.center),
        bubble,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      spacing: 12,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              RawSliverList.builder(
                controller: rows,
                itemCount: count,
                itemBuilder: message,
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: rows,
          builder: (context, _) {
            final below = count - 1 - (rows.lastVisible ?? firstUnread);
            return AntButton(
              onPressed: below == 0
                  ? null
                  : () => rows.show(
                      count - 1,
                      duration: const Duration(milliseconds: 400),
                    ),
              child: Text(
                below == 0 ? 'No more messages' : '$below more below',
              ),
            );
          },
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: OpenChat()),
  ),
);
```

## Jump to what a search finds

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class FindStation extends StatefulWidget {
  const FindStation({super.key});

  @override
  State<FindStation> createState() => _FindStationState();
}

class _FindStationState extends State<FindStation> {
  // 2,000 stations, in no order that helps to find one.
  static const _places = ['Oak', 'River', 'Mill', 'Castle', 'Harbour', 'Ash'];
  static const _ends = ['Street', 'Bridge', 'Green', 'Park', 'Hill'];
  static final stations = [
    for (var i = 0; i < 2000; i++)
      '${_places[i * 7 % 6]} ${_ends[i * i % 5]} ${i + 1}',
  ];

  final rows = RawListController();
  String query = '';
  List<int> hits = const [];
  int at = 0;

  @override
  void dispose() {
    rows.dispose();
    super.dispose();
  }

  void search(String text) => setState(() {
    query = text.trim().toLowerCase();
    hits = [
      if (query.isNotEmpty)
        for (final (i, station) in stations.indexed)
          if (station.toLowerCase().contains(query)) i,
    ];
    at = 0;
    if (hits.isNotEmpty) rows.show(hits.first);
  });

  void step(int by) => setState(() {
    at = (at + by) % hits.length;
    rows.show(hits[at], duration: const Duration(milliseconds: 300));
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      spacing: 12,
      children: [
        AntSearch(
          semanticLabel: 'Find a station',
          hintText: 'Search 2,000 stations',
          onChanged: search,
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              // A screen reader hears how many there are.
              child: Semantics(
                liveRegion: true,
                child: Text(switch (hits.length) {
                  0 when query.isEmpty => '2,000 stations',
                  0 => 'No hits',
                  final count => 'Hit ${at + 1} of $count',
                }),
              ),
            ),
            AntButton(
              onPressed: hits.isEmpty ? null : () => step(-1),
              child: const Text('Previous'),
            ),
            AntButton(
              onPressed: hits.isEmpty ? null : () => step(1),
              child: const Text('Next'),
            ),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              RawSliverList.builder(
                controller: rows,
                itemCount: stations.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    stations[index],
                    style: TextStyle(
                      fontWeight: hits.isNotEmpty && hits[at] == index
                          ? FontWeight.w700
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FindStation()),
  ),
);
```

## Parameters

- `controller`: Goes to a row, and knows which rows are in sight.
- `itemCount`: How many rows there are.
- `itemBuilder`: Builds the row at an index, as it comes into sight.
- `findChildIndexCallback`: Where the row with a key is now. With it, what is read stays at its place as rows come or go above it.

API: [RawSliverList](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/RawSliverList-class.html)

## Parameters of RawListController

- `initialIndex`: The row that the list opens with.
- `initialAlignment`: Where that row stands then, as in `show`.

API: [RawListController](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/RawListController-class.html)

## Shared behaviour

- **Going there.** `RawListController(initialIndex: 560)` opens the list at a row. `rows.show(560)` goes to one at once, or in some time with a `duration`. `alignment` puts it at the top (0), in the middle (0.5) or at the bottom (1). Without one, a row that is already in sight isn't moved.
- **What is in sight.** `rows.firstVisible` and `rows.lastVisible` are the first and the last row that show. The controller tells its listeners when they change, for a button such as "3 new messages".
- **Any scroll view.** The list is a sliver. It stands in a `CustomScrollView` or a `NestedScrollView` beside an app bar, other lists and a footer, with your own `ScrollController`, scrollbar and pull to refresh. `reverse`, `shrinkWrap` and a list that runs sideways work too.
- **Bars and ends.** A row goes below a pinned app bar, the notch and the bars that a `RawScrollPadding` tells of. The last rows stop where the list ends, and nothing springs back.
- **Tabs under a head that folds.** In a `NestedScrollView` the head folds as the list goes to a row. Give the `CustomScrollView` of each tab a `PageStorageKey`: a tab that comes back then shows the rows that were read, also when new ones have come in above.
- **Rows that change.** A row above that gets higher, such as with a picture that has loaded, doesn't move what is read. Rows that come in above don't either, if each has a key and `findChildIndexCallback` says where a key is now. At the very beginning of the list a new row is shown.
- **A chat.** Reverse the list: index 0 is then the newest message, at the bottom. An answer that grows there stays in sight, and a reader who has scrolled up isn't moved.
- **Coming from ScrollablePositionedList.** `jumpTo(index: 40)` is `rows.show(40, alignment: 0)`, `scrollTo` is `show` with a `duration`, and the controller stands in place of the `ItemPositionsListener`.
- **Touch and motion.** A finger on the list stops it on its way. From far away the list jumps close to the row and moves the rest. With Reduce Motion it is there at once.
- **Keyboard and focus.** The focus stays where it is. Move it to the row yourself if a key has led there.
- **Screen readers.** Say what was found, such as "Hit 2 of 14"; the list itself says nothing.
