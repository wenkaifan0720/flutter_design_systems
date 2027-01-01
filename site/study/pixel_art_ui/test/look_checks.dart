import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Pixel's own: everything stands on its grid, the timer and the
// companions are in the status bar on every page, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintPixelArt(launch: launch, repository: repository),
    loadFonts: pixelLoadFonts,
  );

  // In Arabic at 800 the bar at the foot was 18 px too long.
  // "Now: Edit the walking ro…"
  // They began at their start, the last one's time behind the field.
  testWidgets('the comments of a task open at their end, as a chat does', (
    tester,
  ) async {
    await studio.open(tester, 'page=detail', width: 360, height: 640);
    await press(tester, starting(w.comments));
    final page = Scrollable.of(tester.element(find.byType(TaskThread)))
        .position;
    expect(page.maxScrollExtent, greaterThan(0));
    expect(page.pixels, page.maxScrollExtent);
    final before = page.maxScrollExtent;
    await write(tester, w.writeComment, 'The paper is ordered.');
    await press(tester, w.send);
    expect(page.maxScrollExtent, greaterThan(before));
    expect(page.pixels, page.maxScrollExtent);
    // The task itself is read from its top.
    await press(tester, starting(w.details));
    expect(page.pixels, 0);
  });

  // A screen's pixels are finer than a test's: the field lays its words out in them.
  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    testWidgets("the key beside a message stands on its field's middle", (
      tester,
    ) async {
      for (final width in [402.0, 1440.0]) {
        for (final ratio in [1.0, 2.0, 3.0]) {
          await studio.open(tester, 'page=chat&id=quill', width: width);
          tester.view
            ..devicePixelRatio = ratio
            ..physicalSize = Size(width, 874) * ratio;
          await settle(tester);
          final field = tester.getRect(find.byType(PixelTextField).last);
          final key = tester.getRect(
            find
                .descendant(
                  of: find.byType(FieldAndButton),
                  matching: find.byType(PixelIconButton),
                )
                .last,
          );
          expect(
            key.center.dy,
            closeTo(field.center.dy, 2),
            reason: '$width at $ratio: $field, $key',
          );
        }
      }
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets("a companion's mark is no larger beside the face in large text", (
    tester,
  ) async {
    await studio.open(tester, 'page=today&scale=2', width: 1440);
    // Without room for the names, each mark is on its face's corner.
    final marks = find.descendant(
      of: find.byType(PositionedDirectional),
      matching: find.byType(PixelWorkMark),
    );
    expect(marks, findsWidgets);
    for (final mark in marks.evaluate()) {
      final faces = find
          .ancestor(
            of: find.byWidget(mark.widget),
            matching: find.byType(Stack),
          )
          .first;
      expect(mark.size!.width, lessThan(tester.getSize(faces).width / 2));
    }
  });

  testWidgets('the count beside Comments is whole in letters twice as large', (
    tester,
  ) async {
    await studio.open(tester, 'page=detail&scale=2', width: 402);
    final views = tester.getRect(find.byType(PixelTabBar));
    final count = tester.getRect(
      find.descendant(
        of: find.byType(PixelTabBar),
        matching: find.byType(PixelBadge),
      ),
    );
    expect(count.right, lessThan(views.right - 4));
  });

  testWidgets("a page's name is no smaller than the words under it", (
    tester,
  ) async {
    for (final scale in ['1', '1.5', '2']) {
      for (final (query, name, under) in [
        ('page=detail', w.taskDetail, w.title),
        ('page=time', w.nameOf(Place.time), null),
        ('page=settings', w.settings, w.appearance),
      ]) {
        await studio.open(tester, '$query&scale=$scale', width: 402);
        double high(String words) => tester
            .renderObject<RenderParagraph>(drawn(words).first)
            .text
            .style!
            .fontSize!;
        final line = tester.renderObject<RenderParagraph>(drawn(name).first);
        expect(line.didExceedMaxLines, isFalse, reason: '$name at $scale');
        if (under == null) continue;
        expect(
          high(name),
          greaterThanOrEqualTo(high(under)),
          reason: '$name at $scale',
        );
      }
    }
  });

  testWidgets('what everybody does now is read whole on a small phone', (
    tester,
  ) async {
    await studio.open(tester, 'page=team', width: 360, height: 1800);
    final now = find.textContaining('Now: ');
    expect(now, findsWidgets);
    for (final facts in now.evaluate()) {
      final words = tester.renderObject<RenderParagraph>(
        find
            .descendant(
              of: find.byWidget(facts.widget),
              matching: find.byType(RichText),
            )
            .first,
      );
      expect(
        words.didExceedMaxLines,
        isFalse,
        reason: words.text.toPlainText(),
      );
    }
  });

  testWidgets('the bar at the foot fits in every window', (tester) async {
    for (final lang in ['en', 'ar', 'zh', 'es']) {
      for (final scale in ['1', '1.5', '2']) {
        await studio.open(
          tester,
          'page=today&lang=$lang&scale=$scale',
          width: 600,
        );
        for (var width = 600.0; width <= 1300; width += 25) {
          studio.resize(tester, width);
          await settle(tester, 600, 300);
          fits(tester, '$lang, ${width.round()}, $scale');
        }
      }
    }
  });

  testWidgets('the timer stands in the status bar on Today and on Time', (
    tester,
  ) async {
    final stop = find.byWidgetPredicate(
      (widget) =>
          widget is PixelIconButton && widget.semanticLabel == w.stopTimer,
    );
    for (final width in [402.0, 834.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      final at = tester.getRect(stop);
      expect(at.top, greaterThan(874 * .7), reason: 'at ${width.round()}');
      await studio.open(tester, 'page=time', width: width);
      expect(tester.getRect(stop), at, reason: 'Time at ${width.round()}');
      for (final place in ['tasks', 'projects', 'chats']) {
        await studio.open(tester, 'page=$place', width: width);
        expect(stop, findsNothing, reason: '$place at ${width.round()}');
      }
    }
  });

  // A sign alone ends where its line does, and the room round it past that.
  for (final lang in ['en', 'ar']) {
    testWidgets('a sign alone is pressed past the line it ends ($lang)', (
      tester,
    ) async {
      var seen = 0;
      for (final width in [402.0, 834.0, 1440.0]) {
        for (final page in [
          'today',
          'tasks&layout=list',
          'project&id=guide',
          'project&id=guide&tab=about',
          'time',
        ]) {
          await studio.open(tester, 'page=$page&lang=$lang', width: width);
          final signs = find.byWidgetPredicate(
            (widget) => widget is PixelIconButton && widget.flat,
          );
          for (final element in signs.evaluate()) {
            final key = element.renderObject! as RenderBox;
            final place = key.localToGlobal(Offset.zero) & key.size;
            bool hears(Offset at) => tester
                .hitTestOnBinding(at)
                .path
                .any((entry) => entry.target == key);
            if (!hears(place.center)) continue;
            final end = lang == 'ar' ? place.left + 1 : place.right - 1;
            expect(
              hears(Offset(end, place.center.dy)),
              isTrue,
              reason:
                  '${(element.widget as PixelIconButton).semanticLabel} on '
                  '$page at ${width.round()}',
            );
            seen++;
          }
        }
      }
      expect(seen, greaterThan(20));
    });
  }

  checkEnds(studio, design: 'pixel_art_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  // On a tablet the track ran over the whole page, with the two at its start.
  testWidgets('a task\'s views fill the track they lie in', (tester) async {
    for (final width in [402.0, 680.0, 834.0]) {
      await studio.open(tester, 'page=detail', width: width);
      final track = tester.getRect(find.byType(PixelTabBar));
      final last = tester.getRect(
        find
            .descendant(
              of: find.byType(PixelTabBar),
              matching: find.text(w.comments),
            )
            .first,
      );
      expect(last.right, greaterThan(track.center.dx + track.width / 8));
    }
  });

  testWidgets('a companion in the status bar opens their talk', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(words(tester), isNot(contains('Message Quill')));
    await press(tester, RegExp('^Quill, '));
    expect(words(tester), contains('Message Quill'));
  });
}
