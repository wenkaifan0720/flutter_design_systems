// What an app makes its own stays Appliance: a destination wears the app's
// own glyph (and another while current) through the key's IconTheme; a
// green or red signal turns the ready or danger lamp away from it; another
// face brings its own cap height; a form's field takes a style.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

double _apart(Color a, Color b) {
  final d = (HSLColor.fromColor(a).hue - HSLColor.fromColor(b).hue).abs() % 360;
  return d > 180 ? 360 - d : d;
}

Widget _app(Widget child) => ApplianceApp(home: ApplianceScreen(body: child));

void main() {
  testWidgets('a destination wears its own glyph, and another while current', (
    tester,
  ) async {
    double? size;
    await tester.pumpWidget(
      _app(
        ApplianceNavigationBar(
          destinations: [
            ApplianceDestination(
              icon: Builder(
                builder: (context) {
                  size = IconTheme.of(context).size;
                  return const SizedBox(key: ValueKey('home'));
                },
              ),
              selectedIcon: const SizedBox(key: ValueKey('home, current')),
              label: const Text('Home'),
            ),
            const ApplianceDestination(
              icon: SizedBox(key: ValueKey('basket')),
              label: Text('Basket'),
            ),
          ],
          selectedIndex: 1,
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(find.byKey(const ValueKey('home, current')), findsNothing);
    expect(size, 20);
    await tester.pumpWidget(
      _app(
        ApplianceNavigationBar(
          destinations: const [
            ApplianceDestination(
              icon: SizedBox(key: ValueKey('home')),
              selectedIcon: SizedBox(key: ValueKey('home, current')),
              label: Text('Home'),
            ),
            ApplianceDestination(
              icon: SizedBox(key: ValueKey('basket')),
              label: Text('Basket'),
            ),
          ],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home, current')), findsOneWidget);
    expect(find.byKey(const ValueKey('home')), findsNothing);
    expect(find.byKey(const ValueKey('basket')), findsOneWidget);
  });

  group('a signal in a lamp\'s hue turns that lamp away', () {
    for (final b in Brightness.values) {
      test('green and red brands (${b.name})', () {
        // A blue signal stands apart from both lamps.
        final base = ApplianceColors.from(
          brightness: b,
          signal: const Color(0xFF2F6BC2),
        );
        final green = ApplianceColors.from(
          brightness: b,
          signal: const Color(0xFF0A7D4F),
        );
        expect(
          _apart(green.ready, const Color(0xFF0A7D4F)),
          greaterThanOrEqualTo(30),
        );
        expect(green.danger, base.danger);
        final red = ApplianceColors.from(
          brightness: b,
          signal: const Color(0xFFD0021B),
        );
        expect(
          _apart(red.danger, const Color(0xFFD0021B)),
          greaterThanOrEqualTo(30),
        );
        expect(red.ready, base.ready);
        // At the lamp's own tone, so it stands on the plastic as it did.
        expect(
          RawHct.fromColor(red.danger).tone,
          closeTo(RawHct.fromColor(base.danger).tone, 1),
        );
        // Warm's own orange stands apart from red already.
        final warm = ApplianceColors.from(
          brightness: b,
          signal: const Color(0xFFEE6A26),
        );
        expect(warm.danger, base.danger);
        expect(warm.ready, base.ready);
      });
    }
  });

  test('another face brings its cap height', () {
    final barlow = ApplianceThemeData.light();
    final jost = ApplianceThemeData.from(
      brightness: Brightness.light,
      typeface: const RawTypeface(family: 'Jost', capHeight: 0.68),
    );
    expect(barlow.capHeightFactor, 0.7);
    expect(jost.capHeightFactor, 0.68);
    expect(jost.textTheme.body.fontFamily, 'Jost');
    expect(
      barlow
          .copyWith(typeface: const RawTypeface(family: 'X', capHeight: 0.72))
          .capHeightFactor,
      0.72,
    );
    // A face does not blend: its cap height steps with it at half way.
    expect(ApplianceThemeData.lerp(barlow, jost, 0.4).capHeightFactor, 0.7);
    expect(ApplianceThemeData.lerp(barlow, jost, 0.5).capHeightFactor, 0.68);
    expect(jost == jost.copyWith(), isTrue);
    expect(
      jost ==
          jost.copyWith(
            typeface: const RawTypeface(family: 'Jost', capHeight: 0.7),
          ),
      isFalse,
    );
  });

  testWidgets("a form's field takes a style", (tester) async {
    const style = ApplianceStyle();
    await tester.pumpWidget(
      _app(
        const ApplianceForm(
          child: ApplianceTextFormField(labelText: 'Postcode', style: style),
        ),
      ),
    );
    expect(
      tester.widget<ApplianceTextField>(find.byType(ApplianceTextField)).style,
      same(style),
    );
  });
}
