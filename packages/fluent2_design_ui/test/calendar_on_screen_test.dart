// A date field's calendar, wider than the field, opens from the field's start
// edge, moved only as far as keeps it whole in a desktop's narrow window, read
// from the left or from the right. (A phone's opens in a sheet.)
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final text in [1.0, 2.0]) {
      for (final place in [
        AlignmentDirectional.topStart,
        AlignmentDirectional.topEnd,
      ]) {
        testWidgets('${direction.name}, text at $text, the field at $place', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = text;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.pumpWidget(
            WidgetsApp(
              color: const Color(0xFF000000),
              supportedLocales: RawWidgetsLocalizations.supportedLocales,
              localizationsDelegates: const [
                RawWidgetsLocalizations.delegate,
                Fluent2Localizations.delegate,
              ],
              onGenerateRoute: (settings) => PageRouteBuilder<void>(
                settings: settings,
                pageBuilder: (context, _, _) => Directionality(
                  textDirection: direction,
                  child: Align(
                    alignment: place,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: 200,
                        child: Fluent2DatePicker(
                          semanticLabel: 'Due date',
                          value: DateTime(2026, 11, 20),
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byType(Fluent2DatePicker));
          await tester.pumpAndSettle();
          final field = tester.getRect(find.byType(Fluent2DatePicker));
          final panel = tester.getRect(
            find.ancestor(
              of: find.byType(Fluent2Calendar),
              matching: find.byWidgetPredicate(
                (widget) => '${widget.runtimeType}' == 'Fluent2PopoverSurface',
              ),
            ),
          );
          expect(panel.width, greaterThan(field.width));
          final start = direction == TextDirection.ltr
              ? field.left
              : field.right - panel.width;
          expect(panel.left, start.clamp(8, 382 - panel.width));
          expect(panel.right, lessThanOrEqualTo(382));
        }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
      }
    }
  }
}
