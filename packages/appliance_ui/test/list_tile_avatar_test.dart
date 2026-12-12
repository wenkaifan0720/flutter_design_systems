// An avatar at a row's start stands at its own size, its initials whole
// inside its disc; a glyph keeps its 24 px slot, and an avatar told a smaller
// place draws its initials smaller with it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _glyph = Icon(IconData(0xe900), size: 20);

// The initials drawn inside the disc, corners and all.
void _expectInside(WidgetTester tester, {required double side}) {
  final disc = tester.getRect(find.byType(ApplianceAvatar));
  expect(disc.width, moreOrLessEquals(side, epsilon: .01));
  expect(disc.height, moreOrLessEquals(side, epsilon: .01));
  final words = tester.getRect(find.text('MW'));
  for (final corner in [
    words.topLeft,
    words.topRight,
    words.bottomLeft,
    words.bottomRight,
  ]) {
    expect((corner - disc.center).distance, lessThanOrEqualTo(side / 2));
  }
}

void main() {
  setUpAll(applianceLoadFonts);

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      testWidgets('an avatar in a row, $width wide, ${direction.name}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        for (final scale in const [1.0, 2.0]) {
          await tester.pumpWidget(
            ApplianceApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Center(
                child: ApplianceListGroup(
                  children: [
                    ApplianceListTile(
                      leading: const ApplianceAvatar(name: 'Maya West'),
                      title: const Text('Maya West'),
                      subtitle: const Text('Field recording'),
                      onTap: () {},
                    ),
                    ApplianceListTile(
                      leading: _glyph,
                      title: const Text('Notifications'),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          _expectInside(tester, side: 40 * scale);
          final row = tester.getRect(find.byType(ApplianceListTile).first);
          final disc = tester.getRect(find.byType(ApplianceAvatar));
          expect(disc.top, greaterThanOrEqualTo(row.top + 4));
          expect(disc.bottom, lessThanOrEqualTo(row.bottom - 4));
        }
      });
    }
  }

  testWidgets('a glyph keeps its slot, and its row its height', (tester) async {
    await tester.pumpWidget(
      ApplianceApp(
        home: Center(
          child: ApplianceListGroup(
            children: [
              ApplianceListTile(
                leading: _glyph,
                title: const Text('Notifications'),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getRect(find.byType(ApplianceListTile));
    final glyph = tester.getRect(find.byIcon(_glyph.icon!));
    final title = tester.getRect(find.text('Notifications'));
    expect(row.height, 56);
    // 2 px of slot either side of a 20 px glyph, then the row's gap.
    expect(title.left - glyph.right, 2 + ApplianceSpacing.medium);
  });

  testWidgets('an avatar told a smaller place shrinks its initials', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ApplianceApp(
        home: Center(
          child: SizedBox.square(
            dimension: 24,
            child: ApplianceAvatar(name: 'Maya West'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _expectInside(tester, side: 24);
  });
}
