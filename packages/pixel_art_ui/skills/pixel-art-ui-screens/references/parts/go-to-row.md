# Go to a row: `RawSliverList`

A list that scrolls to a row by its index: `rows.show(560)`. The rows may have any height, and those in between aren't built.

**Use it** for a long list that opens at a place or is led to one, such as a chat, a search or the day of today. In a page whose parts are all built, Flutter's Scrollable.ensureVisible is enough.

**Use instead:**

- [`PixelFollowEnd`](follow-end.md) for a list that stays at its newest row by itself.

## How it is made

`RawSliverList(…)`

- `required SliverChildDelegate delegate`: The delegate that provides the children for this widget.
- `RawListController? controller`: Goes to a row, and knows which rows are in sight.
- `Map<int, String> indexLabels = const {}`: The label of each section in the `RawListIndex` around, by the row it begins with: `{0: 'A', 12: 'B'}`, or `{0: 'A'}` for a list that is one section.
- `Map<int, RawContentsEntry> headings = const {}`: The headings of the page in this list, for the `RawContents` around, by the row that each is: `{0: RawContentsEntry('Install')}`.

`RawSliverList.builder(…)`: Creates a list of `itemCount` rows that are built as they come into sight, as `SliverList.builder` does. Also takes `required int itemCount`, `required NullableIndexedWidgetBuilder itemBuilder`, `ChildIndexGetter? findChildIndexCallback`. Without `delegate`.

## Its pieces

`RawContentsEntry(label, …)`: A heading in the contents of a page.

- `String label`: What the contents call it.
- `String? id`: Names it for `RawContentsController.show`, such as the end of a link.
- `int level = 1`: How deep it is: 1 for a section of the page, 2 for a part of a section.

Has to be true: `level >= 1`.

`RawListController(…)`: Goes to a row of a `RawSliverList` by its index, and knows which rows are in sight.

- `int initialIndex = 0`: The row that the list opens with.
- `double initialAlignment = 0`: Where that row stands then, as in `show`.

Has to be true: `initialIndex >= 0`.

Used with it: [`PixelButton`](button.md), [`PixelChatBubble`](chat-bubble.md), [`PixelGrid`](drawn-in-pixels.md), [`PixelSearchField`](search-field.md), [`PixelText`](drawn-in-pixels.md).

## Open a chat at the first unread message

The chat opens at the first of 40 unread messages in its first frame. Press the button to go to the newest.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      padding: EdgeInsets.symmetric(vertical: PixelGrid.of(context).art(2)),
      child: PixelChatBubble(
        text: '${index + 1}. ${_texts[index % _texts.length]}',
        side: index % 5 == 2 ? PixelChatSide.outgoing : PixelChatSide.incoming,
      ),
    );
    if (index != firstUnread) return bubble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PixelText('40 unread messages', textAlign: TextAlign.center),
        bubble,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      spacing: PixelGrid.of(context).art(6),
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
            return PixelButton(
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
```

## Jump to what a search finds

Search for a letter or two, then go from hit to hit. A hit that is already in sight isn't moved.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      spacing: PixelGrid.of(context).art(6),
      children: [
        PixelSearchField(
          semanticLabel: 'Find a station',
          hintText: 'Search 2,000 stations',
          onChanged: search,
        ),
        Row(
          spacing: PixelGrid.of(context).art(4),
          children: [
            Expanded(
              // A screen reader hears how many there are.
              child: Semantics(
                liveRegion: true,
                child: PixelText(switch (hits.length) {
                  0 when query.isEmpty => '2,000 stations',
                  0 => 'No hits',
                  final count => 'Hit ${at + 1} of $count',
                }),
              ),
            ),
            PixelButton(
              onPressed: hits.isEmpty ? null : () => step(-1),
              child: const Text('Previous'),
            ),
            PixelButton(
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
                  padding: EdgeInsets.symmetric(
                    vertical: PixelGrid.of(context).art(4),
                  ),
                  child: PixelText(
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
```
