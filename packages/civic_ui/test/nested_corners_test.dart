// Nested corners stay concentric under an app's radius: a part that stands in a frame (a row in a group, a segment
// in its band, a row in a menu) takes the frame's corners less what it stands inside of, never its own theme slot's
// outline; only a shape on its own `style:` gives it one. Each is read from the pixels at a nested corner.
// ignore_for_file: implementation_imports
import 'dart:typed_data';

import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/button_face.dart';
import 'package:civic_ui/src/civic/parts/choice_face.dart';
import 'package:civic_ui/src/civic/parts/menu_row.dart';
import 'package:civic_ui/src/civic/parts/paint.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

const _width = 480;

final _shot = GlobalKey();

Future<ByteData> _draw(
  WidgetTester tester,
  CivicThemeData theme,
  Widget part,
) async {
  tester.view.physicalSize = const Size(480, 360);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: RepaintBoundary(
        key: _shot,
        child: ColoredBox(
          color: theme.background,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(width: 320, child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return data!;
}

int _at(ByteData d, Offset p) {
  final i = (p.dy.floor() * _width + p.dx.floor()) * 4;
  return Color.fromARGB(
    d.getUint8(i + 3),
    d.getUint8(i),
    d.getUint8(i + 1),
    d.getUint8(i + 2),
  ).toARGB32();
}

void _drop(Object? _) {}

void main() {
  CivicListGroup group({CivicStyle? own}) => CivicListGroup(
    children: [
      CivicListRow(
        title: const Text('Resident permit'),
        selected: true,
        onTap: () {},
        style: own,
      ),
      CivicListRow(title: const Text('Visitor permits'), onTap: () {}),
    ],
  );

  final rowsRound = CivicThemeData.light().copyWith(
    listGroupStyle: CivicStyle.from(shape: _round),
    listRowStyle: CivicStyle.from(shape: _round),
  );

  testWidgets("a row in a group keeps the group's corners, not its theme "
      "slot's", (tester) async {
    final d = await _draw(tester, rowsRound, group());
    final row = tester.getRect(find.byType(CivicListRow).first);
    // The chosen row's fill reaches its corner where it meets the next row.
    expect(
      _at(d, row.bottomRight - const Offset(2.5, 2.5)),
      rowsRound.secondaryFill.toARGB32(),
    );
    // The group's own corner stays round.
    expect(
      _at(d, row.topRight + const Offset(-1.5, 1.5)),
      isNot(rowsRound.secondaryFill.toARGB32()),
    );
  });

  testWidgets("a shape on a row's own style still rounds it in a group", (
    tester,
  ) async {
    final d = await _draw(
      tester,
      rowsRound,
      group(own: CivicStyle.from(shape: _round)),
    );
    final row = tester.getRect(find.byType(CivicListRow).first);
    expect(
      _at(d, row.bottomRight - const Offset(2.5, 2.5)),
      isNot(rowsRound.secondaryFill.toARGB32()),
    );
  });

  testWidgets("a chosen segment's fill meets its seam square, its band's "
      'corners round', (tester) async {
    final theme = CivicThemeData.light().copyWith(
      toggleStyle: CivicStyle.from(shape: _round),
    );
    final d = await _draw(
      tester,
      theme,
      const CivicSegmentedControl<String>(
        labelText: 'Period',
        segments: [
          CivicSegment(value: 'week', label: 'Week'),
          CivicSegment(value: 'year', label: 'Year'),
        ],
        value: 'week',
        onChanged: _drop,
      ),
    );
    final face = tester.getRect(
      find.ancestor(
        of: find.text('Week'),
        matching: find.byType(CivicChoiceSurface),
      ),
    );
    expect(
      _at(d, face.topRight + const Offset(-2.5, 2.5)),
      theme.action.toARGB32(),
    );
    expect(
      _at(d, face.topLeft + const Offset(1.5, 1.5)),
      isNot(theme.action.toARGB32()),
    );
  });

  testWidgets("a split button's halves meet square under an app's corners", (
    tester,
  ) async {
    final theme = CivicThemeData.light().copyWith(
      primaryButtonStyle: CivicStyle.from(shape: _round),
    );
    final d = await _draw(
      tester,
      theme,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CivicSplitButton(
          label: const Text('Send'),
          onPressed: () {},
          expand: false,
          actions: [CivicSplitAction('Save for later', onPressed: () {})],
        ),
      ),
    );
    final main = tester.getRect(
      find.ancestor(
        of: find.text('Send'),
        matching: find.byType(CivicButtonSurface),
      ),
    );
    // The action's face reaches its seam's corner; its outer corner stays
    // round.
    expect(
      _at(d, main.topRight + const Offset(-1.5, 1.5)),
      theme.action.toARGB32(),
    );
    expect(
      _at(d, main.topLeft + const Offset(1.5, 1.5)),
      isNot(theme.action.toARGB32()),
    );
  });

  final fieldRound = CivicThemeData.light().copyWith(
    textFieldStyle: CivicStyle.from(shape: _round),
  );

  testWidgets("a field's joined cell keeps inside its corners, concentric", (
    tester,
  ) async {
    final d = await _draw(
      tester,
      fieldRound,
      const CivicTextField(labelText: 'Price', prefix: Text('£')),
    );
    final cell = tester.getRect(
      find
          .ancestor(of: find.text('£'), matching: find.byType(ColoredBox))
          .first,
    );
    final grey = fieldRound.surface.toARGB32();
    expect(_at(d, cell.centerLeft + const Offset(1.5, 0)), grey);
    expect(_at(d, cell.topLeft + const Offset(1.5, 1.5)), isNot(grey));
  });

  testWidgets("a search field's button keeps the field's end corners", (
    tester,
  ) async {
    final d = await _draw(
      tester,
      fieldRound,
      CivicSearchField(onSubmitted: (_) {}),
    );
    final button = tester.getRect(
      find
          .byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is CivicSurfacePainter,
          )
          .last,
    );
    final fill = fieldRound.action.toARGB32();
    expect(_at(d, button.topLeft + const Offset(1.5, 1.5)), fill);
    expect(_at(d, button.topRight + const Offset(-1.5, 1.5)), isNot(fill));
  });

  testWidgets('right to left, the split seam stands at the action\'s left', (
    tester,
  ) async {
    final theme = CivicThemeData.light().copyWith(
      primaryButtonStyle: CivicStyle.from(shape: _round),
    );
    final d = await _draw(
      tester,
      theme,
      Directionality(
        textDirection: TextDirection.rtl,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: CivicSplitButton(
            label: const Text('Send'),
            onPressed: () {},
            expand: false,
            actions: [CivicSplitAction('Save for later', onPressed: () {})],
          ),
        ),
      ),
    );
    final main = tester.getRect(
      find.ancestor(
        of: find.text('Send'),
        matching: find.byType(CivicButtonSurface),
      ),
    );
    final fill = theme.action.toARGB32();
    expect(_at(d, main.topLeft + const Offset(1.5, 1.5)), fill);
    expect(_at(d, main.topRight + const Offset(-1.5, 1.5)), isNot(fill));
  });

  testWidgets("a menu's rows stand inside its corners, concentric", (
    tester,
  ) async {
    final theme = CivicThemeData.light().copyWith(
      menuStyle: CivicStyle.from(shape: _round),
    );
    final d = await _draw(
      tester,
      theme,
      const CivicMenuPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CivicMenuRow(label: 'Save', states: {WidgetState.pressed}),
            CivicMenuRow(label: 'Print', states: {}),
          ],
        ),
      ),
    );
    final panel = tester.getRect(find.byType(CivicMenuPanel));
    final row = tester.getRect(find.byType(CivicMenuRow).first);
    final fill = _at(d, row.centerLeft + const Offset(6, 0));
    expect(fill, isNot(theme.background.toARGB32()));
    // Just inside the panel's rounded corner, where a square row would show.
    expect(_at(d, panel.topLeft + const Offset(1.5, 4.5)), isNot(fill));
  });
}
