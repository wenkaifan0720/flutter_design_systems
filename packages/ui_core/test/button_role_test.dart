// RawButton.role: what a screen reader hears each role as, the old flags
// still read when the role is left at button, and a role given beside an
// old flag refused.
// ignore_for_file: deprecated_member_use_from_same_package, the old flags on purpose.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _button({
  RawButtonRole role = RawButtonRole.button,
  bool? checked,
  bool mixed = false,
  bool selected = false,
  bool link = false,
  bool? toggled,
  bool inGroup = false,
  bool button = true,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RawButton(
      onPressed: () {},
      semanticLabel: 'Item',
      role: role,
      checked: checked,
      mixed: mixed,
      selected: selected,
      link: link,
      toggled: toggled,
      inMutuallyExclusiveGroup: inGroup,
      button: button,
      builder: (context, states, child) =>
          const SizedBox(width: 60, height: 40),
    ),
  ),
);

SemanticsData _data(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel('Item')).getSemanticsData();

void main() {
  testWidgets('each role is heard as itself', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_button());
    expect(_data(tester).flagsCollection.isButton, isTrue);

    await tester.pumpWidget(_button(role: RawButtonRole.link));
    expect(_data(tester).flagsCollection.isLink, isTrue);
    expect(_data(tester).flagsCollection.isButton, isFalse);

    await tester.pumpWidget(_button(role: RawButtonRole.tab, selected: true));
    expect(_data(tester).role, SemanticsRole.tab);
    expect(_data(tester).flagsCollection.isSelected, Tristate.isTrue);

    await tester.pumpWidget(_button(role: RawButtonRole.checkbox));
    expect(_data(tester).flagsCollection.isChecked, CheckedState.isFalse);
    await tester.pumpWidget(
      _button(role: RawButtonRole.checkbox, checked: false, mixed: true),
    );
    expect(_data(tester).flagsCollection.isChecked, CheckedState.mixed);

    await tester.pumpWidget(_button(role: RawButtonRole.radio, checked: true));
    expect(_data(tester).flagsCollection.isChecked, CheckedState.isTrue);
    expect(_data(tester).flagsCollection.isInMutuallyExclusiveGroup, isTrue);

    await tester.pumpWidget(
      _button(role: RawButtonRole.toggleSwitch, checked: true),
    );
    expect(_data(tester).flagsCollection.isToggled, Tristate.isTrue);
    expect(_data(tester).flagsCollection.isButton, isFalse);

    await tester.pumpWidget(_button(role: RawButtonRole.none));
    expect(_data(tester).flagsCollection.isButton, isFalse);
    expect(_data(tester).flagsCollection.isLink, isFalse);
    handle.dispose();
  });

  testWidgets('left at button, the old flags still decide', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_button(link: true));
    expect(_data(tester).flagsCollection.isLink, isTrue);
    await tester.pumpWidget(_button(toggled: true));
    expect(_data(tester).flagsCollection.isToggled, Tristate.isTrue);
    await tester.pumpWidget(_button(checked: true, inGroup: true));
    expect(_data(tester).flagsCollection.isInMutuallyExclusiveGroup, isTrue);
    await tester.pumpWidget(_button(checked: false));
    expect(_data(tester).flagsCollection.isChecked, CheckedState.isFalse);
    await tester.pumpWidget(_button(button: false));
    expect(_data(tester).flagsCollection.isButton, isFalse);
    handle.dispose();
  });

  test('a role beside an old flag, or a state its role lacks, is refused', () {
    expect(
      () => RawButton(
        role: RawButtonRole.tab,
        link: true,
        builder: (context, states, child) => const SizedBox(),
      ),
      throwsAssertionError,
    );
    expect(
      () => RawButton(
        role: RawButtonRole.radio,
        mixed: true,
        builder: (context, states, child) => const SizedBox(),
      ),
      throwsAssertionError,
    );
    expect(
      () => RawButton(
        role: RawButtonRole.link,
        checked: true,
        builder: (context, states, child) => const SizedBox(),
      ),
      throwsAssertionError,
    );
  });
}
