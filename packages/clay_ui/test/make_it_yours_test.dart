// What an app makes its own stays Clay: a destination wears the app's own
// glyph (and another while current) at the dock's icon size; a dialog takes a
// glyph over its title; another face brings its own cap height; a press
// settles within 150 ms; a toast stays 4 s, 10 s with an action, and persist
// keeps one until it is dismissed.
import 'dart:async';

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget child) => ClayApp(home: ClayScreen(body: child));

Future<BuildContext> _page(WidgetTester tester) async {
  late BuildContext at;
  await tester.pumpWidget(
    ClayApp(
      home: Builder(
        builder: (context) {
          at = context;
          return const ClayScreen(body: SizedBox());
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return at;
}

ClayNavigationBar _bar(int selected) => ClayNavigationBar(
  destinations: const [
    ClayDestination(
      icon: SizedBox(key: ValueKey('home')),
      selectedIcon: SizedBox(key: ValueKey('home, current')),
      label: Text('Home'),
    ),
    ClayDestination(
      icon: SizedBox(key: ValueKey('basket')),
      label: Text('Basket'),
    ),
  ],
  selectedIndex: selected,
  onDestinationSelected: (_) {},
);

void main() {
  testWidgets('a destination wears its own glyph, and another while current', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_bar(1)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(find.byKey(const ValueKey('home, current')), findsNothing);
    final size = IconTheme.of(
      tester.element(find.byKey(const ValueKey('home'))),
    ).size;
    expect(size, isNotNull);
    final slot = find
        .ancestor(
          of: find.byKey(const ValueKey('home')),
          matching: find.byType(Center),
        )
        .first;
    expect(tester.getSize(slot), Size.square(size!));
    await tester.pumpWidget(_app(_bar(0)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home, current')), findsOneWidget);
    expect(find.byKey(const ValueKey('home')), findsNothing);
    expect(find.byKey(const ValueKey('basket')), findsOneWidget);
  });

  testWidgets('a dialog takes a glyph over its title, out of what is read', (
    tester,
  ) async {
    final context = await _page(tester);
    unawaited(
      showClayDialog<void>(
        context: context,
        builder: (_) => const ClayDialog(
          title: Text('Archive the habit?'),
          icon: SizedBox(key: ValueKey('glyph')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final glyph = tester.getRect(
      find
          .ancestor(
            of: find.byKey(const ValueKey('glyph')),
            matching: find.byType(ExcludeSemantics),
          )
          .first,
    );
    final title = tester.getRect(find.text('Archive the habit?'));
    expect(glyph.bottom, lessThanOrEqualTo(title.top));
    expect(glyph.left, moreOrLessEquals(title.left, epsilon: 0.5));
    expect(glyph.size, const Size.square(24));
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('glyph')),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });

  test(
    "another face sets the type and its cap height, stepping at half way",
    () {
      final rubik = ClayThemeData.clay(Brightness.light);
      expect(rubik.capHeightFactor, closeTo(0.70, 0.01));
      const nunito = RawTypeface(family: 'Nunito', capHeight: 0.66);
      final other = ClayThemeData.from(
        accent: const Color(0xFFFF8A3D),
        brightness: Brightness.light,
        typeface: nunito,
      );
      expect(other.capHeightFactor, 0.66);
      expect(other.textTheme.body.fontFamily, 'Nunito');
      final mine = rubik.copyWith(
        typeface: const RawTypeface(family: 'Mine', capHeight: 0.72),
      );
      expect(mine.capHeightFactor, 0.72);
      expect(mine.textTheme.label.fontFamily, 'Mine');
      expect(mine.textTheme.label.fontSize, rubik.textTheme.label.fontSize);
      expect(ClayThemeData.lerp(rubik, other, 0.4).typeface, rubik.typeface);
      expect(ClayThemeData.lerp(rubik, other, 0.6).typeface, nunito);
      expect(rubik.copyWith(typeface: nunito), isNot(rubik));
      expect(rubik.copyWith(typeface: nunito).hashCode, isNot(rubik.hashCode));
    },
  );

  test('a press settles within 150 ms', () {
    final spring = const RawMotionPolicy().spatial(
      dampingRatio: ClayMotion.standard.pressSpring.dampingRatio,
      stiffness: ClayMotion.standard.pressSpring.stiffness,
    );
    final s = SpringSimulation(spring, 0, 1, 0);
    for (var ms = 150; ms <= 600; ms += 10) {
      expect((s.x(ms / 1000) - 1).abs(), lessThan(0.01), reason: '${ms}ms');
    }
  });

  testWidgets('a toast stays 4 s', (tester) async {
    showClayToast(await _page(tester), 'Saved');
    await tester.pump(const Duration(milliseconds: 3800));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('one with an action stays 10 s', (tester) async {
    showClayToast(
      await _page(tester),
      'Habit archived',
      actionLabel: 'Undo',
      onAction: () {},
    );
    await tester.pump(const Duration(milliseconds: 9800));
    expect(find.text('Habit archived'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Habit archived'), findsNothing);
  });

  testWidgets('persist keeps it until it is dismissed', (tester) async {
    final toast = showClayToast(await _page(tester), 'Offline', persist: true);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Offline'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsNothing);
  });
}
