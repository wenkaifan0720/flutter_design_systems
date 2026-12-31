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
