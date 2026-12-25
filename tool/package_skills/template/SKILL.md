---
name: {{skill}}
description: >-
  {{description}}
metadata:
  install-from: package
---

# Screens with {{package}}

{{intro}}

## The order of work

1. **Set up** the app once (below).
2. **List what the screen holds**, region by region, before any code. Find each region's part in
   [references/parts.md](references/parts.md), then read that part's file in `references/parts/`: its constructors, its
   parameters and code that runs. The names there are this version's. Write no name from memory, and read the file of a
   part you add later too: the list alone does not say how a part is written.
3. **Frame** the page: the app's places, then the page with its title and its one main act.
4. **Fill** it with the parts, at first on a phone, 360 wide. Wire every control to real state. Give each region its
   empty, loading and failed state.
5. **Widen** it to 1440: what stood in one column stands in two, and text and fields keep a readable width.
6. **Check** it with the list at the end. Mend what fails and run the list again, until every line passes.

## Set up

{{setup}}

## A page

{{page}}

## Which part

| You need | Use | Not |
| --- | --- | --- |
{{choices}}

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles.

## What makes a screen {{name}}

{{rules}}

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:{{package}}/{{package}}.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
{{never}}

## Check until every line passes

Run these, and look at the pictures the test draws:

```sh
dart format lib test
flutter analyze
grep -rnE "material\.dart|cupertino\.dart|material_ui|cupertino_ui" lib
grep -rnE "Color\(0x|Color\.from|Colors\.|BoxShadow|BackdropFilter|Gradient\(|TextStyle\(|fontSize:|fontWeight:" lib
flutter test test/screens_test.dart
```

`test/screens_test.dart` is [assets/screens_test.dart](assets/screens_test.dart), copied into the app with your screens
listed in it. It draws each one at 360 and 1440 wide, in light and dark, left to right and right to left, with text at
100 % and 200 %, fails when something overflows, and saves the pictures in `build/screens/`.

- [ ] `flutter analyze` prints "No issues found".
- [ ] Both searches print nothing. (One colour is fine: the brand's, given to the theme.)
- [ ] The test passes for every screen, and for every sheet and dialog of your own.
- [ ] Light and dark: every word and every icon can be read.
- [ ] 200 %: no word is cut, no button or field covers another.
- [ ] Right to left: rows, icons and margins are mirrored. No `left:`, `right:`, `centerLeft` or `EdgeInsets.fromLTRB`
      with two different sides; use `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional`.
- [ ] 360 wide: nothing scrolls sideways that shouldn't. 1440 wide: no field, no row and no button runs the whole
      window's width.
- [ ] Keyboard: Tab reaches every control in reading order, Enter or Space works it, Escape closes what opened.
- [ ] Every icon alone on a button has its name in `semanticLabel`.
{{check}}

Tell the user what you built, which data is made up, and any line of this list that does not pass.
