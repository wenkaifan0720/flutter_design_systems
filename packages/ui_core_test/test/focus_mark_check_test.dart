import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

/// A button 120 by 48 with a white plate, and the mark of the focus it is told.
class _Button extends StatelessWidget {
  const _Button(
    this.name, {
    this.ink = _black,
    this.under = false,
    this.foot = false,
    this.beside = 0,
  });

  final String name;
  final Color ink;

  /// Whether its ring lies inside it, under its plate.
  final bool under;

  /// Whether the mark is a line under it, and no ring.
  final bool foot;

  /// How much farther its ring goes at the right, round what stands there.
  final double beside;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: () {},
    semanticLabel: name,
    builder: (context, states, _) {
      final on = states.contains(WidgetState.focused);
      final side = on ? BorderSide(color: ink, width: 2) : BorderSide.none;
      const face = ColoredBox(
        color: _white,
        child: SizedBox(width: 120, height: 48),
      );
      if (under) {
        return DecoratedBox(
          decoration: BoxDecoration(border: Border.fromBorderSide(side)),
          child: face,
        );
      }
      return Stack(
        clipBehavior: Clip.none,
        children: [
          face,
          Positioned.fill(
            left: foot ? 0 : -4,
            top: foot ? 0 : -4,
            right: foot ? 0 : -4 - beside,
            bottom: -4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: foot
                      ? Border(bottom: side)
                      : Border.fromBorderSide(side),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

void main() {
  Future<List<String>> read(WidgetTester tester, Widget page) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 300);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ColoredBox(
          color: _white,
          child: Center(child: page),
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFocusMarkCheck(label: 'Mine'),
    );
    expect(report.label, 'Mine');
    return report.problems;
  }

  Widget column(List<Widget> children, {double spacing = 12}) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: spacing,
    children: children,
  );

  testWidgets('a ring round a button, a line under one', (tester) async {
    expect(
      await read(
        tester,
        column(const [_Button('One'), _Button('Two', foot: true)]),
      ),
      isEmpty,
    );
  });

  testWidgets('a ring under a plate, and one in the colour it lies on', (
    tester,
  ) async {
    final problems = await read(
      tester,
      column(const [
        _Button('One'),
        _Button('Hidden', under: true),
        _Button('White on white', ink: _white),
      ]),
    );
    expect(problems, [
      startsWith(
        'a button "Hidden" hardly shows that it has the focus (a line 0',
      ),
      startsWith('a button "White on white" hardly shows'),
    ]);
  });

  testWidgets('a ring that a list cuts, at its first row and its sides', (
    tester,
  ) async {
    Widget list(EdgeInsets padding) => SizedBox(
      width: 120 + padding.horizontal,
      height: 180,
      child: ListView(
        padding: padding,
        children: const [
          _Button('First'),
          SizedBox(height: 12),
          _Button('Next'),
          SizedBox(height: 200),
        ],
      ),
    );
    expect(await read(tester, list(const EdgeInsets.all(4))), isEmpty);
    expect(
      await read(tester, list(const EdgeInsets.symmetric(horizontal: 4))),
      ["the focus's mark on a button \"First\" is cut at its top (0 of 4 px)"],
    );
    expect(await read(tester, list(const EdgeInsets.symmetric(vertical: 4))), [
      for (final name in ['First', 'Next'])
        for (final side in ['left', 'right'])
          "the focus's mark on a button \"$name\" is cut at its $side (0 of 4 px)",
    ]);
  });

  testWidgets('a ring that the next row lies over', (tester) async {
    expect(
      await read(
        tester,
        column(spacing: 0, const [_Button('Row'), _Button('Chosen')]),
      ),
      ["the focus's mark on a button \"Row\" is cut at its foot (0 of 4 px)"],
    );
  });

  testWidgets('a ring round a button and what stands beside it', (
    tester,
  ) async {
    Widget row({required bool isCut}) {
      const button = Padding(
        padding: EdgeInsets.fromLTRB(4, 4, 36, 4),
        child: _Button('Tag', beside: 32),
      );
      return Align(
        alignment: Alignment.topLeft,
        child: isCut
            ? const ClipRect(
                child: Align(
                  alignment: Alignment.topLeft,
                  widthFactor: 124 / 160,
                  child: button,
                ),
              )
            : button,
      );
    }

    expect(await read(tester, row(isCut: false)), isEmpty);
    expect(await read(tester, row(isCut: true)), [
      "the focus's mark on a button \"Tag\" is cut at its right (0 of 4 px)",
    ]);
  });

  testWidgets('a page without a control', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final report = await tester.runDesignCheck(const DesignFocusMarkCheck());
    expect(report.problems, isEmpty);
    expect(report.advisories, [
      'Tab reaches no control on the page: nothing was read',
    ]);
  });
}
