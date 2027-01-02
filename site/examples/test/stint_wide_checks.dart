// Stint in a window wider than 1440: every page of every edition stands in the
// middle of the room beside the side list, about as it does at 1440 and at most
// 1200 wide; a list beside its detail stays at its edge, and so do the bar and
// the tabs over the team. Liquid Glass's bar goes with the page under it. Left
// to right and right to left.
import 'dart:math' as math;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import '../../study/stint_core/test/support/shares.dart';
import 'looks.dart';

/// The pages: a place's own, and what opens in it.
const pages = {
  'today': 'page=today',
  'tasks': 'page=tasks',
  'a task': 'page=detail',
  'the list of tasks': 'page=tasks&layout=list',
  'projects': 'page=projects',
  'a project': 'page=project',
  'the team': 'page=team',
  'the timesheet': 'page=time',
  'the report': 'page=report',
  'the assistant': 'page=assistant',
  'settings': 'page=settings',
};

/// Pages a look lays out in a column of its own. Hyper keeps the team in one of
/// 1200, which begins at the list's edge.
const own = {
  'hyper': {'the team'},
};

/// The part of the page [element] is in. A list with no detail beside it, as a
/// table is, is the page.
StintPaneKind? _paneOf(Element element) {
  final kind = StintPane.of(element);
  if (kind != StintPaneKind.list) return kind;
  var width = 0.0;
  element.visitAncestorElements((above) {
    if (above.widget is! StintPane) return true;
    width = (above.findRenderObject()! as RenderBox).size.width;
    return false;
  });
  return width > 720 ? StintPaneKind.body : kind;
}

/// Pages whose words keep their place from view to view, and with it not the
/// middle. In Fluent a project's name stands over its talk where it does over
/// its tasks and files, which have no pane beside them.
const steady = {
  'fluent2': {'a project'},
};

/// Pages that say a thing in another form where they are wider. Spectrum's
/// report counts the tasks that took longer beside their title only on a narrow
/// page, and has a list for its table where the words have no room: here in
/// Arabic at 1440, as no typeface is there for it and a letter is as wide as it
/// is high.
const formed = {
  'spectrum': {'the report'},
};

/// Pages whose side is a window of its own, which stands over the page's end
/// and, where there is room, beside the page.
const windows = {
  'mac_os_9': {'the assistant'},
  'retro_desktop': {'the assistant'},
  'windows_95': {'the assistant'},
};

/// The bars that Liquid Glass sets over its pages along the whole window, as a
/// Mac's toolbar is. Other looks have parts of these names, too.
const windowBars = {'GlassNavigationBar', '_Pill'};

bool _onWindowBar(Element element, String look) {
  if (look != 'liquid_glass') return false;
  var found = false;
  element.visitAncestorElements((above) {
    found = windowBars.contains('${above.widget.runtimeType}');
    return !found;
  });
  return found;
}

/// Where a page of Liquid Glass starts and ends in [room], counted from the
/// window's start as [room] is: 20 from its ends, in the middle of it and at most
/// 1200 wide, a [form] 760.
(double, double) _column((double, double) room, {required bool form}) {
  final (start, end) = room;
  final wide = math.min(end - start - 40, form ? 760 : 1200);
  return ((start + end - wide) / 2, (start + end + wide) / 2);
}

/// How far what stands at [place] on Liquid Glass's bar goes as its room gets
/// wider: a title goes with the start of the page's column, the search and the
/// keys with its end, the switch between them with its middle, so that each is as
/// far from there as before. What stands over the sidebar or an inspector goes
/// with the window's edge.
double _goes(
  double place,
  (double, double) room,
  (double, double) was,
  (double, double) now, {
  required double more,
}) {
  if (place < room.$1) return 0;
  if (place > room.$2) return more;
  final ends = [
    (was.$1, now.$1),
    ((was.$1 + was.$2) / 2, (now.$1 + now.$2) / 2),
    (was.$2, now.$2),
  ]..sort((a, b) => (place - a.$1).abs().compareTo((place - b.$1).abs()));
  return ends.first.$2 - ends.first.$1;
}

/// Where each text of a page stands, by its words and its turn among the same
/// words, and which part of the page it is in.
Map<String, (Rect, StintPaneKind?)> _texts(WidgetTester tester, String look) {
  final found = <String, (Rect, StintPaneKind?)>{};
  final seen = <String, int>{};
  for (final element in find.byType(RichText).evaluate()) {
    final box = element.renderObject! as RenderParagraph;
    if (!box.hasSize || box.size.isEmpty) continue;
    // An icon by its code, and a running timer and an agent's count as one text,
    // whatever they show.
    final text =
        String.fromCharCodes(
              box.text
                  .toPlainText(includeSemanticsLabels: false)
                  .runes
                  .expand(
                    (rune) =>
                        rune >= 0xe000 && rune <= 0xf8ff || rune >= 0xf0000
                        ? 'icon ${rune.toRadixString(16)}'.runes
                        : [rune],
                  ),
            )
            .replaceAll(RegExp(r'[\d٠-٩]+:[\d٠-٩]{2}:[\d٠-٩]{2}'), 'timer')
            .replaceAll(RegExp(r'[\d٠-٩]+ (of|من) [\d٠-٩]+'), 'count');
    final place = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    if (text.trim().isEmpty || !place.isFinite) continue;
    var shown = true;
    element.visitAncestorElements((above) {
      final widget = above.widget;
      if (widget is Offstage && widget.offstage) shown = false;
      return shown;
    });
    if (!shown) continue;
    final turn = seen[text] = (seen[text] ?? 0) + 1;
    found['"$text"${turn > 1 ? ' ($turn)' : ''}'] = (
      place,
      _onWindowBar(element, look) ? null : _paneOf(element),
    );
  }
  return found;
}

/// How many of a team's faces have no room, as the page says it: "+3".
final _unseen = RegExp(r'^"\+[\d٠-٩]+"( \(\d+\))?$');

/// [text] without its turn, in its quotes.
String _words(String text) => text.replaceFirst(RegExp(r' \(\d+\)$'), '');

/// Whether the page says the words of [text], a line of a sentence, over the
/// ends of its lines, which all start at one edge: Terminal sets each line by
/// itself, and a wider page breaks a sentence after another word.
bool _saysOn(
  Map<String, (Rect, StintPaneKind?)> texts,
  String text,
  double Function(Rect text) start,
) {
  final columns = <int, List<String>>{};
  for (final MapEntry(key: line, value: (place, _)) in texts.entries) {
    (columns[start(place).round()] ??= []).add(_words(line));
  }
  return columns.values.any(
    (lines) => lines
        .join(' ')
        .replaceAll('" "', ' ')
        .contains(_words(text).replaceAll('"', '')),
  );
}

/// How often the words of [text] stand on the page.
int _turns(Map<String, (Rect, StintPaneKind?)> texts, String text) {
  final words = _words(text);
  return texts.keys
      .where((other) => other == words || other.startsWith('$words ('))
      .length;
}

void main() {
  for (final look in looks) {
    testWidgets(
      '$look: a page stands in the middle of a wide window',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1;
        final problems = <String>[];
        for (final (i, language) in [
          StintLanguage.en,
          StintLanguage.ar,
        ].indexed) {
          for (final (j, MapEntry(key: name, value: query))
              in pages.entries.indexed) {
            if (!half(look, i, j)) continue;
            if (own[look]?.contains(name) ?? false) continue;
            tester.view.physicalSize = const Size(1440, 1100);
            final app = await tester.runAsync(
              () => studies.openStudy(
                look,
                StintLaunch.fromUri(
                  Uri.parse('/?$query&lang=${language.name}'),
                ),
              ),
            );
            if (app == null) return;
            await tester.pumpWidget(app);
            Future<Map<String, (Rect, StintPaneKind?)>> at(double width) async {
              tester.view.physicalSize = Size(width, 1100);
              for (var i = 0; i < 4; i++) {
                await tester.pump(const Duration(milliseconds: 400));
              }
              return _texts(tester, look);
            }

            final rtl = language == StintLanguage.ar;
            double start(Rect text) => rtl ? -text.right : text.left;
            // The room the page has, beside the lists and what belongs to it.
            Rect roomNow() {
              Finder panes(StintPaneKind kind) => find.byWidgetPredicate(
                (pane) => pane is StintPane && pane.kind == kind,
              );
              final detail = panes(StintPaneKind.detail);
              var room = tester.getRect(
                (name == 'a task' || name == 'a project') &&
                        detail.evaluate().isNotEmpty
                    ? detail.last
                    : panes(StintPaneKind.body).last,
              );
              // What belongs to the page may stand in the room itself, at its end.
              for (final side in panes(StintPaneKind.side).evaluate()) {
                final box = tester.getRect(find.byWidget(side.widget));
                if (!room.contains(box.center)) continue;
                room = rtl
                    ? Rect.fromLTRB(
                        box.right,
                        room.top,
                        room.right,
                        room.bottom,
                      )
                    : Rect.fromLTRB(room.left, room.top, box.left, room.bottom);
              }
              return room;
            }

            // The same, counted from the window's start.
            (double, double) span(Rect room, double width) => rtl
                ? (width - room.right, width - room.left)
                : (room.left, room.right);
            final before = await at(1440);
            final roomWas = span(roomNow(), 1440);
            // Whether the running clock is on the bar: it moves what stands
            // beside it there when a digit gets wider.
            final clocked = before.entries.any(
              (text) => text.value.$2 == null && text.key.contains('timer'),
            );
            // The looks whose own frame keeps a page in the middle.
            final ownFrame = find
                .byWidgetPredicate((pane) => pane is StintPane && pane.centred)
                .evaluate()
                .isNotEmpty;
            for (final width in [1920.0, 2560.0]) {
              final after = await at(width);
              final more = width - 1440;
              final wrong = <String>[];
              // How far each of the page's own texts stands from where it is at
              // 1440, counted from the middle of its room.
              final off = <String, double>{};
              var page = Rect.zero, first = Rect.zero;
              // What stands on the bar, and how far from where it was.
              final onBar = <String, (Rect, double)>{};
              for (final MapEntry(key: text, value: (was, pane))
                  in before.entries) {
                final now = after[text]?.$1;
                if (now == null) {
                  // Where one face more of a team fits, the number of those
                  // that don't is another.
                  if (_unseen.hasMatch(text)) continue;
                  if (look == 'terminal' && _saysOn(after, text, start)) {
                    continue;
                  }
                  if (!(formed[look]?.contains(name) ?? false)) {
                    wrong.add('$text is gone');
                  }
                  continue;
                }
                // A wider board may bring one card more into view, and with it
                // the next turn of a name that others have too.
                if (_turns(before, text) != _turns(after, text)) continue;
                final by = start(now) - start(was) + (rtl ? more : 0);
                // Terminal stands on whole cells. In Pixel the words beside the
                // clock get wider until the estimate is whole.
                final give = look == 'terminal'
                    ? 12
                    : look == 'pixel_art' && pane == null && clocked
                    ? 40
                    : pane == null && clocked
                    ? 8
                    : 1;
                bool near(double place) => (by - place).abs() <= give;
                switch (pane) {
                  // The app's own bars keep to the window's edges or its middle.
                  // Liquid Glass's goes with the page, once that is known.
                  case null when look == 'liquid_glass':
                    onBar[text] = (was, by);
                  case null:
                    if (!near(0) && !near(more) && !near(more / 2)) {
                      wrong.add('$text stands ${by.round()} on');
                    }
                  // A list beside its detail keeps its edge, and so do the tabs
                  // that turn it into the team. In a look's own frame the two
                  // stand in the middle together, a little wider at most.
                  case StintPaneKind.list:
                    if (!near(0) &&
                        !(ownFrame && (by - more / 2).abs() <= 60)) {
                      wrong.add('$text left the edge by ${by.round()}');
                    }
                  // What belongs to a page keeps to the window's end.
                  case StintPaneKind.side:
                    if (!near(more) &&
                        !(windows[look]?.contains(name) ?? false)) {
                      wrong.add('$text left the end by ${(by - more).round()}');
                    }
                  case StintPaneKind.body || StintPaneKind.detail:
                    if (name == 'the team' && (near(0) || near(more))) {
                      continue;
                    }
                    off[text] = by - more / 2;
                    page = page.isEmpty ? now : page.expandToInclude(now);
                    first = first.isEmpty ? was : first.expandToInclude(was);
                }
              }
              // A page narrower than its room starts at its edge at 1440 and is
              // in the middle of a wider window.
              final room = roomNow();
              if (look == 'liquid_glass') {
                final form = first.width <= 760;
                final was = _column(roomWas, form: form);
                final now = _column(span(room, width), form: form);
                for (final (texts, column, wide) in [
                  (first, was, 1440.0),
                  (page, now, width),
                ]) {
                  final (from, to) = span(texts, wide);
                  if (from < column.$1 - 1 || to > column.$2 + 1) {
                    wrong.add(
                      'the page goes from ${from.round()} to ${to.round()} at '
                      '${wide.round()}, not ${column.$1.round()} to '
                      '${column.$2.round()}',
                    );
                  }
                }
                for (final MapEntry(key: text, value: (place, by))
                    in onBar.entries) {
                  final goes = _goes(
                    span(place, 1440).$1 + place.width / 2,
                    roomWas,
                    was,
                    now,
                    more: more,
                  );
                  if ((by - goes).abs() > (clocked ? 8 : 1)) {
                    wrong.add(
                      '$text stands ${by.round()} on, not ${goes.round()}',
                    );
                  }
                }
              }
              // The team's rows are 720 wide, their words shorter.
              final middle = name == 'the team'
                  ? ((rtl
                                ? room.center.dx - page.right
                                : page.left - room.center.dx) +
                            360)
                        .abs()
                  : (page.center.dx - room.center.dx).abs();
              final keepsPlace = steady[look]?.contains(name) ?? false;
              for (final MapEntry(key: text, value: by) in off.entries) {
                if (keepsPlace) break;
                // The bar over a page of forms ends where they do.
                if (by.abs() > 60 &&
                    (middle > 60 ||
                        by < 0 && middle > 20 && name != 'settings')) {
                  wrong.add('$text is ${by.round()} off');
                }
              }
              // Beside a narrow side list a page is a little wider at 1440.
              if (page.width > math.max(1200, first.width + 1)) {
                wrong.add('the page is ${page.width.round()} wide');
              }
              problems.addAll([
                for (final line in wrong)
                  '$name, ${language.name}, ${width.round()}: $line',
                if (wrong.length > 3)
                  '  it stands ${(page.left - room.left).round()} from the left, '
                      '${(room.right - page.right).round()} from the right',
              ]);
            }
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 1));
          }
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
      },
      timeout: const Timeout(Duration(minutes: 10)),
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }
}
