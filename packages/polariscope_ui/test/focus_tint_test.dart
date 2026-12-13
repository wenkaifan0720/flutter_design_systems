import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

/// How far the focus tint has slid over the part [finder] finds.
double tintOf(WidgetTester tester, Finder finder) => tester
    .renderObject<RenderPolariscopeSurface>(
      find
          .descendant(of: finder, matching: find.byType(PolariscopeSurface))
          .first,
    )
    .stress!
    .focus;

void main() {
  // Keyboard focus slides the tint plate over a part; focus a click or a
  // touch gives (a field takes the caret) shows none.
  testWidgets('the focus tint follows a key, never a click', (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeTextField(label: 'Title'),
              PolariscopeTextField(label: 'Notes'),
            ],
          ),
        ),
      ),
    );
    final title = find.widgetWithText(PolariscopeTextField, 'Title');
    final notes = find.widgetWithText(PolariscopeTextField, 'Notes');

    await tester.tap(find.byType(EditableText).first);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    expect(tintOf(tester, title), 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tintOf(tester, notes), 1);
    expect(tintOf(tester, title), 0);
  });

  testWidgets('a key moves the tint at once with Reduce Motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeButton(onPressed: () {}, child: const Text('One')),
            PolariscopeButton(onPressed: () {}, child: const Text('Two')),
          ],
        ),
        reduce: true,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tintOf(tester, find.widgetWithText(PolariscopeButton, 'One')), 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tintOf(tester, find.widgetWithText(PolariscopeButton, 'One')), 0);
    expect(tintOf(tester, find.widgetWithText(PolariscopeButton, 'Two')), 1);
  });
}
