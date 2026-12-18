import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  // At 200% text a mark beside words grows with them; one in a fixed box
  // (an icon button) keeps its size; a chip grows round its label.
  testWidgets('icons beside words grow with the text; fixed ones keep', (
    tester,
  ) async {
    Future<void> pump(double scale) => tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeButton(
              onPressed: () {},
              icon: const PolariscopeIcon(PolariscopeIcons.play),
              child: const Text('Start'),
            ),
            PolariscopeIconButton(
              onPressed: () {},
              icon: const PolariscopeIcon(PolariscopeIcons.edit),
              semanticLabel: 'Edit',
            ),
            PolariscopeChip(
              label: 'Design',
              selected: false,
              onSelected: (_) {},
            ),
          ],
        ),
        textScale: scale,
      ),
    );
    double icon(PolariscopeIconData data) => tester
        .getSize(
          find.byWidgetPredicate((w) => w is PolariscopeIcon && w.icon == data),
        )
        .width;

    await pump(1);
    expect(icon(PolariscopeIcons.play), 20);
    expect(icon(PolariscopeIcons.edit), 20);
    // The chip as drawn: its target round it is the reach a finger needs.
    expect(
      tester
          .getSize(
            find
                .descendant(
                  of: find.byType(PolariscopeChip),
                  matching: find.byWidgetPredicate(
                    (w) => w.runtimeType.toString() == 'Moulding',
                  ),
                )
                .first,
          )
          .height,
      32,
    );

    await pump(2);
    expect(icon(PolariscopeIcons.play), 40);
    expect(icon(PolariscopeIcons.edit), 20);
    expect(
      tester.getSize(find.byType(PolariscopeChip)).height,
      greaterThan(32),
    );
    expect(tester.takeException(), isNull);
  });

  // On a phone at 200% text a row's value goes under its title, rather than
  // both breaking mid-word side by side; at 100% it stands beside it.
  testWidgets("a list row's value goes under its title at large text", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 358,
            child: PolariscopeListTile(
              leading: const PolariscopeIcon(PolariscopeIcons.bell),
              title: const Text('Reminders'),
              trailing: const Text('Weekdays'),
              onTap: () {},
            ),
          ),
          textScale: scale,
        ),
      );
      final title = tester.getRect(find.text('Reminders'));
      final value = tester.getRect(find.text('Weekdays'));
      if (scale == 1) {
        expect(value.left, greaterThan(title.right));
      } else {
        expect(value.top, greaterThanOrEqualTo(title.bottom));
        expect(value.left, title.left);
      }
      expect(tester.takeException(), isNull);
    }
  });

  // A chip in a column narrower than its words at large text keeps to the
  // column: the words end in an ellipsis and are still heard whole.
  testWidgets('a chip narrower than its words keeps to its column', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 144,
            child: Wrap(
              children: [
                PolariscopeChip(
                  label: 'Proof the studio map',
                  selected: true,
                  onSelected: (_) {},
                ),
                PolariscopeChip(label: 'Field guide', onDeleted: () {}),
              ],
            ),
          ),
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(PolariscopeChip).first).width,
      lessThanOrEqualTo(144),
    );
    expect(find.bySemanticsLabel('Proof the studio map'), findsOneWidget);
  });
}
