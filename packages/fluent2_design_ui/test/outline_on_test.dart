// An outline button has no fill that says it is on: Fluent gives it a thicker
// line then, `strokeWidthThicker` of useToggleButtonStyles.styles.ts.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

void _nothing([Object? _]) {}

void main() {
  for (final device in [
    Fluent2Device.web,
    Fluent2Device.windows,
    Fluent2Device.mobile,
  ]) {
    Future<Size> pump(WidgetTester t, Widget child) async {
      await t.pumpWidget(
        Fluent2App(
          device: device,
          brightness: Brightness.light,
          home: Center(child: child),
        ),
      );
      await t.pumpAndSettle();
      return t.getSize(find.byWidget(child));
    }

    // A phone's has a fill.
    final on = device == Fluent2Device.mobile ? 1.0 : 3.0;

    testWidgets('on ${device.name} a toggle button and an icon button', (
      t,
    ) async {
      for (final appearance in Fluent2ButtonAppearance.values) {
        final isOutline = appearance == Fluent2ButtonAppearance.outline;
        for (final make in [
          (bool value) => Fluent2ToggleButton(
            value: value,
            appearance: appearance,
            onChanged: _nothing,
            child: const Text('Bold'),
          ),
          (bool value) => Fluent2IconButton(
            const Fluent2Icon(Fluent2Icons.star),
            semanticLabel: 'Pin',
            selected: value,
            appearance: appearance,
            onPressed: _nothing,
          ),
        ]) {
          double line() => t
              .widget<Fluent2ButtonBox>(find.byType(Fluent2ButtonBox))
              .side!
              .width;
          final off = await pump(t, make(false));
          expect(line(), 1, reason: appearance.name);
          final chosen = await pump(t, make(true));
          expect(line(), isOutline ? on : 1, reason: appearance.name);
          expect(chosen, off, reason: '${appearance.name}: it keeps its size');
        }
      }
    });

    testWidgets('on ${device.name} a split button', (t) async {
      Widget make(bool selected) => Fluent2SplitButton(
        selected: selected,
        appearance: Fluent2ButtonAppearance.outline,
        onPressed: _nothing,
        actions: const [Fluent2SplitAction('Tasks', onPressed: _nothing)],
        child: const Text('List'),
      );
      List<double> lines() => [
        for (final half in t.widgetList<Fluent2ButtonBox>(
          find.byType(Fluent2ButtonBox),
        ))
          (half.border! as BorderDirectional).top.width,
      ];
      final off = await pump(t, make(false));
      expect(lines(), [1, 1]);
      final chosen = await pump(t, make(true));
      expect(lines(), [on, on]);
      expect(chosen, off);
    });
  }
}
