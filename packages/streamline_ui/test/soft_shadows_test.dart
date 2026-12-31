// Nothing the engine would blur is drawn in a browser: the first blur of a visit has
// it build seven to ten programs, with the page held.
import 'dart:ui' show FragmentProgram, PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/ink.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support.dart';

const _check = DesignBlurCheck(label: 'Streamline', mostOnWeb: 0);

void main() {
  // As in a browser: every shape and shadow through Streamline's program.
  setUp(() async {
    InkProgram.debugUse(
      await FragmentProgram.fromAsset('shaders/streamline.frag'),
    );
  });
  tearDown(() => InkProgram.debugUse(null));

  final parts = <String, Widget>{
    'the everyday parts': Column(
      spacing: 16,
      children: [
        StreamlineButton(onPressed: () {}, child: const Text('Send')),
        const StreamlineCard(child: Text('Today')),
        const StreamlineAvatar(initials: 'AL'),
        StreamlineSwitch(
          value: true,
          semanticLabel: 'Alerts',
          onChanged: (_) {},
        ),
        StreamlineSlider(value: .4, semanticLabel: 'Heat', onChanged: (_) {}),
        const StreamlineTextField(label: 'Name'),
      ],
    ),
    'a gauge': const StreamlineGauge(value: .6, semanticLabel: 'Fuel'),
    'a ruler picker': StreamlineRulerPicker(
      value: 40,
      max: 100,
      semanticLabel: 'Weight',
      onChanged: (_) {},
    ),
    'a wheel picker': StreamlineWheelPicker(
      columns: [StreamlineWheelColumn(itemCount: 12, itemLabel: (i) => '$i')],
      selection: const [3],
      onChanged: (_) {},
    ),
    'a chart with a point picked': StreamlineLineChart(
      semanticLabel: 'Tickets',
      series: [
        for (final by in [0.0, 1.0, 2.0, 3.0])
          StreamlineChartSeries(
            label: 'Line $by',
            points: [
              for (var x = 0.0; x < 4; x++) StreamlineChartPoint(x, x + by),
            ],
          ),
      ],
    ),
    'a donut with a slice picked': const StreamlineDonutChart(
      semanticLabel: 'Seats',
      slices: [
        StreamlinePieSlice(label: 'Taken', value: 3),
        StreamlinePieSlice(label: 'Free', value: 2),
      ],
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets('$name, ${brightness.name}', (tester) async {
        await tester.pumpWidget(
          host(
            SizedBox(width: 340, child: part),
            night: brightness == Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);

        // Under a mouse: a chart picks a point then, which lights up.
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(
          part is StreamlineDonutChart
              ? tester.getTopLeft(find.byWidget(part)) + const Offset(170, 100)
              : tester.getCenter(find.byWidget(part)) + const Offset(66, 0),
        );
        await tester.pumpAndSettle();
        // The donut says which slice it is, in its middle.
        if (part is StreamlineDonutChart) {
          expect(find.text('Taken'), findsNWidgets(2));
        }
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      });
    }
  }
}
