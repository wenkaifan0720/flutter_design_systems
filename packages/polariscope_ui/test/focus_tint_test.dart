import 'package:flutter/gestures.dart';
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
  // touch gives shows none. A field typed into shows its focus however it
  // came, as its caret does (the text-input convention).
  testWidgets('the focus tint follows a key, never a click', (tester) async {
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeButton(onPressed: () {}, child: const Text('Save')),
            PolariscopeButton(onPressed: () {}, child: const Text('Later')),
          ],
        ),
      ),
    );
    final save = find.widgetWithText(PolariscopeButton, 'Save');
    final later = find.widgetWithText(PolariscopeButton, 'Later');

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.down(tester.getCenter(save));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(tintOf(tester, save), 0);

    // A click leaves a key's focus where it was; Tab moves it to the first.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tintOf(tester, save), 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tintOf(tester, later), 1);
    expect(tintOf(tester, save), 0);

    // Focus a pointer gives a key shows no tint.
    await mouse.down(tester.getCenter(save));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(tintOf(tester, later), 0);
  });

  testWidgets("a click takes a radio button's focus tint away", (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeRadioGroup<String>(
          legendText: 'Delivery',
          options: const ['Pickup', 'Courier'],
          groupValue: 'Pickup',
          labelOf: (name) => name,
          onChanged: (_) {},
        ),
      ),
    );
    final chosen = find.byType(PolariscopeRadio<String>).first;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(tintOf(tester, chosen), 1);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(chosen));
    addTearDown(mouse.removePointer);
    await mouse.down(tester.getCenter(chosen));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(tintOf(tester, chosen), 0);
  });

  testWidgets('a field shows its focus however it came: a tap or a key', (
    tester,
  ) async {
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
    expect(tintOf(tester, title), 1);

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
        PolariscopeSegmentedButton<String>(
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
        PolariscopeSegmentedButton<String>(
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
    expect(inset(), const EdgeInsets.all(6));
    final stress = tester
        .renderObject<RenderPolariscopeSurface>(
          find
              .descendant(
                of: find.byType(PolariscopeSegmentedButton<String>),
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

  // Each place reports its own focus: only a place whose state changed
  // rebuilds, so a Tab onto the first place of a rail (only it rebuilds)
  // still reaches the plate's tint.
  for (final extended in [false, true]) {
    testWidgets('the first Tab tints a rail\'s current place '
        '(${extended ? 'wide' : 'narrow'})', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            height: 300,
            child: PolariscopeNavigationRail(
              extended: extended,
              destinations: const [
                PolariscopeDestination(
                  icon: Icon(IconData(0xe318)),
                  label: 'Home',
                ),
                PolariscopeDestination(
                  icon: Icon(IconData(0xe318)),
                  label: 'Files',
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      final plate = tester
          .renderObjectList<RenderPolariscopeSurface>(
            find.byType(PolariscopeSurface),
          )
          .firstWhere((s) => s.mould.plate);
      final home = tester.getRect(find.text('Home'));
      expect(plate.stress!.focus, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(plate.stress!.focus, 1);
      final box = plate.stress!.focusBox!.shift(
        plate.localToGlobal(Offset.zero),
      );
      expect(box.contains(home.center), isTrue);
    });
  }

  // On the web a Tab into an input reaches the app as the browser's focus,
  // which puts Flutter's highlight mode in touch: a field typed into shows its
  // focus all the same, a key shows none.
  testWidgets('in touch mode a field still shows its focus, a key none', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final nodes = [for (var i = 0; i < 4; i++) FocusNode()];
    addTearDown(() {
      for (final n in nodes) {
        n.dispose();
      }
    });
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeTextField(label: 'Title', focusNode: nodes[0]),
              PolariscopeNumberField(
                label: 'Copies',
                value: 2,
                onChanged: (_) {},
                focusNode: nodes[1],
              ),
              PolariscopeOtpField(
                label: 'Code',
                length: 4,
                focusNode: nodes[2],
              ),
              PolariscopeButton(
                focusNode: nodes[3],
                onPressed: () {},
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    for (final (i, part) in [
      (0, find.byType(PolariscopeTextField)),
      (1, find.byType(PolariscopeNumberField)),
      (2, find.byType(PolariscopeOtpField)),
    ]) {
      nodes[i].requestFocus();
      await tester.pumpAndSettle();
      expect(tintOf(tester, part), 1, reason: '$part');
    }
    nodes[3].requestFocus();
    await tester.pumpAndSettle();
    expect(tintOf(tester, find.byType(PolariscopeButton)), 0);
  });

  for (final day in [false, true]) {
    testWidgets("a small part's face takes a field's share of the tint "
        '(${day ? 'day' : 'night'})', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              const PolariscopeTextField(label: 'Name'),
              PolariscopeCheckbox(value: false, onChanged: (_) {}),
              PolariscopeSwitch(value: false, onChanged: (_) {}),
            ],
          ),
          day: day,
        ),
      );
      double share(Finder part) {
        final s = tester.renderObject<RenderPolariscopeSurface>(
          find
              .descendant(of: part, matching: find.byType(PolariscopeSurface))
              .first,
        );
        return s.debugUniforms[21];
      }

      final field = share(find.byType(PolariscopeTextField));
      expect(share(find.byType(PolariscopeCheckbox)), field);
      expect(share(find.byType(PolariscopeSwitch)), field);
    });
  }

  testWidgets("a focused place's tint covers the whole place", (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeNavigationRail(
          destinations: const [
            PolariscopeDestination(
              icon: PolariscopeIcon(PolariscopeIcons.home),
              label: 'Home',
            ),
            PolariscopeDestination(
              icon: PolariscopeIcon(PolariscopeIcons.settings),
              label: 'Settings',
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final plate = tester.renderObject<RenderPolariscopeSurface>(
      find
          .descendant(
            of: find.byType(PolariscopeNavigationRail),
            matching: find.byType(PolariscopeSurface),
          )
          .first,
    );
    final print = tester.getRect(
      find.descendant(
        of: find.byType(SelectionPrint),
        matching: find.byType(PolariscopeSurface),
      ),
    );
    final u = plate.debugUniforms;
    // An even 3 px band of tint between the print and its place's edges, of
    // the tint plate alone (< 0): the plate's own stress near its edges
    // would show it on one side only.
    expect(u[26], moreOrLessEquals(print.width / 2 + 3));
    expect(u[27], moreOrLessEquals(print.height / 2 + 3));
    expect(u[21], lessThan(0));
  });
}
