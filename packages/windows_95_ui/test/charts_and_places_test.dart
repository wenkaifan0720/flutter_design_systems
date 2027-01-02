import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

const List<Win95PieSlice> _slices = [
  Win95PieSlice(label: 'Garden', value: 50),
  Win95PieSlice(label: 'Workshop', value: 25),
  Win95PieSlice(label: 'Kitchen', value: 25),
];

Win95ChartSeries _series(String label, List<double?> values) =>
    Win95ChartSeries(
      label: label,
      points: [
        for (final (i, value) in values.indexed)
          Win95ChartPoint(i.toDouble(), value),
      ],
    );

final List<Win95ChartSeries> _hours = [
  _series('Garden', [4, 7, null, 9]),
  _series('Workshop', [8, 6, 5, 7]),
];
const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr'];

Widget _line({ValueChanged<Win95ChartPointRef?>? onActive}) => SizedBox(
  width: 320,
  child: Win95LineChart(
    series: _hours,
    categories: _months,
    xAxis: Win95ChartXAxis.band,
    semanticLabel: 'Hours',
    autofocus: true,
    onActivePointChanged: onActive,
  ),
);

const List<Win95Destination> _places = [
  Win95Destination(
    icon: Win95Icon(Win95Icons.check),
    label: 'Today',
    badge: '3',
  ),
  Win95Destination(icon: Win95Icon(Win95Icons.add), label: 'Projects'),
  Win95Destination(icon: Win95Icon(Win95Icons.more), label: 'Notifications'),
];

Future<TestGesture> _mouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  return mouse;
}

Finder _readout(String words) => find.textContaining(words);

void main() {
  useWholePixels();

  group('a chart', () {
    testWidgets('tells the values below the mouse and by the arrow keys', (
      tester,
    ) async {
      final seen = <Win95ChartPointRef?>[];
      await tester.pumpWidget(app(_line(onActive: seen.add)));
      // The name of a series stands below the chart only.
      expect(find.text('Workshop'), findsOneWidget);
      final chart = tester.getRect(find.byType(Win95LineChart));
      final mouse = await _mouse(tester, chart.topLeft + const Offset(60, 60));
      expect(find.text('Jan'), findsNWidgets(2));
      expect(find.text('Workshop'), findsNWidgets(2));
      expect(seen.last?.index, 0);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pumpAndSettle();
      expect(find.text('Jan'), findsOneWidget);
      expect(seen.last, isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen.last, isNotNull);
      expect(find.text('Workshop'), findsNWidgets(2));
    }, variant: desktop);

    testWidgets('begins at 0, unless the values lie far from it', (
      tester,
    ) async {
      Widget chart(List<double> values, {bool? zero}) => app(
        SizedBox(
          width: 320,
          child: Win95LineChart(
            series: [_series('Garden', values)],
            semanticLabel: 'Hours',
            yIncludesZero: zero,
          ),
        ),
      );
      await tester.pumpWidget(chart([2, 7, 12]));
      expect(find.text('0'), findsOneWidget);
      await tester.pumpWidget(chart([102, 107, 112]));
      expect(find.text('0'), findsNothing);
      await tester.pumpWidget(chart([102, 107, 112], zero: true));
      expect(find.text('0'), findsOneWidget);
    }, variant: desktop);

    testWidgets('fits with large letters and from right to left', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          app(
            textScale: 2,
            Directionality(
              textDirection: direction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _line(),
                  const SizedBox(
                    width: 320,
                    child: Win95PieChart(
                      slices: _slices,
                      semanticLabel: 'Hours',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: direction.name);
      }
    }, variant: both);

    testWidgets('of slices knows which one the mouse is on, though it is seen '
        'from the front', (tester) async {
      final mouse = await _mouse(tester, const Offset(700, 500));
      for (final direction in TextDirection.values) {
        final seen = <int?>[];
        await tester.pumpWidget(
          app(
            Directionality(
              textDirection: direction,
              child: Win95PieChart(
                key: ValueKey(direction),
                slices: _slices,
                semanticLabel: 'Hours',
                size: 200,
                legend: false,
                onActiveSliceChanged: seen.add,
              ),
            ),
          ),
        );
        final disc = tester.getRect(find.byType(Win95PieChart));
        // Half as high as it is wide, and its edge below it.
        expect(disc.size, const Size(200, 120));
        final beside = direction == TextDirection.ltr ? 1 : -1;
        final centre = disc.topLeft + const Offset(100, 50);
        await mouse.moveTo(centre + Offset(40.0 * beside, 0));
        await tester.pumpAndSettle();
        expect(seen.last, 0);
        // Low in the disc as it is drawn.
        await mouse.moveTo(centre + Offset(-20.0 * beside, 36));
        await tester.pumpAndSettle();
        expect(seen.last, 1);
        await mouse.moveTo(centre + Offset(-20.0 * beside, -36));
        await tester.pumpAndSettle();
        expect(seen.last, 2);
        // What it says stands beside the slice, not below the disc.
        expect(
          tester.getRect(find.text('Kitchen')).bottom,
          lessThan(centre.dy),
        );
        await mouse.moveTo(centre + const Offset(0, 90));
        await tester.pumpAndSettle();
        expect(seen.last, isNull);
      }
    }, variant: desktop);

    testWidgets('of cells says what is below a finger', (tester) async {
      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 300,
            child: Win95Heatmap(
              values: [
                [1, 2],
                [41, null],
              ],
              rowLabels: ['Ada', 'Ben'],
              columnLabels: ['Mo', 'Tu'],
              semanticLabel: 'Hours',
            ),
          ),
        ),
      );
      expect(_readout('41'), findsOneWidget);
      final ben = tester.getCenter(find.text('Ben'));
      await tester.tapAt(Offset(ben.dx + 60, ben.dy));
      await tester.pumpAndSettle();
      expect(_readout('41'), findsNWidgets(2));
    }, variant: phone);
  });

  testWidgets('a part of a list opens, and the other one closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 240,
          child: Win95Accordion<String>(
            multiple: false,
            initiallyExpanded: {'a'},
            children: [
              Win95Disclosure(
                value: 'a',
                label: Text('Begin'),
                child: Text('With a task.'),
              ),
              Win95Disclosure(
                value: 'b',
                label: Text('Print'),
                child: Text('From the menu.'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('With a task.'), findsOneWidget);
    await tester.tap(find.text('Print'));
    await tester.pumpAndSettle();
    expect(find.text('With a task.'), findsNothing);
    expect(find.text('From the menu.'), findsOneWidget);
  }, variant: both);

  testWidgets('the names of a meter stand close, for a finger too', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 240,
          child: Win95Meter.parts(
            [RawMeterPart('Pictures', 32), RawMeterPart('Letters', 12)],
            total: 100,
            label: 'Disk',
          ),
        ),
      ),
    );
    final apart =
        tester.getCenter(find.text('Letters')).dy -
        tester.getCenter(find.text('Pictures')).dy;
    expect(apart, lessThan(26));
  }, variant: both);

  testWidgets('pictures go on with the buttons below them', (tester) async {
    final pages = <int>[];
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 300,
          child: Win95CarouselView(
            height: 100,
            onPageChanged: pages.add,
            children: const [Text('One'), Text('Two')],
          ),
        ),
      ),
    );
    expect(tester.widget<Win95PageDots>(find.byType(Win95PageDots)).page, 0);
    await tester.tap(find.byType(Win95IconButton).last);
    await tester.pumpAndSettle();
    expect(pages, [1]);
    expect(find.text('Two').hitTestable(), findsOneWidget);
  }, variant: both);

  testWidgets('a tour goes on, back and to its end', (tester) async {
    final target = GlobalKey();
    final steps = [
      Win95TourStep(
        target: target,
        title: const Text('Find'),
        body: const Text('Any task by its words.'),
      ),
      const Win95TourStep(title: Text('Ready')),
    ];
    Future<void> show() => tester.pumpWidget(
      page(
        Kept<int?>(
          0,
          width: 300,
          (step, change) => Win95Tour(
            steps: steps,
            step: step,
            onStepChanged: change,
            child: Align(
              alignment: Alignment.topLeft,
              child: Win95Button(
                key: target,
                onPressed: () {},
                child: const Text('Search'),
              ),
            ),
          ),
        ),
      ),
    );
    await show();
    await tester.pumpAndSettle();
    expect(find.text('Any task by its words.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Find'), findsOneWidget);
    await tester.tap(find.byType(Win95TitleButton));
    await tester.pumpAndSettle();
    expect(find.text('Find'), findsNothing);
    expect(valueOf<int?>(tester), isNull);
  }, variant: both);

  group('an app with places', () {
    Widget shell(double width) => MediaQuery(
      data: MediaQueryData(size: Size(width, 600)),
      child: page(
        Kept<int>(
          0,
          width: width,
          (place, change) => Win95Scaffold.branches(
            destinations: _places,
            selectedIndex: place,
            onDestinationSelected: change,
            branches: [
              for (final place in _places)
                (context) => Kept<int>(
                  0,
                  (count, change) => Win95Button(
                    onPressed: () => change(count + 1),
                    child: Text('${place.label} $count'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    testWidgets('has them at the foot, at the side or in a list', (
      tester,
    ) async {
      for (final (width, at) in const [
        (400.0, Alignment.bottomLeft),
        (760.0, Alignment.topLeft),
        (1100.0, Alignment.topLeft),
      ]) {
        tester.view.physicalSize = Size(width, 600);
        await tester.pumpWidget(shell(width));
        await tester.pumpAndSettle();
        final today = tester.getCenter(find.text('Today'));
        expect(
          today.dy,
          at == Alignment.topLeft ? lessThan(120) : greaterThan(500),
        );
        final icon = tester.getCenter(find.byType(Win95Icon).first);
        // Beside the name in the list, and over it elsewhere.
        expect(
          (today.dy - icon.dy).abs(),
          width > 1000 ? lessThan(4) : greaterThan(10),
        );
      }
    }, variant: both);

    testWidgets('keeps the page of each', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      await tester.pumpWidget(shell(400));
      await tester.tap(find.text('Today 0'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Projects'));
      await tester.pumpAndSettle();
      expect(find.text('Projects 0'), findsOneWidget);
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.text('Today 1'), findsOneWidget);
    }, variant: both);

    testWidgets('has a rail as wide as its longest word, and beside a camera', (
      tester,
    ) async {
      Widget rail() => Win95NavigationRail(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      );
      await tester.pumpWidget(app(rail(), textScale: 2));
      final word = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Notifications'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        word.computeMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(word.size.width),
      );
      await tester.pumpWidget(app(rail()));
      final without = tester.getSize(find.byType(Win95NavigationRail)).width;
      await tester.pumpWidget(
        app(
          MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(left: 60)),
            child: rail(),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(Win95NavigationRail)).width,
        without + 60,
      );
      expect(tester.getTopLeft(find.text('Today')).dx, greaterThan(60));
    }, variant: both);
  });

  final parts = <String, Widget Function()>{
    'the button to the end of a list': () => const _Chat(),
    'the button for help': () => Win95HelpButton(onPressed: () {}),
    'the bars of a sound': () => Win95SoundBars(
      levels: const [.2, .8],
      position: Duration.zero,
      duration: const Duration(seconds: 4),
      onSeek: (_) {},
    ),
    'a place in the rail': () => Win95NavigationRail(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    'a place in the drawer': () => Win95NavigationDrawer(
      sections: const [Win95NavigationSection(destinations: _places)],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    'a part of a list': () => const SizedBox(
      width: 240,
      child: Win95Accordion<String>(
        children: [Win95Disclosure(label: Text('Begin'), child: Text('So.'))],
      ),
    ),
    'a row to drag': () => SizedBox(
      width: 240,
      child: Win95ReorderableListView<String>(
        items: const ['Water', 'Call'],
        labelOf: (item) => item,
        onReorder: (_, _) {},
      ),
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name has room for a finger', (tester) async {
      await tester.pumpWidget(
        app(SizedBox(height: 300, child: Center(child: part()))),
      );
      await tester.pumpAndSettle();
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size(40, 40),
            link: 'The least for a finger.',
          ),
        ),
      );
    }, variant: phone);
  }

  testWidgets('a button goes to the end of a list', (tester) async {
    await tester.pumpWidget(app(const _Chat()));
    await tester.pumpAndSettle();
    expect(find.text('Line 29').hitTestable(), findsNothing);
    await tester.tap(find.text('2 new'));
    await tester.pumpAndSettle();
    expect(find.text('Line 29').hitTestable(), findsOneWidget);
    expect(find.text('2 new').hitTestable(), findsNothing);
  }, variant: both);
}

class _Chat extends StatefulWidget {
  const _Chat();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scroll.jumpTo(40));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    height: 200,
    child: Win95FollowEnd(
      controller: _scroll,
      newCount: 2,
      child: ListView(
        controller: _scroll,
        children: [for (var i = 0; i < 30; i++) Text('Line $i')],
      ),
    ),
  );
}
