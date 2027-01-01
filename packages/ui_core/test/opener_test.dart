// RawOpener: the button inside it says whether what it opens is open, and
// offers to open or close it, as one with RawButton.expanded does.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  Widget button({
    VoidCallback? onPressed,
    bool? expanded,
    Widget child = const Text('More'),
  }) => RawButton(
    onPressed: onPressed,
    expanded: expanded,
    builder: (context, states, _) => child,
  );

  Future<SemanticsData> heard(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: home),
      ),
    );
    return tester.getSemantics(find.text('More')).getSemanticsData();
  }

  testWidgets('says whether it is open, and opens and closes', (tester) async {
    final semantics = tester.ensureSemantics();
    var data = await heard(
      tester,
      RawOpener(isOpen: false, child: button(onPressed: () {})),
    );
    expect(data.flagsCollection.isExpanded, Tristate.isFalse);
    expect(data.hasAction(SemanticsAction.expand), isTrue);
    expect(data.hasAction(SemanticsAction.collapse), isFalse);
    data = await heard(
      tester,
      RawOpener(isOpen: true, child: button(onPressed: () {})),
    );
    expect(data.flagsCollection.isExpanded, Tristate.isTrue);
    expect(data.hasAction(SemanticsAction.expand), isFalse);
    expect(data.hasAction(SemanticsAction.collapse), isTrue);
    data = await heard(
      tester,
      RawOpener(isOpen: null, child: button(onPressed: () {})),
    );
    expect(data.flagsCollection.isExpanded, Tristate.none);
    semantics.dispose();
  });

  testWidgets('a button keeps what it says itself', (tester) async {
    final semantics = tester.ensureSemantics();
    final data = await heard(
      tester,
      RawOpener(isOpen: false, child: button(onPressed: () {}, expanded: true)),
    );
    expect(data.flagsCollection.isExpanded, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('a button that is selected while it is open says it once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final (selected, isOpen, said) in [
      (false, false, Tristate.none),
      (true, true, Tristate.none),
      // A filter that is on, for example.
      (true, false, Tristate.isTrue),
      (false, true, Tristate.isFalse),
    ]) {
      final data = await heard(
        tester,
        RawOpener(
          isOpen: isOpen,
          child: RawButton(
            onPressed: () {},
            selected: selected,
            semanticSelected: selected,
            builder: (context, states, _) => const Text('More'),
          ),
        ),
      );
      final reason = 'selected: $selected, open: $isOpen';
      expect(data.flagsCollection.isSelected, said, reason: reason);
      expect(data.flagsCollection.isExpanded.toBoolOrNull(), isOpen);
    }
    semantics.dispose();
  });

  testWidgets('a popover tells the button that opens it, and no other', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Tristate said(String label) => tester
        .getSemantics(find.text(label))
        .getSemanticsData()
        .flagsCollection
        .isExpanded;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        builder: (context, _) => Overlay.wrap(
          child: Center(
            child: RawPopover(
              // The page stays in reach, to hear the button.
              blockSemantics: false,
              anchorBuilder: (context, outer) => RawPopover(
                anchorBuilder: (context, inner) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    button(onPressed: outer.toggle),
                    button(onPressed: inner.toggle, child: const Text('Sort')),
                    button(onPressed: () {}, child: const Text('Save')),
                  ],
                ),
                overlayBuilder: (context, info) => const Text('By name'),
              ),
              overlayBuilder: (context, info) => const Text('Rename'),
            ),
          ),
        ),
      ),
    );
    expect(said('More'), Tristate.isFalse);
    expect(said('Sort'), Tristate.isFalse);
    expect(said('Save'), Tristate.none);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    expect(said('More'), Tristate.isTrue);
    expect(said('Sort'), Tristate.isFalse);
    expect(said('Save'), Tristate.none);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(said('More'), Tristate.isFalse);
    semantics.dispose();
  });

  testWidgets('a button that is disabled or inside another says nothing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var data = await heard(tester, RawOpener(isOpen: false, child: button()));
    expect(data.flagsCollection.isExpanded, Tristate.none);
    bool? inside;
    data = await heard(
      tester,
      RawOpener(
        isOpen: false,
        child: button(
          onPressed: () {},
          child: Builder(
            builder: (context) {
              inside = RawOpener.maybeOf(context);
              return const Text('More');
            },
          ),
        ),
      ),
    );
    expect(data.flagsCollection.isExpanded, Tristate.isFalse);
    expect(inside, isNull);
    semantics.dispose();
  });
}
