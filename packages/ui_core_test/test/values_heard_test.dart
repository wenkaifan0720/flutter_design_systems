// The check finds a part whose value a Mac leaves out, and no other.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/values_heard.dart';

Widget _app(Widget home) =>
    Directionality(textDirection: TextDirection.ltr, child: home);

const _bar = SizedBox(width: 80, height: 20);

void main() {
  testValuesHeard(
    app: _app,
    widgets: {
      'a ring': () =>
          const RawValueSemantics(label: 'Storage', value: '70%', child: _bar),
      'a slider': () =>
          Semantics(slider: true, label: 'Volume', value: '30%', child: _bar),
      'a button': () =>
          Semantics(button: true, label: 'Ink', value: 'blue', child: _bar),
      'a box that is mixed': () => RawButton(
        role: RawButtonRole.checkbox,
        mixed: true,
        onPressed: () {},
        builder: (context, states, _) => const Text('All photos'),
      ),
      'a group': () => Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Day',
        value: 'Friday',
        child: const Text('1'),
      ),
      'page dots without a name': () => Semantics(value: '3 of 5', child: _bar),
    },
  );

  testWidgets('a value and a mixed box that are not heard are found', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            Semantics(
              container: true,
              label: 'Storage',
              value: '70%',
              child: _bar,
            ),
            Semantics(
              container: true,
              checked: false,
              mixed: true,
              label: 'All photos',
              child: _bar,
            ),
            Semantics(
              container: true,
              toggled: true,
              label: 'Sync',
              value: 'daily',
              child: _bar,
            ),
            MergeSemantics(
              child: Semantics(
                value: 'done',
                child: const Column(children: [Text('Pay'), Text('Card')]),
              ),
            ),
          ],
        ),
      ),
    );
    expect(lostValues(tester), [
      '"Storage": "70%"',
      '"All photos": "mixed"',
      '"Sync": "daily"',
      '"Pay, Card": "done"',
    ]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
