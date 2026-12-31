// Projects and Team, Timesheet and Report, Details and Comments: the control
// that turns a page from one view to the other is the same one after the
// change as before it, so its mark goes from word to word as the look moves
// it. Where the control stood inside the page that changed, it was made anew
// with the page, and the mark jumped; so did the keyboard's focus on it.
//
// Projects is a list beside its detail and Team a whole page, and the control
// stands in one place over both: the pointer that pressed it is still on it.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'looks.dart';
import '../../study/stint_core/test/support/shares.dart';

/// Flutter's own two show a week's entries alone, with no report beside them.
const noReport = {'material', 'cupertino'};

/// A look's tab bar or segmented control, by its widget's name. Cyberpunk's,
/// Expressive's, Hyper's, Nothing's, One UI's, Streamline's and WeUI's are
/// called buttons, and so is Fluent's on a phone; Retro Desktop's its keys
/// joined in one frame.
final _control = RegExp(
  r'^_?\w*(TabBar|Tabs|TabList|SegmentedControl|(Cyberdeck|Expressive|Fluent2|Hyper|Nothing|One|RetroDesktop|Streamline|We)SegmentedButton)(<.*>)?$',
);

/// The words drawn under [e], in small letters: some looks set capitals.
String _wordsOf(Element e) {
  final words = StringBuffer();
  void read(Element child) {
    final drawn = child.renderObject;
    if (child.widget is RichText && drawn is RenderParagraph) {
      words.write('${drawn.text.toPlainText()} ');
    }
    child.visitChildren(read);
  }

  read(e);
  return words.toString().toLowerCase();
}

/// The controls that show both words of [pair], the outermost of each.
List<Element> _controls(List<String> pair) {
  final found = [
    for (final e
        in find
            .byWidgetPredicate((w) => _control.hasMatch('${w.runtimeType}'))
            .evaluate())
      if (pair.every((word) => _wordsOf(e).contains(word.toLowerCase()))) e,
  ];
  bool inAnother(Element e) {
    var inside = false;
    e.visitAncestorElements((above) => !(inside = found.contains(above)));
    return inside;
  }

  return [
    for (final e in found)
      if (!inAnother(e)) e,
  ];
}

/// The middle of [word] on [control].
Offset _middleOf(Element control, String word) {
  Element? found;
  void read(Element e) {
    if (e.widget is RichText && _wordsOf(e).contains(word.toLowerCase())) {
      found ??= e;
    }
    e.visitChildren(read);
  }

  read(control);
  final box = found!.renderObject! as RenderBox;
  return box.localToGlobal(box.size.center(Offset.zero));
}

void main() {
  const w = StintWords();
  final pages = {
    'Projects and Team': (
      const StintLaunch(place: Place.projects),
      [w.projects, w.team],
    ),
    'Timesheet and Report': (
      const StintLaunch(place: Place.time),
      [w.timeView(TimeView.timesheet), w.timeView(TimeView.report)],
    ),
    'Details and Comments': (
      const StintLaunch(place: Place.tasks, detail: true),
      [w.details, w.comments],
    ),
  };
  for (final look in looks) {
    for (final (i, MapEntry(key: name, value: (launch, pair)))
        in pages.entries.indexed) {
      if (launch.place == Place.time && noReport.contains(look)) continue;
      for (final (j, (device, size)) in [
        ('phone', const Size(390, 844)),
        ('desktop', const Size(1440, 960)),
      ].indexed) {
        if (!half(look, i, j)) continue;
        // An open task on a wide window has no tabs: its comments stand under its words.
        if (launch.detail && size.width > 600) continue;
        testWidgets('$look, $device: $name keep one control', (tester) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final app = await tester.runAsync(
            () => studies.openStudy(look, launch),
          );
          await tester.pumpWidget(app!);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          final control = _controls(pair).single;
          for (final word in pair.reversed) {
            await tester.tapAt(_middleOf(control, word));
            await tester.pump();
            expect(
              _controls(pair).single,
              same(control),
              reason: 'the control was made anew on the way to $word',
            );
            await tester.pump(const Duration(seconds: 1));
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  }

  for (final look in looks) {
    for (final (i, lang) in [StintLanguage.en, StintLanguage.ar].indexed) {
      final w = StintWords(lang);
      final pair = [w.projects, w.team];
      for (final (j, width) in [390.0, 700.0, 1100.0, 1440.0, 2000.0].indexed) {
        if (!half(look, i, j)) continue;
        testWidgets('$look, ${width.toInt()} wide, ${lang.name}: Projects and '
            'Team have their control in one place', (tester) async {
          tester.view
            ..physicalSize = Size(width, 960)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch(place: Place.projects, language: lang),
            ),
          );
          await tester.pumpWidget(app!);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 400));
          }
          Rect place() {
            final box = _controls(pair).single.renderObject! as RenderBox;
            return box.localToGlobal(Offset.zero) & box.size;
          }

          final before = place();
          await tester.tapAt(_middleOf(_controls(pair).single, w.team));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          final after = place();
          // The bolder word of the two is not always as wide.
          expect(after, rectMoreOrLessEquals(before, epsilon: 1));
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  }
}
