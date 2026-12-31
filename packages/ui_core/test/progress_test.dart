// RawProgress: how far work has gone, or that it goes on, read as
// Material's progress indicators are; shown only once work has gone on a
// moment, and then long enough not to blink. RawMeter: a reading on a
// scale, with the zone a browser's meter would give it.
import 'package:flutter/semantics.dart' show SemanticsData, SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// The mending of the web page, with a seam for a test.
// ignore: implementation_imports
import 'package:ui_core/src/internal/web_semantics.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawProgressDetails? _details;
var _builds = 0;

Widget _bar(BuildContext context, RawProgressDetails details) {
  _details = details;
  _builds++;
  return const SizedBox(
    key: ValueKey('bar'),
    width: 200,
    height: 8,
    child: Text('painted'),
  );
}

Widget _progress({
  double? value,
  double min = 0,
  double max = 1,
  bool active = true,
  Duration delay = Duration.zero,
  Duration minimumShow = Duration.zero,
  bool maintainSize = false,
  String? label = 'Upload',
  String? semanticValue,
}) => harness(
  Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RawProgress(
          value: value,
          min: min,
          max: max,
          active: active,
          delay: delay,
          minimumShow: minimumShow,
          maintainSize: maintainSize,
          semanticLabel: label,
          semanticValue: semanticValue,
          builder: _bar,
        ),
        const SizedBox(key: ValueKey('after'), width: 10, height: 10),
      ],
    ),
  ),
);

SemanticsData _node(WidgetTester tester) => tester
    .getSemantics(
      find
          .descendant(
            of: find.byType(RawProgress),
            matching: find.byType(Semantics),
          )
          .first,
    )
    .getSemanticsData();

void main() {
  setUp(() {
    _details = null;
    _builds = 0;
  });

  testWidgets('a bar in a button leaves it a button', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final merges in [true, false]) {
      for (final onWeb in [false, true]) {
        RawWebSemantics.onWeb = onWeb;
        addTearDown(() => RawWebSemantics.onWeb = false);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          harness(
            Center(
              child: RawButton(
                onPressed: () {},
                mergeSemantics: merges,
                builder: (context, states, _) => const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Photos'),
                    RawProgress(
                      value: 0.4,
                      semanticLabel: 'Upload',
                      builder: _bar,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(
          tester.getSemantics(find.byType(RawButton)),
          isSemantics(
            isButton: true,
            label: 'Photos\nUpload',
            value: '40%',
            role: SemanticsRole.none,
          ),
          reason: 'merges $merges, in a browser $onWeb',
        );
      }
    }
    semantics.dispose();
  });

  group('RawProgressSemantics', () {
    Widget ring({double? value, String? words}) => harness(
      Center(
        child: RawProgressSemantics(
          value: value,
          semanticLabel: 'Upload',
          semanticValue: words,
          child: const SizedBox.square(dimension: 40),
        ),
      ),
    );

    SemanticsData heard(WidgetTester tester) => tester
        .getSemantics(find.byType(RawProgressSemantics))
        .getSemanticsData();

    testWidgets('on a phone it is a text with the percentage', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(ring(value: 0.4));
      expect(heard(tester).label, 'Upload');
      expect(heard(tester).value, '40%');
      expect(heard(tester).role, SemanticsRole.none);
      await tester.pumpWidget(ring());
      expect(heard(tester).value, isEmpty);
      expect(heard(tester).role, SemanticsRole.none);
      semantics.dispose();
    });

    testWidgets('in a browser it is a progress bar while the value is known', (
      tester,
    ) async {
      RawWebSemantics.onWeb = true;
      addTearDown(() => RawWebSemantics.onWeb = false);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(ring(value: 1.4));
      expect(heard(tester).role, SemanticsRole.progressBar);
      expect(heard(tester).value, '100');
      expect(heard(tester).minValue, '0');
      expect(heard(tester).maxValue, '100');
      await tester.pumpWidget(ring());
      expect(heard(tester).role, SemanticsRole.none);
      expect(heard(tester).label, 'Upload');
      await tester.pumpWidget(ring(value: 0.4, words: '4 of 10 files'));
      expect(heard(tester).role, SemanticsRole.none);
      expect(heard(tester).value, '4 of 10 files');
      // A browser takes only the number.
      await tester.pumpWidget(ring(value: 0.4, words: '40%'));
      expect(heard(tester).role, SemanticsRole.progressBar);
      expect(heard(tester).value, '40');
      semantics.dispose();
    });

    testWidgets('a hint is read with the name and the value', (tester) async {
      addTearDown(() => debugRawWebSemanticsOverride = null);
      final semantics = tester.ensureSemantics();
      for (final inBrowser in [false, true]) {
        debugRawWebSemanticsOverride = inBrowser;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RawProgressSemantics(
                value: 0.4,
                semanticLabel: 'Upload',
                semanticHint: '3 files left',
                child: SizedBox.square(dimension: 40),
              ),
            ),
          ),
        );
        expect(heard(tester).label, 'Upload');
        expect(heard(tester).hint, '3 files left');
      }
      semantics.dispose();
    });
  });

  group('RawProgress', () {
    testWidgets('determinate: a progress bar, 0 to 100, as Material reads it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_progress(value: 0.4));
      final data = _node(tester);
      expect(data.label, 'Upload');
      expect(data.value, '40');
      expect(data.role, SemanticsRole.progressBar);
      expect(data.minValue, '0');
      expect(data.maxValue, '100');
      expect(
        find.bySemanticsLabel('painted'),
        findsNothing,
        reason: 'nothing the builder paints is read',
      );
      semantics.dispose();
    });

    testWidgets('indeterminate: a loading spinner, named as given', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_progress(label: null));
      var data = _node(tester);
      expect(data.role, SemanticsRole.loadingSpinner);
      expect(data.label, isEmpty, reason: 'as Material\'s, no name unasked');
      expect(data.value, isEmpty);
      expect(data.minValue, isNull);
      expect(data.maxValue, isNull);
      expect(_details!.indeterminate, isTrue);
      expect(_details!.fraction, isNull);
      await tester.pumpWidget(_progress());
      data = _node(tester);
      expect(data.label, 'Upload');
      semantics.dispose();
    });

    testWidgets('a given value is what a screen reader hears', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_progress(value: 0.4, semanticValue: '41'));
      expect(_node(tester).value, '41');
      expect(_node(tester).role, SemanticsRole.progressBar);
      // With a percent sign it is a number still.
      await tester.pumpWidget(_progress(value: 0.4, semanticValue: '40%'));
      expect(_node(tester).value, '40%');
      expect(_node(tester).role, SemanticsRole.progressBar);
      // Words: a plain value, as a progress bar's value is a number.
      await tester.pumpWidget(
        _progress(value: 0.4, semanticValue: '4 of 10 files'),
      );
      expect(tester.takeException(), isNull);
      expect(_node(tester).value, '4 of 10 files');
      expect(_node(tester).label, 'Upload');
      expect(_node(tester).role, SemanticsRole.none);
      expect(_node(tester).minValue, isNull);
      // Indeterminate, words stay a loading spinner's.
      await tester.pumpWidget(_progress(semanticValue: 'Waiting'));
      expect(_node(tester).value, 'Waiting');
      expect(_node(tester).role, SemanticsRole.loadingSpinner);
      semantics.dispose();
    });

    testWidgets('the value is held to its range and normalised', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_progress(value: 30, max: 60));
      expect(_details!.fraction, 0.5);
      expect(_details!.value, 30);
      expect(_node(tester).value, '50');
      await tester.pumpWidget(_progress(value: 1.4));
      expect(_details!.value, 1);
      expect(_details!.fraction, 1);
      expect(_node(tester).value, '100');
      await tester.pumpWidget(_progress(value: -2));
      expect(_details!.fraction, 0);
      semantics.dispose();
    });

    testWidgets('it takes no focus', (tester) async {
      await tester.pumpWidget(_progress(value: 0.4));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(RawProgress),
          matching: find.byType(Focus),
        ),
        findsNothing,
      );
    });

    testWidgets('with a delay, quick work shows nothing at all', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _progress(delay: const Duration(milliseconds: 300)),
      );
      expect(find.byKey(const ValueKey('bar')), findsNothing);
      expect(_builds, 0);
      expect(find.bySemanticsLabel('Upload'), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(
        _progress(delay: const Duration(milliseconds: 300), active: false),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('bar')), findsNothing);
      expect(_builds, 0);
      semantics.dispose();
    });

    testWidgets('with a delay, longer work shows once it has passed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _progress(delay: const Duration(milliseconds: 300)),
      );
      await tester.pump(const Duration(milliseconds: 299));
      expect(find.byKey(const ValueKey('bar')), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byKey(const ValueKey('bar')), findsOneWidget);
    });

    testWidgets('shown, it stays its minimum though the work ends sooner', (
      tester,
    ) async {
      await tester.pumpWidget(
        _progress(minimumShow: const Duration(milliseconds: 500)),
      );
      expect(find.byKey(const ValueKey('bar')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(
        _progress(
          minimumShow: const Duration(milliseconds: 500),
          active: false,
        ),
      );
      expect(find.byKey(const ValueKey('bar')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 399));
      expect(find.byKey(const ValueKey('bar')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byKey(const ValueKey('bar')), findsNothing);
    });

    testWidgets('shown its minimum, it hides as the work ends', (tester) async {
      await tester.pumpWidget(
        _progress(minimumShow: const Duration(milliseconds: 500)),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpWidget(
        _progress(
          minimumShow: const Duration(milliseconds: 500),
          active: false,
        ),
      );
      expect(find.byKey(const ValueKey('bar')), findsNothing);
    });

    testWidgets('work that starts again while it is held keeps it shown', (
      tester,
    ) async {
      const hold = Duration(milliseconds: 500);
      await tester.pumpWidget(_progress(minimumShow: hold));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(_progress(minimumShow: hold, active: false));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(_progress(minimumShow: hold));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('bar')), findsOneWidget);
    });

    testWidgets('the delay and the minimum together', (tester) async {
      const delay = Duration(milliseconds: 200);
      const hold = Duration(milliseconds: 500);
      await tester.pumpWidget(_progress(delay: delay, minimumShow: hold));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('bar')), findsOneWidget);
      await tester.pumpWidget(
        _progress(delay: delay, minimumShow: hold, active: false),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const ValueKey('bar')),
        findsOneWidget,
        reason: 'shown at 200, held to 700',
      );
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.byKey(const ValueKey('bar')), findsNothing);
    });

    testWidgets('inactive, it shows nothing', (tester) async {
      await tester.pumpWidget(_progress(value: 0.4, active: false));
      expect(find.byKey(const ValueKey('bar')), findsNothing);
      expect(tester.getSize(find.byType(RawProgress)), Size.zero);
    });

    testWidgets('hidden with maintainSize, it keeps its room unread', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _progress(
          value: 0.4,
          delay: const Duration(milliseconds: 300),
          maintainSize: true,
        ),
      );
      expect(tester.getSize(find.byType(RawProgress)), const Size(200, 8));
      expect(find.bySemanticsLabel('Upload'), findsNothing);
      final after = tester.getTopLeft(find.byKey(const ValueKey('after')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.bySemanticsLabel('Upload'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('after'))),
        after,
        reason: 'nothing around it moves as it shows',
      );
      semantics.dispose();
    });

    testWidgets('a timer left running is cancelled with it', (tester) async {
      await tester.pumpWidget(
        _progress(
          delay: const Duration(milliseconds: 300),
          minimumShow: const Duration(seconds: 1),
        ),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    test('it describes itself', () {
      final props =
          const RawProgress(
                builder: _bar,
                value: 0.4,
                active: false,
                delay: Duration(milliseconds: 300),
                semanticLabel: 'Upload',
              )
              .toDiagnosticsNode()
              .getProperties()
              .where((p) => !p.isFiltered(DiagnosticLevel.info))
              .map((p) => p.toString());
      expect(props, [
        'has builder',
        'value: 0.4',
        'inactive',
        'delay: 0:00:00.300000',
        'semanticLabel: "Upload"',
      ]);
      expect(
        const RawProgress(builder: _bar)
            .toDiagnosticsNode()
            .getProperties()
            .where((p) => !p.isFiltered(DiagnosticLevel.info))
            .map((p) => p.toString()),
        ['has builder', 'value: indeterminate'],
      );
    });
  });

  group('RawMeter', () {
    RawMeterDetails? meter;
    Widget m({
      double value = 0.7,
      double min = 0,
      double max = 1,
      double? low,
      double? high,
      double? optimum,
      String? semanticValue,
    }) => harness(
      Center(
        child: RawMeter(
          value: value,
          min: min,
          max: max,
          low: low,
          high: high,
          optimum: optimum,
          semanticLabel: 'Storage',
          semanticValue: semanticValue,
          builder: (context, details) {
            meter = details;
            return const SizedBox(width: 200, height: 8, child: Text('70'));
          },
        ),
      ),
    );

    testWidgets('one node: its label and the reading as a percentage', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(m());
      expect(
        tester.getSemantics(find.bySemanticsLabel('Storage')),
        isSemantics(label: 'Storage', value: '70%', isFocusable: false),
      );
      expect(find.bySemanticsLabel('70'), findsNothing);
      await tester.pumpWidget(m(semanticValue: '70 GB of 100'));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Storage')),
        isSemantics(value: '70 GB of 100'),
      );
      semantics.dispose();
    });

    testWidgets('the reading and its marks are held to the scale', (
      tester,
    ) async {
      await tester.pumpWidget(m(value: 150, max: 200, low: -5, high: 500));
      expect(meter!.fraction, 0.75);
      expect(meter!.low, 0);
      expect(meter!.high, 200);
      expect(meter!.optimum, 100);
      await tester.pumpWidget(m(value: 3, max: 2, low: 0.5, high: 1.5));
      expect(meter!.value, 2);
      expect(meter!.lowFraction, 0.25);
      expect(meter!.highFraction, 0.75);
    });

    test('its zone, as a browser\'s meter gives it', () {
      RawMeterZone zone(double v, {double? optimum}) => RawMeterDetails(
        value: v,
        min: 0,
        max: 1,
        low: 0.25,
        high: 0.75,
        optimum: optimum ?? 0.5,
      ).zone;
      // The best between low and high: that part good, either end next to it.
      expect(zone(0.1), RawMeterZone.suboptimal);
      expect(zone(0.25), RawMeterZone.optimum);
      expect(zone(0.5), RawMeterZone.optimum);
      expect(zone(0.75), RawMeterZone.optimum);
      expect(zone(0.9), RawMeterZone.suboptimal);
      // The best below low: low is good, high critical.
      expect(zone(0.1, optimum: 0.1), RawMeterZone.optimum);
      expect(zone(0.25, optimum: 0.1), RawMeterZone.suboptimal);
      expect(zone(0.75, optimum: 0.1), RawMeterZone.suboptimal);
      expect(zone(0.9, optimum: 0.1), RawMeterZone.critical);
      // The best above high: high is good, low critical.
      expect(zone(0.9, optimum: 0.9), RawMeterZone.optimum);
      expect(zone(0.75, optimum: 0.9), RawMeterZone.suboptimal);
      expect(zone(0.25, optimum: 0.9), RawMeterZone.suboptimal);
      expect(zone(0.1, optimum: 0.9), RawMeterZone.critical);
    });

    testWidgets('with no marks every reading is good; past high alone, not', (
      tester,
    ) async {
      await tester.pumpWidget(m(value: 0.05));
      expect(meter!.zone, RawMeterZone.optimum);
      await tester.pumpWidget(m(value: 0.99));
      expect(meter!.zone, RawMeterZone.optimum);
      await tester.pumpWidget(m(value: 0.95, high: 0.9));
      expect(meter!.zone, RawMeterZone.suboptimal);
      await tester.pumpWidget(m(value: 0.95, low: 0.2, high: 0.9, optimum: 0));
      expect(meter!.zone, RawMeterZone.critical);
    });

    test('it describes itself', () {
      final props =
          RawMeter(
                value: 0.7,
                high: 0.9,
                builder: (context, details) => const SizedBox(),
              )
              .toDiagnosticsNode()
              .getProperties()
              .where((p) => !p.isFiltered(DiagnosticLevel.info))
              .map((p) => p.toString());
      expect(props, ['value: 0.7', 'has builder', 'high: 0.9']);
    });
  });
}
