import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_polariscope/stint_polariscope.dart';

void main() {
  for (final rtl in [false, true]) {
    testWidgets(
      "a day's entry lengths end where its total does (${rtl ? 'rtl' : 'ltr'})",
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(1440, 900);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          StintPolariscope(
            launch: StintLaunch.fromUri(
              Uri.parse(
                'https://stint.example/?page=time&theme=day&dir=${rtl ? 'rtl' : 'ltr'}',
              ),
            ),
            repository: StintRepository(),
          ),
        );
        await tester.pumpAndSettle();
        final day = find.byType(PolariscopeDisclosure).first;
        final total =
            (tester.widget<PolariscopeDisclosure>(day).trailing! as Text).data!;
        double end(Finder f) =>
            rtl ? tester.getTopLeft(f).dx : tester.getTopRight(f).dx;
        final at = end(find.descendant(of: day, matching: find.text(total)));
        final rows = find.descendant(
          of: day,
          matching: find.byType(PolariscopeListTile),
        );
        expect(rows, findsWidgets);
        for (var i = 0; i < rows.evaluate().length; i++) {
          final row = rows.at(i);
          final tile = tester.widget<PolariscopeListTile>(row);
          final length = find.descendant(
            of: row,
            matching: find.byWidgetPredicate(
              (w) => w is Text && w.data != null && w == _trailing(tile),
            ),
          );
          expect(end(length), moreOrLessEquals(at, epsilon: 1));
        }
      },
    );
  }
}

/// The row's length: the Text under its trailing slot.
Widget? _trailing(PolariscopeListTile tile) {
  Widget? w = tile.trailing;
  while (w is SingleChildRenderObjectWidget && w is! Text) {
    w = w.child;
  }
  return w;
}
