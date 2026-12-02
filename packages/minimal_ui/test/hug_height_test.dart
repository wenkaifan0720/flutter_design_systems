// A part takes its own height in a loose box (a dialog, a centred column, a
// card): it never stretches to the height it is offered. The page states
// (empty, error, status) centre themselves in the page on purpose, and a
// table given a bounded height scrolls its rows under a pinned header in it,
// so neither is here.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  final parts = <String, Widget Function()>{
    'MinimalSelect': () => MinimalSelect<String>(
      labelText: 'Repeats',
      value: 'daily',
      options: const [
        MinimalSelectOption('daily', 'Daily'),
        MinimalSelectOption('weekly', 'Weekly'),
      ],
      onChanged: (_) {},
    ),
    'MinimalDescriptionList': () => const MinimalDescriptionList(
      properties: [
        MinimalProperty(
          icon: Icon(LucideIcons.bell),
          label: 'Reminder',
          value: '07:00',
        ),
      ],
    ),
    'MinimalProperty': () => MinimalProperty(
      icon: const Icon(LucideIcons.circleDot),
      label: 'Status',
      value: 'Active',
      onPressed: () {},
    ),
    'MinimalPagination': () =>
        MinimalPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
    'MinimalListSection': () => const MinimalListSection(
      children: [
        MinimalListTile(title: Text('Bedroom')),
        MinimalListTile(title: Text('Kitchen')),
      ],
    ),
    'MinimalTimeline': () => MinimalTimeline(
      entries: [
        MinimalActivity(at: DateTime(2026, 8, 28, 7, 12), text: 'Marked done'),
      ],
    ),
    'MinimalSection': () => const MinimalSection(
      title: 'Last 12 weeks',
      child: Text('Twelve weeks'),
    ),
    'MinimalCodeBlock': () =>
        const MinimalCodeBlock('curl https://api.example.com', label: 'bash'),
    'MinimalIconButton': () => MinimalIconButton(
      const Icon(LucideIcons.plus),
      semanticLabel: 'Add',
      onPressed: () {},
    ),
    'MinimalButton': () =>
        MinimalButton(onPressed: () {}, child: const Text('Save')),
    'MinimalListTile': () =>
        MinimalListTile(title: const Text('Bedroom'), onTap: () {}),
    'MinimalSegmentedButton': () => MinimalSegmentedButton<String>(
      semanticLabel: 'Period',
      value: 'day',
      segments: [
        const MinimalButtonSegment('day', Text('Day')),
        const MinimalButtonSegment('week', Text('Week')),
      ],
      onChanged: (_) {},
    ),
    'MinimalTabBar': () => MinimalTabBar(
      tabs: const [Text('Day'), Text('Week')],
      selectedIndex: 0,
      onChanged: (_) {},
    ),
    'MinimalHeatmap': () =>
        MinimalHeatmap(levels: List.filled(84, 1), today: 81),
  };
  for (final MapEntry(key: name, value: build) in parts.entries) {
    testWidgets('$name takes its own height in a loose box', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const k = Key('part');
      await tester.pumpWidget(
        MinimalApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: KeyedSubtree(key: k, child: build()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final height = tester.getSize(find.byKey(k)).height;
      expect(height, lessThan(400), reason: '$name stood $height tall');
    });
  }
}
