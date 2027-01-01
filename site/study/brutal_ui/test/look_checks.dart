import 'dart:math' as math;

import 'package:brutal_ui/brutal_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_brutal/stint_brutal.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Brutalism's own on the pages: one ruled sheet to the window's edges,
// its colour only where something waits for Maya, its ink where something is
// open or runs, and the styles that cut it up into pieces.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintBrutal(launch: launch, repository: repository),
    loadFonts: brutalLoadFonts,
  );

  /// The parts printed on the colour [of] picks from the theme.
  List<Rect> on(WidgetTester tester, Color Function(BrutalColors c) of) {
    final c = BrutalThemeData.light().colors;
    return [
      for (final part
          in find
              .byWidgetPredicate(
                (widget) =>
                    widget is BrutalTheme && widget.data.colors.paper == of(c),
              )
              .evaluate())
        tester.getRect(find.byElementPredicate((e) => e == part)),
    ];
  }

  testWidgets('the week\'s figure keeps off its name and its bar', (
    tester,
  ) async {
    for (final width in [402.0, 640.0, 834.0, 1024.0, 1440.0]) {
      await studio.open(tester, 'page=time', width: width);
      final name = tester.getRect(find.text(w.weekTotal));
      final figure = tester.getRect(
        find.descendant(
          of: find.byType(FittedBox),
          matching: find.text('15h 45m'),
        ),
      );
      final bar = tester.getRect(find.byType(BrutalProgressBar).first);
      expect(
        figure.top,
        greaterThanOrEqualTo(name.bottom - .5),
        reason: '$width',
      );
      expect(figure.bottom, lessThanOrEqualTo(bar.top), reason: '$width');
    }
  });

  testWidgets('the timer keeps off the words over it and under it', (
    tester,
  ) async {
    for (final scale in [1, 2]) {
      for (final width in [402.0, 700.0, 834.0, 880.0, 1440.0]) {
        await studio.open(tester, 'page=today&scale=$scale', width: width);
        final over = tester.getRect(find.text(w.runningTimer).first);
        final figure = tester.getRect(
          find.descendant(
            of: find.byType(FittedBox),
            matching: find.textContaining(RegExp(r'^\d\d:\d\d:\d\d$')),
          ),
        );
        final under = [
          for (final words in find.text('Proof the studio map').evaluate())
            tester.getRect(find.byElementPredicate((e) => e == words)),
        ].where((words) => words.left == over.left && words.top > over.bottom);
        final at = '$width, text $scale';
        expect(figure.top, greaterThanOrEqualTo(over.bottom), reason: at);
        expect(
          figure.bottom,
          lessThanOrEqualTo(under.map((r) => r.top).reduce(math.min)),
          reason: at,
        );
      }
    }
  });

  testWidgets('a face in the side list is square, however large the text', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks&scale=2', width: 1440);
    final faces = find.descendant(
      of: find.byType(StintSide),
      matching: find.byType(BrutalAvatar),
    );
    expect(faces, findsAtLeast(3));
    for (final face in faces.evaluate()) {
      final size = face.size!;
      expect(size.width, size.height);
    }
  });

  testWidgets('where the ink is the signal, the main button is the darkest on '
      'the colour', (tester) async {
    for (final mode in ['light', 'dark']) {
      await studio.open(
        tester,
        'page=today&preset=newsprint&theme=$mode',
        width: 402,
      );
      double pale(String words) => tester
          .widget<AnimatedBrutalSurface>(
            find
                .ancestor(
                  of: find.text(words).first,
                  matching: find.byType(AnimatedBrutalSurface),
                )
                .first,
          )
          .decoration
          .fill
          .computeLuminance();
      expect(pale('Send now'), lessThan(.05), reason: mode);
      expect(pale('Ask the Trust first'), greaterThan(.7), reason: mode);
    }
  });

  checkEnds(studio, design: 'brutal_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);

  testWidgets('the colour goes with the last question', (tester) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 2400);
      for (final answer in ['Ask the Trust first', 'Keep', 'Save both']) {
        expect(on(tester, (c) => c.lead), isNotEmpty, reason: answer);
        await press(tester, answer);
      }
      expect(on(tester, (c) => c.lead), isEmpty);
      await letWork(tester);
    }
  });

  testWidgets('a page where nothing waits has no colour', (tester) async {
    for (final page in ['tasks&layout=list', 'time', 'report', 'settings']) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(on(tester, (c) => c.lead), isEmpty, reason: page);
    }
  });

  testWidgets('the timer is in ink while it runs', (tester) async {
    await studio.open(tester, 'page=today', width: 402);
    bool inInk() =>
        on(tester, (c) => c.foreground).any((part) => part.height > 150);
    expect(inInk(), isTrue);
    await press(tester, w.stopTimer);
    expect(inInk(), isFalse);
    await press(tester, w.startTimer);
    expect(inInk(), isTrue);
  });

  testWidgets('the sheet goes to the edges, unless the style cuts it up', (
    tester,
  ) async {
    Future<Rect> timer(String style) async {
      await studio.open(tester, 'page=today&preset=$style', width: 402);
      return tester.getRect(
        find
            .ancestor(
              of: drawn(w.stopTimer),
              matching: find.byWidgetPredicate(
                (widget) => '${widget.runtimeType}' == '_Cell',
              ),
            )
            .first,
      );
    }

    for (final style in ['default', 'ledger', 'billboard', 'newsprint']) {
      final cell = await timer(style);
      expect((cell.left, cell.right), (0, 402), reason: style);
    }
    for (final style in ['sticker', 'building_blocks']) {
      final cell = await timer(style);
      expect((cell.left, cell.right), (16, 386), reason: style);
    }
  });

  testWidgets('beside each other two parts have a rule between them, on the '
      'side the language reads from', (tester) async {
    for (final (language, first) in [('en', true), ('ar', false)]) {
      await studio.open(tester, 'page=today&lang=$language', width: 1440);
      final needs = on(tester, (c) => c.lead).first;
      final timer = on(
        tester,
        (c) => c.foreground,
      ).firstWhere((part) => part.height > 150);
      final between = first
          ? timer.left - needs.right
          : needs.left - timer.right;
      expect(between, BrutalThemeData.light().borderWidth, reason: language);
    }
  });
}
