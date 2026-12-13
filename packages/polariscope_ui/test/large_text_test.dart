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
    expect(tester.getSize(find.byType(PolariscopeChip)).height, 32);

    await pump(2);
    expect(icon(PolariscopeIcons.play), 40);
    expect(icon(PolariscopeIcons.edit), 20);
    expect(
      tester.getSize(find.byType(PolariscopeChip)).height,
      greaterThan(32),
    );
    expect(tester.takeException(), isNull);
  });
}
