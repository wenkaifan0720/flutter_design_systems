# ui_core_test example

`lib/main.dart` is a settings screen on Material: a name field and two switches. `test/settings_test.dart`
runs ui_core_test's checks on it:

```dart
testWidgets('the settings screen has no design problems', (tester) async {
  await tester.pumpWidget(const SettingsApp());
  for (final check in const <DesignCheck>[
    DesignCheckableCheck(label: 'Settings'),
    DesignTextFieldNameCheck(label: 'Settings'),
    DesignTapTargetCheck(label: 'Settings'),
    DesignCursorCheck(label: 'Settings'),
    DesignControlNodesCheck(label: 'Settings'),
    DesignTooltipNodeCheck(label: 'Settings'),
    DesignOverflowCheck(label: 'Settings'),
    DesignWordBreakCheck(label: 'Settings'),
    DesignClipCheck(label: 'Settings'),
  ]) {
    expect(await tester.runDesignCheck(check), hasNoDesignProblems);
  }
});
```

Its other tests check the screen at text scale 2, and show what a report says of a switch drawn by hand that a tap
reaches over 44 × 24 only: "a tap reaches it over 44 × 24, under the 40 × 40 a finger needs". Run them with
`flutter test` in this directory.
