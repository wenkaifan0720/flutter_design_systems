// A list that closes and a column that closes show their last picture, after their rows and cards are gone. On the web a
// picture reads the numbers of its shaders as long as it is shown, so a shader of a row must not be disposed before.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

late final ui.FragmentProgram _program;
final List<ui.FragmentShader> _shaders = [];

class _Lit extends LeafRenderObjectWidget {
  const _Lit();

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLit();
}

class _RenderLit extends RenderBox {
  final ui.FragmentShader _shader = _program.fragmentShader();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (!_shaders.contains(_shader)) _shaders.add(_shader);
  }

  @override
  void dispose() {
    rawDisposeShader(_shader);
    super.dispose();
  }

  @override
  void performLayout() => size = constraints.constrain(const Size(160, 30));

  @override
  void paint(PaintingContext context, Offset offset) => context.canvas.drawRect(
    offset & size,
    Paint()..color = const Color(0xFF336699),
  );
}

Iterable<bool> get _gone => _shaders.map((shader) => shader.debugDisposed);

void main() {
  setUpAll(() async {
    _program = await ui.FragmentProgram.fromAsset('shaders/gradient.frag');
  });
  setUp(_shaders.clear);

  testWidgets('of what is gone at once it is disposed at once', (tester) async {
    await tester.pumpWidget(harness(const _Lit()));
    expect(_gone, [false]);
    await tester.pumpWidget(harness(const SizedBox()));
    expect(_gone, [true]);
  });

  testWidgets('of a row in a list that closes, when the list has closed', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 200,
          child: RawCombobox<String>(
            options: const ['Lima', 'Lisbon'],
            onSelected: (_) {},
            displayStringForOption: (option) => option,
            motion: const RawMotion.timed(
              duration: Duration(milliseconds: 200),
            ),
            fieldBuilder: (context, field) => EditableText(
              controller: field.controller,
              focusNode: field.focusNode,
              onEditingComplete: field.submit,
              style: const TextStyle(fontSize: 14),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF808080),
            ),
            optionBuilder: (context, option, states) => const _Lit(),
            surfaceBuilder: (context, list) => list,
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Li');
    await tester.pumpAndSettle();
    expect(_gone, [false, false]);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(_Lit), findsNothing, reason: 'the rows are gone');
    expect(_gone, [false, false], reason: 'their picture is shown');
    await tester.pumpAndSettle();
    expect(_gone, [true, true]);
  });

  testWidgets('of a card in a column that closes, when the column has closed', (
    tester,
  ) async {
    Widget board(List<String> ids) => harness(
      SizedBox(
        width: 700,
        height: 300,
        child: RawBoard<String>(
          columns: [
            for (final id in ids)
              RawBoardColumn(id: id, label: id, items: ['in $id']),
          ],
          labelOf: (item) => item,
          motion: const RawMotion.timed(duration: Duration(milliseconds: 200)),
          itemBuilder: (context, item, details) => item == 'in b'
              ? const _Lit()
              : const SizedBox(width: 160, height: 30),
          columnBuilder: (context, column, cards) => cards,
        ),
      ),
    );
    await tester.pumpWidget(board(['a', 'b', 'c']));
    await tester.pumpAndSettle();
    expect(_gone, [false]);
    await tester.pumpWidget(board(['a', 'c']));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(_Lit), findsNothing, reason: 'the card is gone');
    expect(_gone, [false], reason: 'its picture is shown');
    await tester.pumpAndSettle();
    expect(_gone, [true]);
  });
}
