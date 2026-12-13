import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/relief.dart';
import 'package:polariscope_ui/src/material/selection.dart';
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
  // A part whose tint covers one item's box (a segment) keeps the other
  // items' halos on the plain face; the focused item's words take the
  // tinted one.
  testWidgets('only the focused segment relieves its words to the tint', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PolariscopeSegmented<String>(
          value: 'none',
          options: const [
            PolariscopeToggleOption(value: 'a', label: 'Day'),
            PolariscopeToggleOption(value: 'b', label: 'Week'),
            PolariscopeToggleOption(value: 'c', label: 'Month'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    Map<String, Color> halos() => {
      for (final label in ['Day', 'Week', 'Month'])
        label: tester
            .widget<Relief>(
              find
                  .ancestor(of: find.text(label), matching: find.byType(Relief))
                  .first,
            )
            .ground,
    };
    final rest = halos();
    expect(rest.values.toSet(), hasLength(1));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final tinted = [
      for (final e in halos().entries)
        if (e.value != rest[e.key]) e.key,
    ];
    expect(tinted, hasLength(1));
  });
  // A chosen item focused by itself (its box under the tint, not the whole
  // part) pulls its ink back, so the tint shows round it; the part's box
  // then takes a small part's share, the words being on the ink.
  testWidgets('a chosen segment focused alone pulls its ink back', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        PolariscopeSegmented<String>(
          value: 'a',
          options: const [
            PolariscopeToggleOption(value: 'a', label: 'Day'),
            PolariscopeToggleOption(value: 'b', label: 'Week'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    EdgeInsetsGeometry inset() => tester
        .widget<Padding>(
          find
              .descendant(
                of: find.byType(SelectionPrint),
                matching: find.byType(Padding),
              )
              .first,
        )
        .padding;
    expect(inset(), const EdgeInsets.all(3));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(inset(), const EdgeInsets.all(5));
    final stress = tester
        .renderObject<RenderPolariscopeSurface>(
          find
              .descendant(
                of: find.byType(PolariscopeSegmented<String>),
                matching: find.byType(PolariscopeSurface),
              )
              .first,
        )
        .stress!;
    expect(stress.focusInked, isTrue);
    // Focus moves to the other segment: the chosen one's ink comes back.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(inset(), const EdgeInsets.all(3));
    expect(stress.focusInked, isFalse);
  });

  testWidgets('a print can leave a part that stays', (tester) async {
    Widget part({required bool printed}) => host(
      Center(
        child: Moulding(
          mould: const Mould(ground: Color(0xFF101418), radius: 8),
          child: SizedBox(
            width: 160,
            height: 40,
            child: printed ? const SelectionPrint(radius: 8) : null,
          ),
        ),
      ),
    );
    await tester.pumpWidget(part(printed: true));
    await tester.pumpAndSettle();
    final stress = tester
        .renderObject<RenderPolariscopeSurface>(
          find
              .descendant(
                of: find.byType(Moulding),
                matching: find.byType(PolariscopeSurface),
              )
              .first,
        )
        .stress!;
    expect(stress.focusInked, isTrue);
    // The print goes while the tree is locked; the part hears after the
    // frame.
    await tester.pumpWidget(part(printed: false));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(stress.focusInked, isFalse);
  });

  // A field on a plate is a window: the tint lies over its pane too, and
  // its words keep a halo of the tinted pane.
  testWidgets('a field on a plate takes the tint over its pane', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const PolariscopeCard(
          child: SizedBox(
            width: 300,
            child: PolariscopeTextField(label: 'Break', hintText: 'Minutes'),
          ),
        ),
      ),
    );
    Color pane() => tester
        .widget<Relief>(
          find
              .ancestor(
                of: find.byType(EditableText),
                matching: find.byType(Relief),
              )
              .first,
        )
        .ground;
    final rest = pane();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(pane(), isNot(rest));
  });
}
