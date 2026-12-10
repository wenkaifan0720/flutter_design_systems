// Sketch's fields keep the keyboard's focus in sight when they are wrong (the
// accent's pencil goes over the danger line), a field that opens a choice
// answers a finger as soon as it is down (the pencil's wash and its line
// pressed harder), and a field in error round a control draws that control
// in error and has it heard as invalid.
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

const _themes = [Brightness.light, Brightness.dark];
final _day = DateTime(2026, 3, 14);

Widget _text({String? errorText}) =>
    SketchTextField(labelText: 'Name', errorText: errorText);

Widget _select({String? errorText}) => SketchSelect<String>(
  labelText: 'Size',
  items: const [
    SketchSelectItem(value: 's', label: 'Small'),
    SketchSelectItem(value: 'l', label: 'Large'),
  ],
  value: 's',
  onChanged: (_) {},
  errorText: errorText,
);

Widget _date({String? errorText}) => SketchDatePicker(
  labelText: 'Due',
  value: _day,
  firstDate: DateTime(2026),
  lastDate: DateTime(2027),
  onChanged: (_) {},
  errorText: errorText,
);

Widget _otp({String? errorText}) =>
    SketchOtpField(length: 4, semanticLabel: 'Code', errorText: errorText);

// The box whose line says the state: a text field's frame, a field box.
Finder _frameOf(Type part) => find
    .descendant(of: find.byType(part), matching: find.byType(SketchFrame))
    .first;
Finder _fieldBox() => find.byType(SketchFieldBox).first;

void main() {
  final focusable =
      <String, (Widget Function({String? errorText}), Finder Function())>{
        'text field': (_text, () => _frameOf(SketchTextField)),
        'select': (_select, _fieldBox),
        'date field': (_date, _fieldBox),
        'one-time code': (_otp, _fieldBox),
      };
  for (final MapEntry(key: name, value: (part, box)) in focusable.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        testWidgets('a $name in error shows the focus Tab gives it '
            '(${brightness.name}, ${direction.name})', (tester) async {
          await showPart(
            tester,
            part(errorText: 'Try again'),
            brightness: brightness,
            direction: direction,
          );
          final rest = await partPixels(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await settleParts(tester);
          expect(
            edgeChange(tester, rest, await partPixels(tester), box()),
            readsAtAGlance,
          );
        });
      }
    }
  }

  final held = <String, Widget Function({String? errorText})>{
    'select': _select,
    'date field': _date,
  };
  for (final MapEntry(key: name, value: part) in held.entries) {
    for (final brightness in _themes) {
      for (final wrong in [false, true]) {
        testWidgets('a $name answers a finger while it is down'
            '${wrong ? ' in error' : ''} (${brightness.name})', (tester) async {
          await showPart(
            tester,
            part(errorText: wrong ? 'Try again' : null),
            brightness: brightness,
          );
          final rest = await partPixels(tester);
          final box = inPartFrame(tester, tester.getRect(_fieldBox()));
          final finger = await tester.startGesture(
            tester.getCenter(_fieldBox()),
            kind: PointerDeviceKind.touch,
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          final now = await partPixels(tester);
          expect(
            ringChange(rest.$1, now.$1, rest.$2, box.inflate(2)),
            readsAtAGlance,
          );
          await finger.cancel();
          await settleParts(tester);
          final after = await partPixels(tester);
          expect(
            ringChange(rest.$1, after.$1, rest.$2, box.inflate(2)).any,
            0,
            reason: 'the press stayed after the finger left',
          );
        });
      }
    }
  }

  for (final brightness in _themes) {
    for (final direction in TextDirection.values) {
      final how = '(${brightness.name}, ${direction.name})';
      final inField =
          <String, (Widget Function({String? errorText}), Finder Function())>{
            'checkbox': (
              ({String? errorText}) => SketchCheckbox(
                value: false,
                label: const Text('Agree'),
                onChanged: (_) {},
              ),
              () => find
                  .descendant(
                    of: find.byType(SketchCheckbox),
                    matching: find.byType(SketchFrame),
                  )
                  .first,
            ),
            'select': (({String? errorText}) => _select(), _fieldBox),
            'text field': (
              ({String? errorText}) => _text(),
              () => _frameOf(SketchTextField),
            ),
            'number field': (
              ({String? errorText}) => SketchNumberField(
                value: 3,
                semanticLabel: 'Copies',
                onChanged: (_) {},
              ),
              _fieldBox,
            ),
            'combobox': (
              ({String? errorText}) => const SketchCombobox<String>(
                options: ['Oslo', 'Lima'],
                labelText: 'City',
              ),
              _fieldBox,
            ),
            'date field': (({String? errorText}) => _date(), _fieldBox),
          };
      for (final MapEntry(key: name, value: (part, box)) in inField.entries) {
        testWidgets('a $name in a field in error draws its danger line $how', (
          tester,
        ) async {
          Widget field(String? error) => SketchField(
            errorText: error,
            mergeSemantics: false,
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
            field('Try again'),
            brightness: brightness,
            direction: direction,
          );
          expect(find.text('Try again'), findsOneWidget);
          expect(
            edgeChange(tester, ok, await partPixels(tester), box()),
            readsAtAGlance,
          );
        });
      }
    }
  }

  testWidgets('a select and a checkbox in a field in error are heard as '
      'invalid', (tester) async {
    final handle = tester.ensureSemantics();
    await showPart(
      tester,
      SketchField(
        errorText: 'Try again',
        mergeSemantics: false,
        child: Column(
          children: [
            SketchCheckbox(
              value: false,
              semanticLabel: 'Agree',
              onChanged: (_) {},
            ),
            SketchSelect<String>(
              semanticLabel: 'Size',
              items: const [SketchSelectItem(value: 's', label: 'Small')],
              value: 's',
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    for (final label in ['Agree', 'Size']) {
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData()
            .validationResult,
        SemanticsValidationResult.invalid,
        reason: label,
      );
    }
    handle.dispose();
  });
}
