// Family-wide rules: keys in a row share a height, icons that point along
// the reading direction mirror, and the night palette tells its fill from
// its warning.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  group('keys in a row share a height', () {
    for (final (name, locale, scale) in const [
      ('English', Locale('en'), 1.0),
      ('Arabic', Locale('ar'), 1.0),
      ('large text', Locale('en'), 2.0),
    ]) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: PixelApp(
              locale: locale,
              supportedLocales: const [Locale('en'), Locale('ar')],
              home: Align(
                alignment: Alignment.topLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PixelButton(onPressed: () {}, child: const Text('Save')),
                    PixelIconButton(
                      icon: const PixelIcon(PixelIcons.edit),
                      semanticLabel: 'Edit',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(PixelIconButton)).height,
          tester.getSize(find.byType(PixelButton)).height,
        );
      });
    }
  });

  test('icons that point along the reading direction mirror', () {
    for (final icon in [
      PixelIcons.back,
      PixelIcons.forward,
      PixelIcons.chevronStart,
      PixelIcons.chevronEnd,
      PixelIcons.list,
      PixelIcons.tasks,
    ]) {
      expect(icon.directional, isTrue, reason: icon.name);
    }
  });

  test('at night the fill, the warning and the danger differ in hue', () {
    final c = PixelColors.night();
    double hue(Color color) => HSVColor.fromColor(color).hue;
    double apart(double a, double b) {
      final d = (a - b).abs() % 360;
      return d > 180 ? 360 - d : d;
    }

    expect(apart(hue(c.fill.face), hue(c.warning.face)), greaterThan(15));
    expect(apart(hue(c.warning.face), hue(c.danger.face)), greaterThan(15));
  });
}
