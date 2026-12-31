import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_retro_desktop/design/theme.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';
import 'package:stint_core/stint_core.dart';

// The window decides how a page is arranged, never the look: a style with a
// slimmer frame has its columns at the same width as every other.
void main() {
  Future<void> open(WidgetTester tester, String? style, StintLaunch at) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintRetroDesktop(
        key: ValueKey(style),
        launch: at,
        repository: StintRepository(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  /// How many columns [style] has at the widths round which they change.
  Future<Map<double, int>> columns(
    WidgetTester tester,
    String? style,
    Place place,
    int Function() count,
  ) async {
    await open(tester, style, StintLaunch(place: place, preset: style));
    final found = <double, int>{};
    for (final width in [
      for (var at = 920.0; at <= 1012; at += 4) at,
      for (var at = 1160.0; at <= 1252; at += 4) at,
    ]) {
      tester.view.physicalSize = Size(width, 1600);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      found[width] = count();
    }
    return found;
  }

  for (final (place, count) in <(Place, int Function(WidgetTester))>[
    (
      Place.today,
      (tester) =>
          tester.getTopLeft(find.text('Needs you').first).dy <
              tester
                  .getBottomLeft(
                    find.bySemanticsIdentifier('stint-elapsed').first,
                  )
                  .dy
          ? 2
          : 1,
    ),
    (
      Place.projects,
      (tester) =>
          4 -
          {
            for (final name in [
              'Open studio',
              'Field guide',
              'Workshop series',
            ])
              tester.getTopLeft(find.text(name).last).dy,
          }.length,
    ),
  ]) {
    testWidgets('every style has ${place.name} in the same columns', (
      tester,
    ) async {
      final own = await columns(tester, null, place, () => count(tester));
      expect(own.values.toSet().length, greaterThan(1));
      for (final style in siteStyles.keys) {
        expect(
          await columns(tester, style, place, () => count(tester)),
          own,
          reason: style,
        );
      }
    });
  }
}
