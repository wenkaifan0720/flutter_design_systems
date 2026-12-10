// A lone StudioRadio says when it is wrong, as a checkbox does: `isError`, or
// a StudioFormField in error round it, lights its edge in danger and a screen
// reader hears it as invalid (decision 2 of the round-2 state audit).
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

const _themes = [Brightness.light, Brightness.dark];

Widget _radio({bool isError = false}) => Align(
  alignment: AlignmentDirectional.centerStart,
  heightFactor: 1,
  child: StudioRadio<int>(
    value: 1,
    groupValue: 2,
    onChanged: (_) {},
    semanticLabel: 'Monthly',
    isError: isError,
  ),
);

Finder _key() => find
    .ancestor(
      of: find.byType(StudioControlLamp),
      matching: find.byType(AnimatedStudioSurface),
    )
    .first;

void main() {
  final cases = <String, Widget Function(bool wrong)>{
    'isError': (wrong) => _radio(isError: wrong),
    'a field in error round it': (wrong) => StudioFormField(
      labelText: 'Plan',
      errorText: wrong ? 'Choose a plan' : null,
      child: _radio(),
    ),
  };
  for (final MapEntry(key: name, value: make) in cases.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        final how = '(${brightness.name}, ${direction.name})';
        testWidgets('a radio in error by $name lights its edge $how', (
          tester,
        ) async {
          await showPart(
            tester,
            make(false),
            brightness: brightness,
            direction: direction,
          );
          final ok = await partPixels(tester);
          await showPart(
            tester,
            make(true),
            brightness: brightness,
            direction: direction,
          );
          expect(
            edgeChange(tester, ok, await partPixels(tester), _key()),
            readsAtAGlance,
          );
        });
      }
    }
    testWidgets('a radio in error by $name is heard as invalid', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      SemanticsValidationResult heard() => tester
          .getSemantics(find.bySemanticsLabel('Monthly'))
          .getSemanticsData()
          .validationResult;
      await showPart(tester, make(false));
      expect(heard(), SemanticsValidationResult.none);
      await showPart(tester, make(true));
      expect(heard(), SemanticsValidationResult.invalid);
      handle.dispose();
    });
  }
}
