import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Each part's words take its theme slot's colour, and the instance's over
// it.
const _slot = Color(0xFF00AA44);
const _own = Color(0xFFAA0044);

PixelStyle _ink(Color color) =>
    PixelStyle(foregroundColor: WidgetStatePropertyAll(color));

typedef _Case = (
  Widget Function(PixelStyle? style) part,
  PixelThemeData Function(PixelStyle slot) theme,
);

void _none() {}

final _cases = <String, _Case>{
  'button group': (
    (style) => PixelButtonGroup(
      style: style,
      items: const [PixelButtonGroupItem(label: 'Studio', onPressed: _none)],
    ),
    (slot) => PixelThemeData(buttonGroupStyle: slot),
  ),
  'toggle group': (
    (style) => PixelToggleGroup<int>(
      style: style,
      options: const [PixelToggleOption(value: 1, label: 'Studio')],
      selected: const {},
      onSelectionChanged: (_) {},
    ),
    (slot) => PixelThemeData(toggleGroupStyle: slot),
  ),
  'segmented': (
    (style) => PixelSegmentedButton<int>(
      style: style,
      options: const [
        PixelToggleOption(value: 1, label: 'Studio'),
        PixelToggleOption(value: 2, label: 'Print'),
      ],
      value: 2,
      onChanged: (_) {},
    ),
    (slot) => PixelThemeData(segmentedStyle: slot),
  ),
  'split button': (
    (style) => PixelSplitButton(
      style: style,
      label: 'Studio',
      onPressed: _none,
      actions: const [],
    ),
    (slot) => PixelThemeData(splitButtonStyle: slot),
  ),
  'link': (
    (style) => PixelLink(const Text('Studio'), style: style, onPressed: _none),
    (slot) => PixelThemeData(linkStyle: slot),
  ),
  'kbd': (
    (style) => PixelKbd('Studio', style: style),
    (slot) => PixelThemeData(kbdStyle: slot),
  ),
  'disclosure': (
    (style) => PixelDisclosure(
      style: style,
      title: const Text('Studio'),
      child: const PixelText('Body'),
    ),
    (slot) => PixelThemeData(disclosureStyle: slot),
  ),
  'table': (
    (style) => PixelTable(
      style: style,
      columns: const [PixelTableColumn('Task')],
      rows: const [
        [Text('Studio')],
      ],
    ),
    (slot) => PixelThemeData(tableStyle: slot),
  ),
  'timeline': (
    (style) => PixelTimeline(
      style: style,
      entries: const [PixelTimelineEntry(title: 'Studio')],
    ),
    (slot) => PixelThemeData(timelineStyle: slot),
  ),
  'badge': (
    (style) => PixelBadge(label: 'Studio', style: style),
    (slot) => PixelThemeData(badgeStyle: slot),
  ),
  'media': (
    (style) =>
        PixelMedia(style: style, aspectRatio: 2, caption: const Text('Studio')),
    (slot) => PixelThemeData(mediaStyle: slot),
  ),
  'description list': (
    (style) => PixelDescriptionList(
      style: style,
      items: const [PixelDescription('Place', Text('Studio'))],
    ),
    (slot) => PixelThemeData(descriptionListStyle: slot),
  ),
  'banner': (
    (style) => PixelBanner(style: style, message: const Text('Studio')),
    (slot) => PixelThemeData(bannerStyle: slot),
  ),
  'status view': (
    (style) => PixelStatusView(style: style, title: const Text('Studio')),
    (slot) => PixelThemeData(statusViewStyle: slot),
  ),
};

void main() {
  for (final MapEntry(key: name, value: (part, theme)) in _cases.entries) {
    testWidgets('$name: the theme slot, then the instance over it', (
      tester,
    ) async {
      Future<Color?> ink(PixelStyle? own) async {
        await tester.pumpWidget(
          PixelApp(
            theme: theme(_ink(_slot)),
            home: Center(child: SizedBox(width: 300, child: part(own))),
          ),
        );
        await tester.pump();
        return DefaultTextStyle.of(tester.element(find.text('Studio')))
            .style
            .color;
      }

      expect(await ink(null), _slot);
      expect(await ink(_ink(_own)), _own);
    });
  }

  testWidgets('a toolbar and a scroll thumb take a face from their slots', (
    tester,
  ) async {
    // No words to read: these build with the slot set and paint.
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      PixelApp(
        theme: PixelThemeData(
          toolbarStyle: const PixelStyle(
            backgroundColor: WidgetStatePropertyAll(_slot),
          ),
          scrollAreaStyle: const PixelStyle(
            backgroundColor: WidgetStatePropertyAll(_slot),
          ),
          skeletonStyle: const PixelStyle(
            backgroundColor: WidgetStatePropertyAll(_slot),
          ),
        ),
        home: Column(
          children: [
            const PixelToolbar(
              semanticLabel: 'Tools',
              children: [PixelKbd('A')],
            ),
            SizedBox(
              height: 80,
              child: PixelScrollArea(
                controller: scroll,
                child: SingleChildScrollView(
                  controller: scroll,
                  child: const SizedBox(height: 400),
                ),
              ),
            ),
            const PixelSkeleton(width: 40),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
