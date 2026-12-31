// A field an app sizes keeps its words whole: a select's chosen value and a date field's date stand inside a face the
// app's style makes 40 high (or 36), centred in it, as a text field's words do; nothing is cut at the face's foot.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/controls.dart'
    show NeumorphicTapSurface;

import 'support.dart';

import 'package:neumorphism_ui/src/neumorphism/helpers/cell_bank.dart'
    show NeumorphicCellSurface;

// What draws a face: the widgets the look casts its relief around (a
// tab's face is the tab bar's own, private one).
bool _isFace(Widget w) =>
    w is NeumorphicTapSurface ||
    w is NeumorphicSurface ||
    w is NeumorphicWell ||
    w is NeumorphicCellSurface ||
    w.runtimeType.toString() == '_TabFace';

Finder _faces() => find.byWidgetPredicate(_isFace);

/// A face [h] high, with a plain side [side] wide when given.
NeumorphicStyle _height(double h, [double side = 0]) => NeumorphicStyle(
  fixedSize: WidgetStatePropertyAll(Size.fromHeight(h)),
  side: side == 0
      ? null
      : WidgetStatePropertyAll(
          BorderSide(color: const Color(0xFF5A6270), width: side),
        ),
);

final _fields = <String, (Widget Function(NeumorphicStyle style), String)>{
  'select': (
    (s) => NeumorphicSelect<String>(
      labelText: 'Room',
      options: const [NeumorphicMenuItem('living', label: Text('Living room'))],
      value: 'living',
      onChanged: (_) {},
      style: s,
    ),
    'Living room',
  ),
  'date field': (
    (s) => NeumorphicDateField(
      labelText: 'Moving in',
      value: DateTime(2026, 3, 14),
      onChanged: (_) {},
      style: s,
    ),
    '14',
  ),
  'text field': (
    (s) => NeumorphicTextField(
      controller: _forThisTest(TextEditingController(text: 'Living room')),
      style: s,
    ),
    'Living room',
  ),
};

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final MapEntry(key: name, value: (build, words)) in _fields.entries) {
    for (final (height, side) in const [
      (40.0, 0.0),
      (36.0, 0.0),
      (40.0, 2.0),
    ]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          '$name at ${height.toInt()}, side $side, keeps its words inside (${direction.name})',
          (tester) async {
            tester.view.devicePixelRatio = 1;
            tester.view.physicalSize = const Size(390, 400);
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              neumorphicApp(
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: build(_height(height, side)),
                ),
                direction: direction,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final text = find.textContaining(words).first;
            final face = find.ancestor(of: text, matching: _faces()).first;
            final faceBox = tester.getRect(face);
            final textBox = tester.getRect(text);
            expect(faceBox.height, closeTo(height, .01));
            expect(
              textBox.top,
              greaterThanOrEqualTo(faceBox.top - .01),
              reason: 'words above the face: $textBox in $faceBox',
            );
            expect(
              textBox.bottom,
              lessThanOrEqualTo(faceBox.bottom + .01),
              reason: 'words cut at the foot: $textBox in $faceBox',
            );
            expect(
              (textBox.center.dy - faceBox.center.dy).abs(),
              lessThan(1.5),
              reason: 'words off the middle: $textBox in $faceBox',
            );
          },
        );
      }
    }
  }

  // A tab bar an app sizes keeps each tab's words inside its cell, centred, as a sized segment does.
  for (final (height, side) in const [(40.0, 0.0), (36.0, 0.0), (40.0, 2.0)]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'tab bar at ${height.toInt()}, side $side, keeps its words inside (${direction.name})',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(390, 400);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            neumorphicApp(
              Padding(
                padding: const EdgeInsets.all(20),
                child: NeumorphicTabBar(
                  tabs: const [Text('Rooms'), Text('Devices'), Text('Scenes')],
                  onChanged: (_) {},
                  style: _height(height, side),
                ),
              ),
              direction: direction,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final text = find.text('Devices');
          final cell = find.ancestor(of: text, matching: _faces()).first;
          final cellBox = tester.getRect(cell);
          final textBox = tester.getRect(text);
          expect(
            textBox.bottom,
            lessThanOrEqualTo(cellBox.bottom - side + .01),
            reason: 'words cut at the foot: $textBox in $cellBox',
          );
          expect(
            textBox.top,
            greaterThanOrEqualTo(cellBox.top + side - .01),
            reason: 'words above the cell: $textBox in $cellBox',
          );
          expect(
            (textBox.center.dy - cellBox.center.dy).abs(),
            lessThan(1.5),
            reason: 'words off the middle: $textBox in $cellBox',
          );
        },
      );
    }
  }
}
