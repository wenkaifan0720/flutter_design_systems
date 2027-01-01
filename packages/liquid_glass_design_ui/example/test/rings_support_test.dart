import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'support/rings.dart';

// What walks along the rings sees one that is cut off, and only that, also on a part drawn smaller than it is laid out: a switch in a form. And
// it sees whether a chosen row without a ring says in its colour that the keyboard is on it.
void main() {
  Future<List<String>> walk(
    WidgetTester t, {
    required bool form,
    required bool cut,
  }) async {
    const window = Size(600, 300);
    t.view
      ..physicalSize = window * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    final part = GlassSwitch(
      value: true,
      semanticLabel: 'Reminders',
      onChanged: (_) {},
    );
    final Widget whole = cut ? ClipRect(child: part) : part;
    await t.pumpWidget(
      GlassApp(
        home: GlassDeviceScope(
          device: GlassDevice.desktop,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: form
                ? GlassListSection(
                    margin: EdgeInsets.zero,
                    children: [
                      GlassListRow(
                        title: const Text('Reminders'),
                        trailing: whole,
                      ),
                    ],
                  )
                : Center(child: whole),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    final (:rings, :faults) = await walkRings(
      t,
      window: window,
      accent: const Color(0xFF0088FF),
      name: (_) => 'The switch',
    );
    expect(rings, 1);
    return faults;
  }

  for (final form in [true, false]) {
    final where = form ? 'in a list' : 'on a page';
    testWidgets('a whole ring $where is no fault', (t) async {
      expect(await walk(t, form: form, cut: false), isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a ring $where that is cut off is found', (t) async {
      expect(await walk(t, form: form, cut: true), hasLength(1));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  for (final (what, chosen, color, faults) in [
    ('in the accent with the keyboard alone', true, _withKeys, 0),
    ('always in the accent', true, _always, 1),
    ('never in the accent', true, _never, 1),
    ('that isn\'t chosen', false, _withKeys, 1),
  ]) {
    testWidgets('a row without a ring, $what', (t) async {
      const window = Size(600, 300);
      t.view
        ..physicalSize = window * 2
        ..devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        GlassApp(
          home: Column(
            children: [
              Semantics(
                selected: chosen,
                child: Focus(
                  child: Builder(
                    builder: (context) => ColoredBox(
                      color: color(Focus.of(context).hasFocus),
                      child: const SizedBox(width: 200, height: 40),
                    ),
                  ),
                ),
              ),
              GlassSwitch(
                value: true,
                semanticLabel: 'Reminders',
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      final walked = await walkRings(
        t,
        window: window,
        accent: const Color(0xFF0088FF),
        name: (_) => 'The row',
      );
      expect(walked.rings, 1);
      expect(walked.faults, hasLength(faults));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}

Color _withKeys(bool keys) => keys ? _always(keys) : _never(keys);
Color _always(bool keys) => const Color(0xFF0088FF);
Color _never(bool keys) => const Color(0xFFDDDDDD);
