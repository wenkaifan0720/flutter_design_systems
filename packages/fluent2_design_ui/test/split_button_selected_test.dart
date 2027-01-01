// A split button that turns something on and off: both its halves show that it
// is on, and a screen reader hears it of the first.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

void main() {
  late int presses;

  setUp(() => presses = 0);

  Future<Fluent2ThemeData> pump(
    WidgetTester t,
    Fluent2Device device, {
    required bool? selected,
    Brightness brightness = Brightness.light,
    Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.secondary,
    Fluent2Style? style,
  }) async {
    await t.pumpWidget(
      Fluent2App(
        device: device,
        brightness: brightness,
        home: Center(
          child: Fluent2SplitButton(
            icon: const Fluent2Icon(Fluent2Icons.textBulletListLtr),
            selected: selected,
            appearance: appearance,
            style: style,
            onPressed: () => presses++,
            actions: [Fluent2SplitAction('Tasks', onPressed: () {})],
            child: const Text('Bullets'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return t.element(find.byType(Fluent2SplitButton)).fluent2Theme;
  }

  List<Color> fills(WidgetTester t) => [
    for (final half in t.widgetList<Fluent2ButtonBox>(
      find.byType(Fluent2ButtonBox),
    ))
      half.colors.fill,
  ];

  // The line between the halves.
  Color line(WidgetTester t) => t
      .widgetList<ColoredBox>(
        find.descendant(
          of: find.byType(Fluent2SplitButton),
          matching: find.byType(ColoredBox),
        ),
      )
      .singleWhere((box) => box.child == null)
      .color;

  for (final device in [
    Fluent2Device.web,
    Fluent2Device.windows,
    Fluent2Device.mobile,
  ]) {
    testWidgets('on ${device.name} both halves are as a toggle button', (
      t,
    ) async {
      for (final appearance in Fluent2ButtonAppearance.values) {
        for (final selected in [false, true]) {
          final theme = await pump(
            t,
            device,
            selected: selected,
            appearance: appearance,
          );
          final own = Fluent2ButtonColors.of(
            theme,
            appearance,
            Fluent2Press.rest,
            checked: selected,
          );
          expect(fills(t), [
            own.fill,
            own.fill,
          ], reason: '${appearance.name}, $selected');
          expect(
            find.byIcon(
              selected
                  ? Fluent2Icons.textBulletListLtrFilled
                  : Fluent2Icons.textBulletListLtr,
            ),
            findsOneWidget,
            reason: '${appearance.name}, $selected',
          );
        }
      }
    });
  }

  testWidgets('on Windows it is accented, with a dark line between the '
      'halves', (t) async {
    for (final brightness in Brightness.values) {
      final off = await pump(
        t,
        Fluent2Device.windows,
        selected: false,
        brightness: brightness,
      );
      expect(line(t), off.colors.neutralStroke1);
      final on = await pump(
        t,
        Fluent2Device.windows,
        selected: true,
        brightness: brightness,
      );
      // `AccentFillColorDefaultBrush`, as a primary button has.
      final accent = Fluent2ButtonColors.of(
        on,
        Fluent2ButtonAppearance.primary,
        Fluent2Press.rest,
      ).fill;
      expect(fills(t), [accent, accent]);
      // `ControlStrokeColorOnAccentTertiary` of Common_themeresources_any.xaml.
      expect(line(t), const Color(0x37000000));
    }
  });

  testWidgets('in high contrast the line between the halves is seen', (
    t,
  ) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(t, Fluent2Device.windows, selected: true);
    expect(line(t).withValues(alpha: 1), line(t));
    expect(fills(t), isNot(contains(line(t))));
  });

  testWidgets('a style for what is on is for both halves', (t) async {
    const green = Color(0xFF107C10);
    final style = Fluent2Style(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? green : null,
      ),
    );
    await pump(t, Fluent2Device.web, selected: true, style: style);
    expect(fills(t), [green, green]);
    await pump(t, Fluent2Device.web, selected: false, style: style);
    expect(fills(t), isNot(contains(green)));
  });

  testWidgets('a screen reader hears whether it is on', (t) async {
    final semantics = t.ensureSemantics();
    for (final selected in [null, false, true]) {
      await pump(t, Fluent2Device.web, selected: selected);
      expect(
        find.semantics.byLabel('Bullets').evaluate().single,
        isSemantics(
          label: 'Bullets',
          isButton: true,
          hasSelectedState: selected != null,
          isSelected: selected ?? false,
          hasTapAction: true,
        ),
        reason: '$selected',
      );
    }
    await t.tap(find.text('Bullets'));
    expect(presses, 1);
    semantics.dispose();
  });
}
