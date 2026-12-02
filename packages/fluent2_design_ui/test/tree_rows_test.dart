// A tree's rows at every depth (addendum 2, C1): a child row stands as tall as
// a top-level one, with the same room over and under its words; its indent
// moves only where its words start, and they start right of the parent's;
// Fluent 2's highlight spans the row from the tree's start, as Fluent UI's
// TreeItem draws it, so there is no guide line to touch. Checked at depth 0,
// 1 and 2, at rest, hovered, focused, selected and selected with the focus,
// by day and by night, left to right and right to left, at 100% and 200%
// text; every row's rects print as CENSUS lines for the READY. A label longer
// than its row wraps and the row grows with it, as Fluent UI's TreeItemLayout
// does: at 200% text every word shows, with no ellipsis.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'gallery_support.dart' show loadFluent2TestFonts;

const _items = [
  Fluent2TreeItem('notes', 'Notes'),
  Fluent2TreeItem(
    'design',
    'Design',
    children: [
      Fluent2TreeItem('brief', 'Brief.docx'),
      Fluent2TreeItem(
        'brand',
        'Brand',
        children: [Fluent2TreeItem('logo', 'Logo.svg')],
      ),
    ],
  ),
];

const _long = 'Launch notes with a name long enough to run out';

const _longItems = [
  Fluent2TreeItem('notes', 'Notes'),
  Fluent2TreeItem(
    'design',
    'Design',
    children: [
      Fluent2TreeItem(
        'brand',
        'Brand',
        children: [Fluent2TreeItem('launch', _long)],
      ),
    ],
  ),
];

// The rows a tree shows, in order, and each one's depth.
const _rows = ['Notes', 'Design', 'Brief.docx', 'Brand', 'Logo.svg'];
const _depth = {'Notes': 0, 'Brief.docx': 1, 'Logo.svg': 2};
const _value = {'Notes': 'notes', 'Brief.docx': 'brief', 'Logo.svg': 'logo'};

enum _State { rest, hover, focus, selected, selectedFocus }

Future<void> _pump(
  WidgetTester tester, {
  required Brightness brightness,
  required TextDirection direction,
  required double scale,
  String? value,
  List<Fluent2TreeItem<String>> items = _items,
}) async {
  tester.view
    ..physicalSize = const Size(1440, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      brightness: brightness,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: direction, child: child!),
      ),
      home: Fluent2Scaffold(
        body: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: 360,
            child: Fluent2Tree<String>(
              semanticLabel: 'Files',
              items: items,
              value: value,
              initiallyExpanded: const {'design', 'brand'},
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _face(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
      .first,
);

void main() {
  setUpAll(loadFluent2TestFonts);

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        for (final state in _State.values) {
          final name =
              '${brightness.name} ${direction.name} ${(scale * 100).round()}% '
              '${state.name}';
          testWidgets('tree rows at every depth: $name', (tester) async {
            final rtl = direction == TextDirection.rtl;
            // The words' start from the tree's start edge.
            double start(Rect r, Rect tree) =>
                rtl ? tree.right - r.right : r.left - tree.left;
            final faces = <String, Rect>{};
            for (final label in _depth.keys) {
              final selected =
                  state == _State.selected || state == _State.selectedFocus;
              await _pump(
                tester,
                brightness: brightness,
                direction: direction,
                scale: scale,
                value: selected ? _value[label] : null,
              );
              if (state == _State.focus || state == _State.selectedFocus) {
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                await tester.pumpAndSettle();
                for (var i = 0; i < _rows.indexOf(label); i++) {
                  await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
                  await tester.pumpAndSettle();
                }
                expect(
                  find.descendant(
                    of: find
                        .ancestor(
                          of: find.text(label),
                          matching: find.byType(Stack),
                        )
                        .first,
                    matching: find.byType(Fluent2FocusRing),
                  ),
                  findsOneWidget,
                  reason: '$label focused',
                );
              }
              TestGesture? mouse;
              if (state == _State.hover) {
                mouse = await tester.createGesture(
                  kind: PointerDeviceKind.mouse,
                );
                await mouse.addPointer(
                  location: tester.getCenter(find.text(label)),
                );
                await tester.pumpAndSettle();
              }
              final tree = tester.getRect(find.byType(Fluent2Tree<String>));
              final face = _face(tester, label);
              final words = tester.getRect(find.text(label));
              faces[label] = face;
              // ignore: avoid_print
              print(
                'CENSUS tree $name depth ${_depth[label]}: row '
                '${face.left.toStringAsFixed(1)},${face.top.toStringAsFixed(1)} '
                '${face.width.toStringAsFixed(1)}x${face.height.toStringAsFixed(1)}'
                ' words from ${start(words, tree).toStringAsFixed(1)}'
                ' over ${(words.top - face.top).toStringAsFixed(1)}'
                ' under ${(face.bottom - words.bottom).toStringAsFixed(1)}',
              );
              // The highlight spans the row from the tree's edge to edge.
              expect(face.left, moreOrLessEquals(tree.left), reason: label);
              expect(face.right, moreOrLessEquals(tree.right), reason: label);
              await mouse?.removePointer();
            }
            final top = faces['Notes']!;
            for (final label in ['Brief.docx', 'Logo.svg']) {
              // As tall as a top-level row, the words as far from its top.
              expect(
                faces[label]!.height,
                moreOrLessEquals(top.height),
                reason: label,
              );
            }
            // Each child's words start right of its parent's.
            await _pump(
              tester,
              brightness: brightness,
              direction: direction,
              scale: scale,
            );
            final tree = tester.getRect(find.byType(Fluent2Tree<String>));
            double from(String label) =>
                start(tester.getRect(find.text(label)), tree);
            expect(from('Brief.docx'), greaterThan(from('Design')));
            expect(from('Logo.svg'), greaterThan(from('Brand')));
            for (final label in _rows) {
              final face = _face(tester, label);
              final words = tester.getRect(find.text(label));
              expect(
                words.top - face.top,
                moreOrLessEquals(
                  tester.getRect(find.text('Notes')).top -
                      _face(tester, 'Notes').top,
                ),
                reason: '$label: the room over its words',
              );
            }
          });
        }
      }
    }
  }
  for (final direction in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a long label wraps, its row grows: ${direction.name} '
          '${(scale * 100).round()}%', (tester) async {
        for (final value in [null, 'launch']) {
          await _pump(
            tester,
            brightness: Brightness.light,
            direction: direction,
            scale: scale,
            value: value,
            items: _longItems,
          );
          final words = tester.getRect(find.text(_long));
          final face = _face(tester, _long);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(_long),
          );
          final line = tester.getRect(find.text('Notes')).height;
          // ignore: avoid_print
          print(
            'CENSUS tree long ${direction.name} ${(scale * 100).round()}% '
            '${value == null ? 'rest' : 'selected'}: row '
            '${face.width.toStringAsFixed(1)}x${face.height.toStringAsFixed(1)}'
            ' words ${words.width.toStringAsFixed(1)}x'
            '${words.height.toStringAsFixed(1)} lines '
            '${(words.height / line).round()} ellipsis '
            '${paragraph.didExceedMaxLines}',
          );
          // Every word shows: none cut short, none past the row.
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(words.top, greaterThanOrEqualTo(face.top));
          expect(words.bottom, lessThanOrEqualTo(face.bottom));
          expect(words.left, greaterThanOrEqualTo(face.left));
          expect(words.right, lessThanOrEqualTo(face.right));
          // The words keep clear of the row's edges, where the focus ring is
          // drawn: 4 above and under, 8 at the end.
          expect(words.top - face.top, greaterThanOrEqualTo(4 - .5));
          expect(face.bottom - words.bottom, greaterThanOrEqualTo(4 - .5));
          final end = direction == TextDirection.rtl
              ? words.left - face.left
              : face.right - words.right;
          expect(end, greaterThanOrEqualTo(8 - .5));
          if (scale > 1) {
            // At 200% the words take more than one line, and the row grows
            // past a one-line row's height.
            expect(words.height, greaterThan(line * 1.5));
            expect(face.height, greaterThan(_face(tester, 'Notes').height));
          }
        }
      });
    }
  }
}
