// A calendar's month keys are icon keys: a theme that makes its icon buttons
// round makes them round, too.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a month key has the corners of the icon buttons', (
    tester,
  ) async {
    await tester.pumpWidget(
      ApplianceApp(
        theme: ApplianceThemeData(
          colors: ApplianceColors.light,
          iconButtonStyle: ApplianceIconButton.styleFrom(
            corners: const RawCorners.all(RawCorner.full),
          ),
        ),
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ApplianceIconButton(
                icon: const SizedBox(),
                semanticLabel: 'Search',
                onPressed: () {},
              ),
              const SizedBox(width: 358, child: ApplianceCalendar()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ApplianceSurfaceDecoration faceOf(String label) => tester
        .widget<AnimatedApplianceSurface>(
          find.descendant(
            of: find.byWidgetPredicate(
              (widget) => widget is RawButton && widget.semanticLabel == label,
            ),
            matching: find.byType(AnimatedApplianceSurface),
          ),
        )
        .decoration;
    final button = faceOf('Search').corners;
    expect(button, const RawCorners.all(RawCorner.full));
    final words = RawWidgetsLocalizations.of(
      tester.element(find.byType(ApplianceCalendar)),
    );
    expect(faceOf(words.previousMonthTooltip).corners, button);
    expect(faceOf(words.nextMonthTooltip).corners, button);
  });
}
