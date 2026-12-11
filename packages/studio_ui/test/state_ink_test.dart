// An app's plain side gives a part's line its width and shape in every state, and an error keeps its own colour: a
// field, a choice or a date window in error lights its rim in Studio's danger, under a plain 2 px grey side as under
// a plain 2 px blue one. A colour the style gives the error state itself is drawn.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

import 'support/plain_page.dart';

typedef _Case = ({
  String name,
  StudioComponentThemes Function(StudioComponentThemes t, StudioStyle s) theme,
  Widget Function(bool error) part,
});

final List<_Case> _cases = [
  (
    name: 'a checkbox',
    theme: (t, s) => t.copyWith(checkbox: s),
    part: (error) => StudioCheckbox(
      value: false,
      onChanged: (_) {},
      isError: error,
      semanticLabel: 'Agree',
    ),
  ),
  (
    name: 'a text field',
    theme: (t, s) => t.copyWith(textField: s),
    part: (error) => SizedBox(
      width: 260,
      child: StudioTextField(
        labelText: 'Name',
        errorText: error ? 'Taken' : null,
      ),
    ),
  ),
  (
    name: 'an input group',
    theme: (t, s) => t.copyWith(textField: s),
    part: (error) => SizedBox(
      width: 260,
      child: StudioInputGroup(
        labelText: 'Site',
        leading: const Text('https://'),
        errorText: error ? 'Not found' : null,
      ),
    ),
  ),
  (
    name: 'a select',
    theme: (t, s) => t.copyWith(select: s),
    part: (error) => SizedBox(
      width: 260,
      child: StudioSelect<int>(
        labelText: 'Size',
        items: const [StudioSelectItem(value: 1, label: 'Small')],
        value: 1,
        onChanged: (_) {},
        errorText: error ? 'Pick another' : null,
      ),
    ),
  ),
  (
    name: 'a date field',
    theme: (t, s) => t.copyWith(textField: s),
    part: (error) => SizedBox(
      width: 260,
      child: StudioDatePicker(
        labelText: 'Air date',
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        errorText: error ? 'Pick a day' : null,
      ),
    ),
  ),
];

StudioStyle _plain(Color color) => StudioStyle(
  side: WidgetStatePropertyAll(BorderSide(color: color, width: 2)),
);

// The rims of the faces the part is moving to.
List<Color> _rims(WidgetTester tester) => [
  for (final s in tester.widgetList<AnimatedStudioSurface>(
    find.byType(AnimatedStudioSurface),
  ))
    s.decoration.edge,
];

// What says a fault on those faces: a recess's glow, a key's warmed fill.
List<Color> _faults(WidgetTester tester) => [
  for (final s in tester.widgetList<AnimatedStudioSurface>(
    find.byType(AnimatedStudioSurface),
  )) ...[s.decoration.recessGlow, s.decoration.fill],
];

void main() {
  for (final c in _cases) {
    testWidgets('${c.name} in error shows its fault under a plain side', (
      tester,
    ) async {
      final base = StudioThemeData.light();
      final danger = base.colors.danger;
      for (final color in const [Color(0xFF808080), Color(0xFF3060FF)]) {
        final data = base.copyWith(
          components: c.theme(base.components, _plain(color)),
        );
        Future<List<Color>> rims(bool error) async {
          await tester.pumpWidget(
            WidgetsApp(
              color: const Color(0xFF000000),
              pageRouteBuilder: studioPages,
              home: StudioTheme(
                data: data,
                child: Center(child: c.part(error)),
              ),
            ),
          );
          await tester.pumpAndSettle();
          return _rims(tester);
        }

        // At rest the plain side lights the rim in its own colour.
        expect(await rims(false), contains(color));
        // In error the side stays the app's; the fault is the material's: a
        // recess glows in the danger light, a key is warmed by it.
        final rest = _faults(tester);
        await rims(true);
        final wrong = _faults(tester);
        expect(wrong, isNot(orderedEquals(rest)), reason: 'under $color');
        if (c.name != 'a checkbox') {
          expect(
            wrong,
            contains(danger.withValues(alpha: 0.85)),
            reason: 'under $color',
          );
        }
      }
    });
  }

  testWidgets('a colour the style gives the error state is drawn', (
    tester,
  ) async {
    const mine = Color(0xFFFF8800);
    final base = StudioThemeData.light();
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: studioPages,
        home: StudioTheme(
          data: base,
          child: Center(
            child: StudioCheckbox(
              value: false,
              onChanged: (_) {},
              isError: true,
              semanticLabel: 'Agree',
              style: const StudioStyle(
                side: WidgetStateProperty.fromMap({
                  WidgetState.error: BorderSide(color: mine, width: 2),
                  WidgetState.any: BorderSide(
                    color: Color(0xFF808080),
                    width: 2,
                  ),
                }),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_rims(tester), contains(mine));
  });
}
