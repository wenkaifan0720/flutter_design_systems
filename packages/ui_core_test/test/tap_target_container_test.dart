// The tap target check reads the scope round each control, and measures a
// control whose node is a container's (a list item's index, a merge round a
// tile) by the box that declares its tap.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _scoped(double floor, Widget child) => RawTapTargetScope(
  targets: RawTapTargets(touch: Size.square(floor)),
  child: child,
);

// A switch laid out at its track, 60 by 40.
Widget _switch(String label) => Semantics(
  label: label,
  child: Switch(
    value: true,
    onChanged: (_) {},
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ),
);

void main() {
  testWidgets('a scope declared below where the check starts holds the '
      'controls under it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => _scoped(48, child!),
        home: Scaffold(body: Center(child: _switch('Vibrate'))),
      ),
    );
    final report = await tester.runDesignCheck(const DesignTapTargetCheck());
    expect(report.problems, [
      allOf(
        contains('"Vibrate"'),
        contains('under the 48 × 48 a finger needs'),
      ),
    ]);
  });

  testWidgets('each control is held to the scope round it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _scoped(48, _switch('Strict')),
                const SizedBox(height: 24),
                _scoped(32, _switch('Loose')),
              ],
            ),
          ),
        ),
      ),
    );
    final report = await tester.runDesignCheck(const DesignTapTargetCheck());
    expect(report.problems, [allOf(contains('"Strict"'), contains('48 × 48'))]);
  });

  testWidgets('stock Material rows in a list pass: a padded text field, '
      'tiles and a switch tile', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(labelText: 'Display name'),
                ),
              ),
              ListTile(title: const Text('Account'), onTap: () {}),
              SwitchListTile(
                title: const Text('Notifications'),
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      await tester.runDesignCheck(const DesignTapTargetCheck()),
      hasNoDesignProblems,
    );
  });

  testWidgets('a node in a list that declares a tap past its reach is still '
      'named', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              Semantics(
                container: true,
                button: true,
                label: 'Wide',
                onTap: () {},
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: () {},
                    child: const SizedBox.square(dimension: 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final report = await tester.runDesignCheck(const DesignTapTargetCheck());
    expect(report.problems, [
      allOf(contains('"Wide"'), contains('a screen reader outlines 800 × 48')),
    ]);
  });
}
