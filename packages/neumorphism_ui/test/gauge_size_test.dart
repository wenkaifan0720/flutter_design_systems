// A gauge's dial keeps its size as the text grows; its words make room. On a
// phone, a tablet and a desk, in both reading directions, and as the text size
// and the figure change while it is up.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var _figure = '9h';

  void say(String figure) => setState(() => _figure = figure);

  @override
  Widget build(BuildContext context) => NeumorphicGauge(
    value: 15.75,
    max: 20,
    figure: _figure,
    name: 'Arbeitszeit in dieser Woche gesamt',
  );
}

void main() {
  testWidgets('the dial keeps its size at every text size', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.runAsync(neumorphicLoadFonts);

    /// The dial's square, the widest there is in the gauge, as it is drawn.
    Size dial() {
      final paints = find.descendant(
        of: find.byType(NeumorphicMiniDial),
        matching: find.byType(CustomPaint),
      );
      return [
            for (var i = 0; i < paints.evaluate().length; i++)
              tester.getRect(paints.at(i)).size,
          ]
          .where((s) => (s.width - s.height).abs() < .5)
          .reduce((a, b) => a.width > b.width ? a : b);
    }

    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final direction in TextDirection.values) {
        final at = '${direction.name} at $width';
        tester.view.physicalSize = Size(width, 900);
        tester.platformDispatcher.textScaleFactorTestValue = 1;
        await tester.pumpWidget(
          NeumorphicApp(
            key: UniqueKey(),
            builder: (context, page) =>
                Directionality(textDirection: direction, child: page!),
            home: const Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: EdgeInsets.all(32),
                child: SizedBox(width: 326, child: _Host()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final own = dial();
        expect(own.width, greaterThan(90), reason: at);
        for (final scale in const [1.0, 1.5, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          for (final figure in const ['9h', '15h 45m']) {
            tester.state<_HostState>(find.byType(_Host)).say(figure);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$at ${scale}x');
            expect(dial(), own, reason: '$at ${scale}x "$figure"');
          }
        }
      }
    }
  });
}
