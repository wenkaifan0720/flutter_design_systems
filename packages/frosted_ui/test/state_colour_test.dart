// A state keeps its colour on an app's side: a plain side given through the
// theme sets the width and shape for every state; a wrong field or select
// keeps the danger's tint on it, a disabled field its fade and a disabled
// radio its opening; only a style that names the state gives it the app's.
// By day and by night.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

const _grey = Color(0xFF8A8A8A);
const _green = Color(0x3300A651);
const _side = BorderSide(width: 2, color: _grey);

FrostedThemeData _sided(Brightness brightness, FrostedStyle style) {
  final base = FrostedThemeData.opal(brightness);
  return base.copyWith(
    components: base.components.copyWith(textField: style, radio: style),
  );
}

Future<void> _show(
  WidgetTester tester,
  FrostedThemeData theme,
  Brightness brightness,
  List<Widget> parts,
) async {
  tester.view.physicalSize = const Size(600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      brightness: brightness,
      home: FrostedScaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(spacing: 16, children: parts),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The glass of each well on the page, in order.
List<FrostedGlass> _wells() => [
  for (final well in find.byType(FrostedWell).evaluate())
    find
            .descendant(
              of: find.byWidget(well.widget),
              matching: find.byType(FrostedGlass),
            )
            .evaluate()
            .first
            .widget
        as FrostedGlass,
];

FrostedFade _fadeOf(Element well) =>
    find
            .descendant(
              of: find.byWidget(well.widget),
              matching: find.byType(FrostedFade),
            )
            .evaluate()
            .first
            .widget
        as FrostedFade;

void main() {
  for (final brightness in Brightness.values) {
    final plain = FrostedStyle.from(side: _side);

    testWidgets('${brightness.name}: a wrong field keeps the danger tint on '
        'a plain 2 px side', (tester) async {
      final theme = _sided(brightness, plain);
      await _show(tester, theme, brightness, [
        FrostedTextField(labelText: 'Name', onChanged: (_) {}),
        FrostedTextField(
          labelText: 'Code',
          errorText: 'Not a code',
          onChanged: (_) {},
        ),
      ]);
      final [ok, wrong] = _wells();
      for (final well in [ok, wrong]) {
        expect(well.edge, _grey);
        expect(well.edges, const EdgeInsets.all(2));
      }
      expect(ok.overlayColor, isNull);
      expect(wrong.overlayColor, theme.colorScheme.overTint);
    });

    testWidgets('${brightness.name}: a wrong select keeps the danger tint', (
      tester,
    ) async {
      final theme = _sided(brightness, plain);
      await _show(tester, theme, brightness, [
        FrostedSelect<String>(
          labelText: 'Room',
          errorText: 'Pick a room',
          options: const [FrostedSelectOption('k', Text('Kitchen'))],
          onChanged: (_) {},
        ),
      ]);
      final [wrong] = _wells();
      expect(wrong.edge, _grey);
      expect(wrong.edges, const EdgeInsets.all(2));
      expect(wrong.overlayColor, theme.colorScheme.overTint);
    });

    testWidgets('${brightness.name}: a disabled field keeps its fade', (
      tester,
    ) async {
      await _show(tester, _sided(brightness, plain), brightness, [
        FrostedTextField(labelText: 'Name', onChanged: (_) {}),
        FrostedTextField(labelText: 'Code', enabled: false, onChanged: (_) {}),
      ]);
      final [ok, off] = find.byType(FrostedWell).evaluate().toList();
      expect(_fadeOf(ok).opacity, 1);
      // The field dims once as a whole, its label and words with its well:
      // the well takes no second fade of its own.
      expect(_fadeOf(off).opacity, 1);
      final whole = tester.widget<FrostedFade>(
        find
            .ancestor(
              of: find.byWidget(off.widget),
              matching: find.byType(FrostedFade),
            )
            .first,
      );
      expect(whole.opacity, FrostedChromeMetrics.disabledOpacity);
      expect(_wells()[1].edges, const EdgeInsets.all(2));
    });

    testWidgets('${brightness.name}: a disabled radio keeps its opening', (
      tester,
    ) async {
      Future<FrostedGlass> mark(FrostedThemeData theme) async {
        await _show(tester, theme, brightness, [
          FrostedRadioGroup<String>(
            labelText: 'Plan',
            value: 'a',
            onChanged: (_) {},
            options: const [
              FrostedRadio('a', Text('Annual')),
              FrostedRadio('b', Text('Monthly'), enabled: false),
            ],
          ),
        ]);
        return find
                .descendant(
                  of: find.byType(FrostedRadio<String>).last,
                  matching: find.byType(FrostedGlass),
                )
                .evaluate()
                .first
                .widget
            as FrostedGlass;
      }

      final own = await mark(FrostedThemeData.opal(brightness));
      final sided = await mark(_sided(brightness, plain));
      expect(sided.color, own.color);
      expect(sided.material, own.material);
      expect(sided.edge, _grey);
      expect(sided.edges, const EdgeInsets.all(2));
    });

    testWidgets("${brightness.name}: a style that names the error gives it "
        "the app's", (tester) async {
      final named = FrostedStyle(
        side: const WidgetStatePropertyAll(_side),
        overlayColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.error) ? _green : null,
        ),
      );
      await _show(tester, _sided(brightness, named), brightness, [
        FrostedTextField(
          labelText: 'Code',
          errorText: 'Not a code',
          onChanged: (_) {},
        ),
      ]);
      final [wrong] = _wells();
      expect(wrong.overlayColor, _green);
      expect(wrong.edges, const EdgeInsets.all(2));
    });
  }
}
