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
