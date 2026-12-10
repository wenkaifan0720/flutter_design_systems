// Every Studio part that takes a value says when it is wrong (ui_core 3.4.0's
// round of error states): a radio group, a stepper and a time picker take
// errorText, as a text field does: the message and its lamp under them, the
// danger light on their edge, the keyboard's focus light inside it, and each
// radio and the stepper heard as invalid. A field in error round them does
// the same.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

const _themes = [Brightness.light, Brightness.dark];

Widget _radios({String? errorText, String? value = 'aac'}) =>
    StudioRadioGroup<String>(
      options: const ['mp3', 'aac', 'wav'],
      value: value,
      labelOf: (f) => f.toUpperCase(),
      onChanged: (_) {},
      errorText: errorText,
    );

Widget _stepper({String? errorText}) => Align(
  alignment: AlignmentDirectional.centerStart,
  heightFactor: 1,
  child: StudioStepper(
    value: 3,
    min: 1,
    max: 9,
    semanticLabel: 'Copies',
    onChanged: (_) {},
    errorText: errorText,
  ),
);

Widget _time({String? errorText}) => Align(
  alignment: AlignmentDirectional.centerStart,
  heightFactor: 1,
  child: StudioTimePicker(
    value: const StudioTime(hour: 9, minute: 30),
    onChanged: (_) {},
    errorText: errorText,
  ),
);

// The surfaces whose edge says the state.
Finder _radioKey() => find
    .ancestor(
      of: find.byType(StudioControlLamp),
      matching: find.byType(AnimatedStudioSurface),
    )
    .first;
Finder _readout() => find
    .ancestor(of: find.text('3'), matching: find.byType(AnimatedStudioSurface))
    .first;
Finder _housing() => find
    .ancestor(of: find.text('09').first, matching: find.byType(StudioSurface))
    .last;

void main() {
  final parts =
      <String, (Widget Function({String? errorText}), Finder Function())>{
        'radio group': (
          ({String? errorText}) => _radios(errorText: errorText),
          _radioKey,
        ),
        'stepper': (_stepper, _readout),
        'time picker': (_time, _housing),
      };
  for (final MapEntry(key: name, value: (part, surface)) in parts.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        final how = '(${brightness.name}, ${direction.name})';
        testWidgets('a $name in error says so under it and on its edge $how', (
          tester,
        ) async {
          await showPart(
            tester,
            part(),
            brightness: brightness,
            direction: direction,
          );
          final ok = await partPixels(tester);
          final okBox = tester.getRect(surface());
          await showPart(
            tester,
            part(errorText: 'Choose again'),
            brightness: brightness,
            direction: direction,
          );
          expect(find.text('Choose again'), findsOneWidget);
          expect(tester.getRect(surface()), okBox);
          expect(
            edgeChange(tester, ok, await partPixels(tester), surface()),
            readsAtAGlance,
          );
        });

        testWidgets('a $name in a field in error draws its danger edge $how', (
          tester,
        ) async {
          Widget field(String? error) => StudioFormField(
            labelText: 'Pick',
            errorText: error,
            child: part(),
          );
          await showPart(
            tester,
            field(null),
            brightness: brightness,
            direction: direction,
          );
          final ok = await partPixels(tester);
          await showPart(
            tester,
            field('Choose again'),
            brightness: brightness,
            direction: direction,
          );
          expect(find.text('Choose again'), findsOneWidget);
          expect(
            edgeChange(tester, ok, await partPixels(tester), surface()),
            readsAtAGlance,
          );
        });
      }
    }
  }

  final focusable = <String, (Widget, Finder Function())>{
    'radio group': (_radios(errorText: 'Choose again'), _radioKey),
    'stepper': (_stepper(errorText: 'Too many'), _readout),
  };
  for (final MapEntry(key: name, value: (part, surface)) in focusable.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        testWidgets('a $name in error shows the focus Tab gives it '
            '(${brightness.name}, ${direction.name})', (tester) async {
          await showPart(
            tester,
            part,
            brightness: brightness,
            direction: direction,
          );
          final rest = await partPixels(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await settleParts(tester);
          // The radio group's Tab stop is its choice, the second key.
          final box = name == 'radio group'
              ? find
                    .ancestor(
                      of: find.byType(StudioControlLamp),
                      matching: find.byType(AnimatedStudioSurface),
                    )
                    .at(1)
              : surface();
          expect(
            edgeChange(tester, rest, await partPixels(tester), box),
            readsAtAGlance,
          );
        });
      }
    }
  }

  testWidgets('each radio of a group in error is heard as invalid', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await showPart(tester, _radios(errorText: 'Choose again'));
    for (final label in ['MP3', 'AAC', 'WAV']) {
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData()
            .validationResult,
        SemanticsValidationResult.invalid,
        reason: label,
      );
    }
    await showPart(tester, _radios());
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('MP3'))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.none,
    );
    handle.dispose();
  });

  testWidgets('a stepper in error is heard as invalid', (tester) async {
    final handle = tester.ensureSemantics();
    await showPart(tester, _stepper(errorText: 'Too many'));
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(RegExp('Copies')))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.invalid,
    );
    handle.dispose();
  });
}
