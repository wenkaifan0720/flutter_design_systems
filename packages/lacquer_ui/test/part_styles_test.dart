// 2.0: every part takes an instance style, over its theme slot when it has
// one. Untouched, each draws as 0.3 did (the pixel guard holds that);
// given, each wears what it is given, and an instance style wins over the
// theme's.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

// A colour no lacquer palette holds.
const _ink = Color(0xFFE010E0);
const _green = Color(0xFF10D040);

WidgetStateProperty<T> _all<T>(T value) => WidgetStatePropertyAll<T>(value);

final _fill = LacquerStyle(backgroundColor: _all(_ink));
final _edge = LacquerStyle(sideColor: _all(_ink));
final _words = LacquerStyle(foregroundColor: _all(_ink));
final _side = LacquerStyle(side: _all(const BorderSide(color: _ink, width: 4)));

Future<Shot> _show(
  WidgetTester tester,
  Widget part, {
  LacquerThemeData? theme,
  bool settle = true,
}) async {
  window(tester, 520, 420);
  await tester.pumpWidget(
    host(theme ?? LacquerThemeData.dark(), Center(child: part)),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // A part that breathes is caught on its first frame, at full strength.
    await tester.pump();
  }
  return shoot(tester);
}

void _noop(Object? _) {}

class _Case {
  const _Case(
    this.name,
    this.build,
    this.type, {
    this.least = 20,
    this.settle = true,
  });

  final String name;
  final Widget Function(LacquerStyle? style) build;
  final Type type;
  final int least;
  final bool settle;
}

final _cases = <_Case>[
  _Case(
    'badge fill',
    (s) => LacquerBadge(count: 3, style: s ?? _fill),
    LacquerBadge,
  ),
  _Case(
    'banner fill',
    (s) => SizedBox(
      width: 360,
      child: LacquerBanner(title: const Text('Saved'), style: s ?? _fill),
    ),
    LacquerBanner,
    least: 500,
  ),
  _Case(
    'divider side',
    (s) => SizedBox(width: 240, child: LacquerDivider(style: s ?? _side)),
    LacquerDivider,
    least: 200,
  ),
  _Case(
    'avatar fill',
    (s) => LacquerAvatar(name: 'Ada Lovelace', style: s ?? _fill),
    LacquerAvatar,
    least: 200,
  ),
  _Case(
    'meter fill',
    (s) => SizedBox(
      width: 260,
      child: LacquerMeter(
        value: 0.6,
        label: const Text('Read'),
        style: s ?? _fill,
      ),
    ),
    LacquerMeter,
  ),
  _Case(
    'status view words',
    (s) => LacquerStatusView(
      status: LacquerStatus.empty,
      title: const Text('Nothing yet'),
      style: s ?? _words,
    ),
    LacquerStatusView,
  ),
  _Case(
    'step progress fill',
    (s) => SizedBox(
      width: 360,
      child: LacquerStepProgress(
        steps: const [Text('One'), Text('Two'), Text('Three')],
        currentStep: 2,
        style: s ?? _fill,
      ),
    ),
    LacquerStepProgress,
  ),
  _Case(
    'page dots fill',
    (s) => LacquerPageDots(pageCount: 4, page: 1, style: s ?? _fill),
    LacquerPageDots,
    least: 5,
  ),
  _Case(
    'checkbox edge',
    (s) => LacquerCheckbox(value: false, onChanged: _noop, style: s ?? _edge),
    LacquerCheckbox,
    least: 10,
  ),
  _Case(
    'switch edge',
    (s) => LacquerSwitch(value: true, onChanged: _noop, style: s ?? _edge),
    LacquerSwitch,
    least: 10,
  ),
  _Case(
    'disclosure fill',
    (s) => SizedBox(
      width: 300,
      child: LacquerDisclosure(
        title: const Text('More'),
        style: s ?? _fill,
        child: const Text('Inside'),
      ),
    ),
    LacquerDisclosure,
    least: 300,
  ),
  _Case(
    'skeleton fill',
    (s) => SizedBox(width: 200, child: LacquerSkeleton(style: s ?? _fill)),
    LacquerSkeleton,
    least: 100,
    settle: false,
  ),
  _Case(
    'table fill',
    (s) => SizedBox(
      width: 320,
      child: LacquerTable(
        columns: const [LacquerTableColumn(Text('Title'))],
        rows: const [
          [Text('Dune')],
        ],
        style: s ?? _fill,
      ),
    ),
    LacquerTable,
    least: 500,
  ),
  _Case(
    'menu panel fill',
    (s) => LacquerMenuPanel(
      style: s ?? _fill,
      child: const SizedBox(width: 160, height: 80),
    ),
    LacquerMenuPanel,
    least: 1000,
  ),
  _Case(
    'kbd fill',
    (s) => LacquerKbd(const Text('K'), style: s ?? _fill),
    LacquerKbd,
    least: 100,
  ),
  _Case(
    'palette swatch side',
    (s) => LacquerPaletteSwatch(
      palette: LacquerThemeData.defaultPalette,
      style: s ?? _side,
    ),
    LacquerPaletteSwatch,
    least: 40,
  ),
  _Case(
    'spinner edge',
    (s) => LacquerSpinner(value: 0.5, size: 40, style: s ?? _edge),
    LacquerSpinner,
  ),
  _Case(
    'file drop fill',
    (s) => SizedBox(
      width: 320,
      child: LacquerFileDrop(
        onChoose: () {},
        chooseLabel: const Text('Choose a file'),
        style: s ?? _fill,
      ),
    ),
    LacquerFileDrop,
    least: 1000,
  ),
  _Case(
    'monogram fill',
    (s) => LacquerMonogram(const Text('G'), style: s ?? _fill),
    LacquerMonogram,
    least: 400,
  ),
  _Case(
    'list group side',
    (s) => SizedBox(
      width: 240,
      child: LacquerListGroup(
        style: s ?? _side,
        children: const [SizedBox(height: 30), SizedBox(height: 30)],
      ),
    ),
    LacquerListGroup,
    least: 200,
  ),
  _Case(
    'navigation bar fill',
    (s) => SizedBox(
      width: 360,
      child: LacquerNavigationBar(
        destinations: const [
          LacquerDestination(
            icon: SizedBox.square(dimension: 20),
            label: Text('Books'),
          ),
          LacquerDestination(
            icon: SizedBox.square(dimension: 20),
            label: Text('Notes'),
          ),
        ],
        selectedIndex: 0,
        onDestinationSelected: _noop,
        style: s ?? _fill,
      ),
    ),
    LacquerNavigationBar,
    least: 1000,
  ),
  _Case(
    'calendar words',
    (s) => SizedBox(
      width: 360,
      child: LacquerCalendar(
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 3, 10),
        selectedDate: DateTime(2026, 3, 12),
        onDateChanged: _noop,
        style: s ?? _words,
      ),
    ),
    LacquerCalendar,
    least: 100,
  ),
  _Case(
    'wheel picker fill',
    (s) => LacquerWheelPicker<int>(
      items: const [1, 2, 3],
      value: 2,
      onChanged: _noop,
      labelOf: (n) => '$n',
      style: s ?? _fill,
    ),
    LacquerWheelPicker<int>,
    least: 1000,
  ),
  _Case(
    'rating fill',
    (s) => LacquerRating(value: 3, onChanged: _noop, style: s ?? _fill),
    LacquerRating,
    least: 100,
  ),
  _Case(
    'line chart words',
    (s) => SizedBox(
      width: 360,
      child: LacquerLineChart(
        semanticLabel: 'Pages',
        series: const [
          LacquerChartSeries(
            label: 'Pages',
            points: [
              LacquerChartPoint(0, 12),
              LacquerChartPoint(1, 30),
              LacquerChartPoint(2, 18),
            ],
          ),
        ],
        style: s ?? _words,
      ),
    ),
    LacquerLineChart,
  ),
  _Case(
    'sparkline edge',
    (s) => LacquerSparkline(
      values: const [1, 3, 2, 4],
      semanticLabel: 'Trend',
      width: 160,
      style: s ?? _edge,
    ),
    LacquerSparkline,
  ),
  _Case(
    'field label words',
    (s) => LacquerFieldLabel(const Text('Title'), style: s ?? _words),
    LacquerFieldLabel,
    least: 10,
  ),
];

void main() {
  setUpAll(loadLacquerFonts);

  for (final c in _cases) {
    testWidgets('${c.name}: drawn as given, and only when given', (
      tester,
    ) async {
      final plain = await _show(
        tester,
        c.build(const LacquerStyle()),
        settle: c.settle,
      );
      final r = rectOf(tester, find.byType(c.type)).inflate(2);
      expect(countNear(plain, r, _ink, 12), 0, reason: 'untouched');
      final given = await _show(tester, c.build(null), settle: c.settle);
      expect(
        countNear(
          given,
          rectOf(tester, find.byType(c.type)).inflate(2),
          _ink,
          12,
        ),
        greaterThan(c.least),
      );
    });
  }

  testWidgets("an instance style wins over the theme's slot", (tester) async {
    final theme = LacquerThemeData.dark().copyWith(
      badgeStyle: LacquerStyle(backgroundColor: _all(_green)),
    );
    final themed = await _show(
      tester,
      const LacquerBadge(count: 3),
      theme: theme,
    );
    final r = rectOf(tester, find.byType(LacquerBadge)).inflate(2);
    expect(countNear(themed, r, _green, 12), greaterThan(20));
    final both = await _show(
      tester,
      LacquerBadge(count: 3, style: _fill),
      theme: theme,
    );
    expect(countNear(both, r, _ink, 12), greaterThan(20));
    expect(countNear(both, r, _green, 12), 0);
  });

  testWidgets("a chart's words follow the theme's chartStyle", (tester) async {
    final theme = LacquerThemeData.dark().copyWith(chartStyle: _words);
    final shot = await _show(
      tester,
      const SizedBox(
        width: 360,
        child: LacquerBarChart(
          semanticLabel: 'Books',
          categories: ['Sep', 'Oct'],
          series: [
            LacquerChartSeries(
              label: 'Books',
              points: [LacquerChartPoint(0, 3), LacquerChartPoint(1, 5)],
            ),
          ],
        ),
      ),
      theme: theme,
    );
    final r = rectOf(tester, find.byType(LacquerBarChart));
    expect(countNear(shot, r, _ink, 12), greaterThan(20));
  });

  testWidgets(
    "the navigation's ground follows navigationStyle under the instance",
    (tester) async {
      Widget bar([LacquerStyle? style]) => SizedBox(
        width: 360,
        child: LacquerNavigationBar(
          destinations: const [
            LacquerDestination(
              icon: SizedBox.square(dimension: 20),
              label: Text('Books'),
            ),
            LacquerDestination(
              icon: SizedBox.square(dimension: 20),
              label: Text('Notes'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: _noop,
          style: style,
        ),
      );
      final theme = LacquerThemeData.dark().copyWith(
        navigationStyle: LacquerStyle(backgroundColor: _all(_green)),
      );
      final themed = await _show(tester, bar(), theme: theme);
      final r = rectOf(tester, find.byType(LacquerNavigationBar));
      expect(countNear(themed, r, _green, 12), greaterThan(1000));
      final over = await _show(tester, bar(_fill), theme: theme);
      expect(countNear(over, r, _ink, 12), greaterThan(1000));
      expect(countNear(over, r, _green, 12), 0);
    },
  );

  test('every new style shows in diagnostics', () {
    final props = DiagnosticPropertiesBuilder();
    LacquerKbd(const Text('K'), style: _fill).debugFillProperties(props);
    expect(props.properties.any((p) => p.name == 'style'), isTrue);
  });
}
