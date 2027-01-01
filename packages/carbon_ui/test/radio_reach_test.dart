// A radio of a group has at least 24 of reach, as WCAG asks for. It is drawn
// as Carbon draws it: rows of 21 with 8 between them.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:carbon_ui/src/carbon/parts/choice_faces.dart'
    show CarbonRadioIndicator;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';

import 'support/host.dart';

const _formats = ['Paper', 'Ebook', 'Audio'];

class _Format extends StatefulWidget {
  const _Format(this.direction);

  final Axis direction;

  @override
  State<_Format> createState() => _FormatState();
}

class _FormatState extends State<_Format> {
  String chosen = '';

  void clear() => setState(() => chosen = '');

  @override
  Widget build(BuildContext context) => CarbonRadioGroup<String>(
    options: _formats,
    groupValue: chosen,
    labelOf: (format) => format,
    onChanged: (format) => setState(() => chosen = format),
    direction: widget.direction,
    semanticLabel: 'Format',
  );
}

void main() {
  for (final direction in Axis.values) {
    testWidgets(
      '${direction.name}: a radio is pressed anywhere in 24',
      (tester) async {
        await pumpCarbon(tester, _Format(direction));
        final state = tester.state<_FormatState>(find.byType(_Format));
        final semantics = tester.ensureSemantics();
        for (final format in _formats) {
          final reach = tester.getSemantics(find.text(format)).rect;
          expect(reach.height, greaterThanOrEqualTo(24), reason: format);
          // The circle is in the middle of 21, 1 down.
          final circle = tester.getRect(
            find.byType(CarbonRadioIndicator).at(_formats.indexOf(format)),
          );
          final top =
              circle.top -
              switch (direction) {
                Axis.horizontal => 2,
                Axis.vertical => format == 'Paper' ? 1 : 5,
              };
          for (final y in [top + .5, top + 23.5]) {
            state.clear();
            await tester.pump();
            await tester.tapAt(
              Offset(circle.center.dx, y),
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump();
            expect(state.chosen, format, reason: '${y - circle.top}');
          }
        }
        semantics.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.android,
      }),
    );
  }

  testWidgets('the rows stand where Carbon has them', (tester) async {
    await pumpCarbon(tester, const _Format(Axis.vertical), width: 1280);
    final top = tester.getTopLeft(find.byType(_Format)).dy;
    expect(
      [
        for (var i = 0; i < 3; i++)
          tester.getTopLeft(find.byType(CarbonRadioIndicator).at(i)).dy - top,
      ],
      [1, 30, 59],
    );
    expect(tester.getSize(find.byType(_Format)).height, 79);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
