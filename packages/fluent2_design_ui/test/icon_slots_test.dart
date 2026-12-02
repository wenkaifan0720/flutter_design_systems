// An icon slot takes any widget; a Fluent2Icon fills as its part and the
// theme's iconFill ask.
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget _host(Widget child, {Fluent2IconFill? fill}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (BuildContext context, Widget? page) => Fluent2Host(
    light: fill == null
        ? null
        : Fluent2ThemeData.lapis().copyWith(iconFill: fill),
    brightness: Brightness.light,
    child: page!,
  ),
  home: Scaffold(body: Center(child: child)),
);

IconData _drawn(WidgetTester t) => t.widget<Icon>(find.byType(Icon)).icon!;

void main() {
  testWidgets('a Fluent2Icon fills under the pointer, as 1.x did', (t) async {
    await t.pumpWidget(
      _host(
        Fluent2Button(
          icon: const Fluent2Icon(Fluent2Icons.save),
          onPressed: () {},
          child: const Text('Save'),
        ),
      ),
    );
    expect(_drawn(t), Fluent2Icons.save);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(find.byType(Fluent2Button)));
    await t.pumpAndSettle();
    expect(_drawn(t), Fluent2Icons.saveFilled);
  });

  testWidgets('the theme says when a Fluent2Icon fills', (t) async {
    await t.pumpWidget(
      _host(
        Fluent2Button(
          icon: const Fluent2Icon(Fluent2Icons.save),
          onPressed: () {},
          child: const Text('Save'),
        ),
        fill: Fluent2IconFill.always,
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(_drawn(t), Fluent2Icons.saveFilled);
    await t.pumpWidget(
      _host(
        Fluent2Button(
          icon: const Fluent2Icon(Fluent2Icons.save),
          onPressed: () {},
          child: const Text('Save'),
        ),
        fill: Fluent2IconFill.never,
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(_drawn(t), Fluent2Icons.save);
  });

  testWidgets("a Fluent2Icon's own twin wins over Fluent's", (t) async {
    await t.pumpWidget(
      _host(
        const Fluent2Icon(Fluent2Icons.save, filled: Fluent2Icons.star),
        fill: Fluent2IconFill.always,
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(_drawn(t), Fluent2Icons.star);
  });

  testWidgets("any widget in an icon slot takes the part's size and ink", (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        Fluent2Button(
          icon: Builder(
            builder: (context) {
              final theme = IconTheme.of(context);
              return SizedBox.square(
                key: const ValueKey('glyph'),
                dimension: theme.size,
                child: ColoredBox(color: theme.color!),
              );
            },
          ),
          onPressed: () {},
          child: const Text('Save'),
        ),
      ),
    );
    final box = t.getSize(find.byKey(const ValueKey('glyph')));
    expect(box.width, greaterThan(0));
    expect(box.width, box.height);
  });
}
