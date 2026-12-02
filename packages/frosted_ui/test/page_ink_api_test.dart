// FrostedTheme.pageOf: the theme an app's own words straight on the page
// read. Over the look's own backdrop it is the theme as given; over the
// night sky by day its inks are the night's and its glass the day's. A
// backdrop's brightness, when the app gives it, stands for its measure.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  testWidgets("on the look's own backdrop the page's words keep the theme's "
      'ink', (tester) async {
    late FrostedThemeData given, page;
    await tester.pumpWidget(
      FrostedApp(
        theme: FrostedThemeData.opal(Brightness.light),
        brightness: Brightness.light,
        home: FrostedScaffold(
          body: Builder(
            builder: (context) {
              given = FrostedTheme.of(context);
              page = FrostedTheme.pageOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(identical(page, given), isTrue);
  });

  testWidgets(
    "an app's own words straight on the night sky read the page's theme",
    (tester) async {
      late FrostedThemeData given, page;
      await tester.pumpWidget(
        FrostedApp(
          theme: FrostedThemeData.opal(Brightness.light)
              .copyWith(backdrop: const FrostedBackdrop.night()),
          brightness: Brightness.light,
          home: FrostedScaffold(
            body: Builder(
              builder: (context) {
                given = FrostedTheme.of(context);
                page = FrostedTheme.pageOf(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final night = FrostedThemeData.opal(Brightness.dark);
      expect(page.colorScheme.textPrimary, night.colorScheme.textPrimary);
      expect(
        given.colorScheme.textPrimary,
        FrostedThemeData.opal(Brightness.light).colorScheme.textPrimary,
      );
      // Only the inks change: the glass is the theme's own.
      expect(page.glass, given.glass);
    },
  );

  testWidgets(
    "a backdrop the app calls dark takes the night's ink by day, whatever "
    'its colours',
    (tester) async {
      final day = FrostedThemeData.opal(Brightness.light);
      final night = FrostedThemeData.opal(Brightness.dark);
      for (final (backdrop, ink) in [
        // Light colours, but the app says the backdrop is dark.
        (
          const FrostedBackdrop.decoration(
            BoxDecoration(color: Color(0xFFF4F1EA)),
            brightness: Brightness.dark,
          ),
          night,
        ),
        (const FrostedBackdrop.plain(Color(0xFF101828)), night),
        (const FrostedBackdrop.plain(Color(0xFFF4F1EA)), day),
      ]) {
        late FrostedThemeData page;
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          FrostedApp(
            theme: day.copyWith(backdrop: backdrop),
            brightness: Brightness.light,
            home: FrostedScaffold(
              body: Builder(
                builder: (context) {
                  page = FrostedTheme.pageOf(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          page.colorScheme.textPrimary,
          ink.colorScheme.textPrimary,
          reason: '${backdrop.kind.name} ${backdrop.color}',
        );
      }
    },
  );

  test('a backdrop the app calls light or dark says so', () {
    const picture = AssetImage('trail.jpg');
    expect(
      const FrostedBackdrop.image(picture, brightness: Brightness.dark),
      isNot(const FrostedBackdrop.image(picture)),
    );
    expect(
      const FrostedBackdrop.image(
        picture,
        brightness: Brightness.dark,
      ).brightness,
      Brightness.dark,
    );
  });
}
