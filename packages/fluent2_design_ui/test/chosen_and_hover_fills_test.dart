// The chosen row and the row under the pointer are told apart by their
// fills, on the page as on a card: Fluent's selected step is darker than its
// hover step on either ground.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _stage = ValueKey('stage');

// Each part with 'Chosen' chosen and 'Other' not.
final _parts = <String, Widget>{
  'list': Fluent2ListGroup(
    asCard: false,
    children: [
      for (final name in const ['Chosen', 'Other'])
        Fluent2ListItem(
          title: Text(name),
          selected: name == 'Chosen',
          onTap: () {},
        ),
    ],
  ),
  'tree': Fluent2Tree(
    value: 'Chosen',
    onChanged: (_) {},
    items: const [
      Fluent2TreeItem('Chosen', 'Chosen'),
      Fluent2TreeItem('Other', 'Other'),
    ],
  ),
  'table': Fluent2Table(
    columns: const [Fluent2TableColumn('Name')],
    rows: [
      for (final name in const ['Chosen', 'Other'])
        Fluent2TableRow(cells: [Fluent2TableCell(name)], onPressed: () {}),
    ],
    selected: const {0},
    onSelectionChanged: (_) {},
  ),
  'subtle toggle button': Row(
    children: [
      for (final name in const ['Chosen', 'Other'])
        Fluent2ToggleButton(
          appearance: Fluent2ButtonAppearance.subtle,
          value: name == 'Chosen',
          onChanged: (_) {},
          child: Text(name),
        ),
    ],
  ),
  'subtle card': Column(
    children: [
      for (final name in const ['Chosen', 'Other'])
        Fluent2Card(
          appearance: Fluent2CardAppearance.subtle,
          selected: name == 'Chosen',
          onSelected: (_) {},
          children: [Text(name)],
        ),
    ],
  ),
};

// The fill beside the words [name], just past their start.
Future<Color> _fillBeside(WidgetTester tester, String name) async {
  final stage = tester.getRect(find.byKey(_stage));
  final words = tester.getRect(find.text(name));
  final rtl =
      Directionality.of(tester.element(find.text(name))) == TextDirection.rtl;
  final at =
      (rtl
          ? words.centerRight.translate(2, 0)
          : words.centerLeft.translate(-3, 0)) -
      stage.topLeft;
  final (data, width) = (await tester.runAsync<(ByteData, int)>(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_stage),
    );
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (data!, width);
  }))!;
  final pixel = data.getUint32((at.dy.floor() * width + at.dx.floor()) * 4);
  return Color(0xFF000000 | pixel >> 8);
}

void main() {
  setUpAll(fluent2LoadFonts);

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('$name: chosen and hovered differ, ${direction.name}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        final theme = Fluent2ThemeData.lapis(Brightness.light);
        for (final ground in [
          theme.background,
          theme.colors.neutralBackground1,
          theme.colors.neutralBackground3,
        ]) {
          for (final width in const [390.0, 820.0, 1440.0]) {
            for (final scale in const [1.0, 2.0]) {
              tester.view.physicalSize = Size(width, 600);
              await tester.pumpWidget(
                Fluent2App(
                  builder: (context, child) => Fluent2Theme(
                    data: theme,
                    child: MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.linear(scale)),
                      child: Directionality(
                        textDirection: direction,
                        child: child!,
                      ),
                    ),
                  ),
                  home: RepaintBoundary(
                    key: _stage,
                    child: ColoredBox(
                      color: ground,
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: part,
                      ),
                    ),
                  ),
                ),
              );
              await mouse.moveTo(const Offset(2, 598));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              final where = '$width wide at $scale on $ground';
              final chosen = await _fillBeside(tester, 'Chosen');
              expect(await _fillBeside(tester, 'Other'), ground, reason: where);
              await mouse.moveTo(tester.getCenter(find.text('Other')));
              await tester.pumpAndSettle();
              final hovered = await _fillBeside(tester, 'Other');
              expect(hovered, isNot(ground), reason: 'hovered, $where');
              expect(chosen, isNot(ground), reason: 'chosen, $where');
              expect(
                chosen.computeLuminance(),
                lessThan(hovered.computeLuminance() - .02),
                reason: 'chosen $chosen, hovered $hovered, $where',
              );
            }
          }
        }
      });
    }
  }
}
