// In a browser the font of a script the app doesn't bundle, such as Japanese, arrives after the first frame. Parts that measure their words
// as they are built measure them again then.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';

Widget _page(List<Widget> parts, {String font = roboto}) => WidgetsApp(
  key: UniqueKey(),
  color: const Color(0xFF000000),
  builder: (context, _) => GlassScope(
    child: DefaultTextStyle(
      style: TextStyle(fontFamily: font, fontSize: 17),
      child: SingleChildScrollView(child: Column(children: parts)),
    ),
  ),
);

final _parts = <String, Widget>{
  'segments': GlassSegmentedControl<int>(
    value: 0,
    onChanged: (_) {},
    children: const {0: Text('Timesheet'), 1: Text('Report')},
  ),
  'tabs along the top': GlassTabBar.strip(
    index: 0,
    onChanged: (_) {},
    tabs: const [
      GlassTab(label: 'Today'),
      GlassTab(label: 'Projects'),
    ],
  ),
  'tabs along the bottom': GlassTabBar(
    index: 0,
    onChanged: (_) {},
    tabs: const [
      GlassTab(label: 'Neighbourhood', icon: SizedBox.square(dimension: 24)),
      GlassTab(label: 'Favourites', icon: SizedBox.square(dimension: 24)),
    ],
  ),
  'a bar chart': const SizedBox(
    height: 200,
    child: GlassBarChart(
      semanticLabel: 'Steps',
      categories: ['Monday', 'Tuesday'],
      series: [
        GlassChartSeries(label: 'Steps', values: [9000, 11200]),
      ],
    ),
  ),
  'a heat map': const SizedBox(
    height: 200,
    child: GlassHeatmap(
      semanticLabel: 'Busy',
      rowLabels: ['Monday', 'Tuesday'],
      columnLabels: ['9', '10'],
      values: [
        [0, 5],
        [9, 2],
      ],
    ),
  ),
  'a path': GlassBreadcrumb(items: const ['Home', 'Files'], onSelected: (_) {}),
  'pages': GlassPagination(index: 0, count: 30, onChanged: (_) {}),
  'steps': const SizedBox(
    width: 250,
    child: GlassStepProgress(
      steps: ['Cart', 'Address', 'Payment', 'Done'],
      index: 1,
    ),
  ),
  'wheels': GlassDateWheel(value: DateTime(2027, 3, 14), onChanged: (_) {}),
};

void main() {
  // One test: a font loads only once in a test's process.
  testWidgets('every part fits its words again when their font arrives', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    final parts = [
      for (final part in _parts.entries)
        RepaintBoundary(key: ValueKey(part.key), child: part.value),
    ];
    // What each part looks like: a chart draws its words itself, so its boxes don't tell.
    Future<Map<String, List<int>>> all() async => {
      for (final name in _parts.keys)
        name: (await tester.runAsync(() async {
          final picture = await tester
              .renderObject<RenderRepaintBoundary>(find.byKey(ValueKey(name)))
              .toImage();
          final bytes = await picture.toByteData();
          picture.dispose();
          return bytes!.buffer.asUint8List();
        }))!,
    };
    await tester.pumpWidget(_page(parts));
    await tester.pumpAndSettle();
    final early = await all();

    // The same font by a name that nothing was measured with yet.
    const other = 'The same';
    await tester.runAsync(() async {
      await loadRoboto();
      await loadRoboto(other);
    });
    // What the browser's engine sends once a font it fetched is ready.
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(<String, Object?>{
        'type': 'fontsChange',
      }),
      (_) {},
    );
    await tester.pumpAndSettle();
    final late = await all();

    await tester.pumpWidget(_page(parts, font: other));
    await tester.pumpAndSettle();
    final fresh = await all();
    for (final name in _parts.keys) {
      expect(listEquals(fresh[name], early[name]), isFalse, reason: name);
      expect(listEquals(late[name], fresh[name]), isTrue, reason: name);
    }
  });
}
