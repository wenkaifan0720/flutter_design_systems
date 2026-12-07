// A row, a field or a tile in any of Cyberdeck's frames and panels stands
// clear of its sides: its words and its control at least 12 in from the
// frame's edge on both sides, left to right and right to left, on a phone and
// on a desk, so nothing touches the edge line or the corner clamps.
// CyberdeckDataFrame has no padding of its own: its rows carry its inset.
import 'dart:math' as math;

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show
        CyberdeckSwitchIndicator,
        CyberdeckCheckIndicator,
        CyberdeckRadioIndicator;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

// The least room between a frame's edge and what it holds.
const double _clear = CyberdeckSpacing.medium;

const _words = ['Piranesi', 'Reminder', 'Done', 'Paper'];

List<Widget> _rows({bool listRow = false, bool field = false}) => [
  if (listRow) const CyberdeckListTile(title: Text('Piranesi')),
  CyberdeckSwitchListTile(
    title: const Text('Reminder'),
    value: true,
    onChanged: (_) {},
  ),
  CyberdeckCheckboxListTile(
    title: const Text('Done'),
    value: true,
    onChanged: (_) {},
  ),
  CyberdeckRadioGroup<String>(
    options: const ['Paper'],
    groupValue: 'Paper',
    labelOf: (v) => v,
    semanticLabel: 'Format',
    onChanged: (_) {},
  ),
  if (field) const CyberdeckTextField(labelText: 'Title'),
];

Widget _column(List<Widget> children) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: children,
);

// Each frame or panel that holds rows, with the type that draws its edge.
final _frames = <(String, Type, Widget Function())>[
  (
    'data frame',
    CyberdeckDataFrame,
    () => CyberdeckDataFrame(children: _rows(listRow: true)),
  ),
  (
    'card',
    CyberdeckCard,
    () => CyberdeckCard(child: _column(_rows(field: true))),
  ),
  (
    'dialog',
    CyberdeckDialog,
    () => CyberdeckDialog(
      title: const Text('Task'),
      content: _column(_rows(field: true)),
    ),
  ),
  (
    'bottom sheet',
    CyberdeckSheet,
    () => CyberdeckSheet(child: _column(_rows(field: true))),
  ),
  (
    'side sheet',
    CyberdeckSideSheet,
    () => SizedBox(
      height: 640,
      child: CyberdeckSideSheet(child: _column(_rows(field: true))),
    ),
  ),
  (
    'disclosure',
    CyberdeckDisclosure,
    () => CyberdeckDisclosure(
      title: const Text('More'),
      initiallyExpanded: true,
      child: _column(_rows(field: true)),
    ),
  ),
];

Rect _rect(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

void main() {
  for (final (name, type, build) in _frames) {
    for (final width in [390.0, 1440.0]) {
      for (final dir in TextDirection.values) {
        testWidgets('a row in a $name stands clear of its sides '
            '(${width.round()}, ${dir.name})', (t) async {
          t.view.physicalSize = Size(width, 900);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              home: CyberdeckHost(
                child: Directionality(
                  textDirection: dir,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: math.min(width - 32, 440),
                        child: build(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final frame = find.byType(type).first;
          final edge = t.getRect(frame);
          final parts = [
            for (final w in _words) find.text(w),
            find.byType(CyberdeckSwitchIndicator),
            find.byType(CyberdeckCheckIndicator),
            find.byType(CyberdeckRadioIndicator),
            find.byType(CyberdeckTextField),
          ].map((f) => find.descendant(of: frame, matching: f));
          var seen = 0;
          for (final part in parts) {
            for (final e in part.evaluate()) {
              seen++;
              final r = _rect(e);
              expect(
                r.left - edge.left,
                greaterThanOrEqualTo(_clear),
                reason: '${e.widget} against the $name\'s left side',
              );
              expect(
                edge.right - r.right,
                greaterThanOrEqualTo(_clear),
                reason: '${e.widget} against the $name\'s right side',
              );
            }
          }
          expect(seen, greaterThanOrEqualTo(6), reason: 'the rows are in it');
        });
      }
    }
  }

  testWidgets('a switch row takes contentPadding, as Material\'s does', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CyberdeckHost(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: CyberdeckSwitchListTile(
                title: const Text('Reminder'),
                value: true,
                onChanged: (_) {},
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(t.getTopLeft(find.text('Reminder')).dx, 20);
    expect(t.getTopRight(find.byType(CyberdeckSwitchIndicator)).dx, 340);
  });
}
