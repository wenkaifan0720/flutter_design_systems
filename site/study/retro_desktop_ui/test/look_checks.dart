import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart'
    show RetroDesktopHighlight;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_retro_desktop/design/theme.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

/// What the frame just painted, four bytes a pixel.
Future<Uint8List> drawnPixels(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final data = await tester.runAsync(() async {
    // The layer the frame just painted, as a golden file's matcher takes it.
    // ignore: invalid_use_of_protected_member
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & view.size);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  });
  return Uint8List.sublistView(data!);
}

// What is Retro Desktop's own: a page and a talk stand on the desk at once, each
// in a window that is pulled by its title, and the styles the look can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintRetroDesktop(launch: launch, repository: repository),
    loadFonts: retroDesktopLoadFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  // The hours of the projects were teal, pink and green.
  testWidgets('One-bit is black and white', (tester) async {
    for (final theme in ['day', 'night']) {
      // Not a room with photographs in it.
      for (final page in ['today', 'time', 'report', 'project&id=workshops']) {
        await studio.open(
          tester,
          'page=$page&preset=one-bit&theme=$theme',
          width: 1440,
        );
        final pixels = await drawnPixels(tester);
        var coloured = 0;
        for (var i = 0; i < pixels.length; i += 4) {
          final (r, g, b) = (pixels[i], pixels[i + 1], pixels[i + 2]);
          if (math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)) > 12) {
            coloured++;
          }
        }
        expect(coloured, 0, reason: '$page in $theme');
      }
    }
  });

  // On the chosen row its folder was ink on ink, and with the dots gone nothing
  // said which hatch of the bar was whose.
  testWidgets(
    'One-bit shows the chosen project\'s folder and whose a hatch is',
    (tester) async {
      for (final theme in ['day', 'night']) {
        await studio.open(
          tester,
          'page=project&id=guide&preset=one-bit&theme=$theme',
          width: 1440,
        );
        final width = tester.binding.renderViews.first.size.width.round();
        final pixels = await drawnPixels(tester);
        // How much of [box] is light.
        double light(Rect box) {
          var count = 0;
          for (var y = box.top.ceil(); y < box.bottom.floor(); y++) {
            for (var x = box.left.ceil(); x < box.right.floor(); x++) {
              if (pixels[(y * width + x) * 4] > 127) count++;
            }
          }
          return count /
              ((box.bottom.floor() - box.top.ceil()) *
                  (box.right.floor() - box.left.ceil()));
        }

        final folder = find.descendant(
          of: find.byWidgetPredicate(
            (widget) => widget is StintOpenRow && widget.open,
          ),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint &&
                '${widget.painter.runtimeType}' == '_FolderPainter',
          ),
        );
        expect(light(tester.getRect(folder)), inExclusiveRange(.08, .92));

        final hatches = find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              '${widget.painter.runtimeType}' == '_HatchPainter',
        );
        expect(hatches.evaluate().length, greaterThan(1));
        final shares = [
          for (final hatch in hatches.evaluate())
            light(tester.getRect(find.byElementPredicate((e) => e == hatch))),
        ];
        // The first is solid, the others have paper in them.
        expect((shares.first - shares[1]).abs(), greaterThan(.08));
      }
    },
  );

  // The line round the key only turned a shade darker.
  testWidgets('a phone\'s bar shows the focus with a ring', (tester) async {
    await studio.open(tester, 'page=today');
    final ring = find.byWidgetPredicate(
      (widget) => widget is RetroDesktopHighlight && widget.focused,
    );
    Finder ringed(String name) =>
        find.descendant(of: ring, matching: find.text(name));
    for (var i = 0; i < 60 && ringed(w.today).evaluate().isEmpty; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(ringed(w.today), findsOne);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(ringed(w.today), findsNothing);
    expect(ringed(w.tasks), findsOne);
  });

  // The names and the times of a task's comments were white on the page's grey: on
  // a phone the page is no window to the package, and they took the desk's ink.
  testWidgets('all words on a phone\'s page can be read on it', (tester) async {
    double light(Color color) => color.computeLuminance() + .05;
    for (final style in siteStyles.keys) {
      for (final theme in ['day', 'night']) {
        await studio.open(
          tester,
          'page=comments&preset=$style&theme=$theme',
          width: 402,
        );
        final name = find.text('Sam Okafor').first;
        final ground = RetroDesktopTheme.of(tester.element(name))
            .colors
            .platinum;
        for (final words in [name, find.text('15:22').first]) {
          final text = tester.widget<RichText>(
            find.descendant(of: words, matching: find.byType(RichText)),
          );
          final a = light(text.text.style!.color!), b = light(ground);
          expect(
            a > b ? a / b : b / a,
            greaterThan(4.5),
            reason: '${text.text.toPlainText()} in $style, $theme',
          );
        }
      }
    }
  });

  Finder window(String title) => find.byWidgetPredicate(
    (widget) =>
        widget is RetroDesktopWindow &&
        widget.title is Text &&
        (widget.title as Text).data == title,
  );
  bool front(WidgetTester tester, String title) =>
      RetroDesktopWindowScope.maybeOf(tester.element(window(title).first))!
          .active;

  testWidgets('a talk opens over the page, which stays on the desk', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    await press(tester, 'Noor Haddad');
    expect(front(tester, 'Noor Haddad'), isTrue);
    expect(front(tester, w.tasks), isFalse);
    // Only the window in front is heard and gone through with Tab.
    expect(control(w.newTask), findsNothing);

    // A press on the page brings it to the front, and the talk stays open.
    await tester.tapAt(
      tester.getTopLeft(window(w.tasks).first) + const Offset(60, 300),
    );
    await settle(tester);
    expect(front(tester, w.tasks), isTrue);
    expect(front(tester, 'Noor Haddad'), isFalse);
    expect(control(w.newTask), findsOne);

    // Closed, it is gone, and the page is in front.
    await press(tester, 'Noor Haddad');
    await press(tester, 'Close');
    expect(window('Noor Haddad'), findsNothing);
    expect(front(tester, w.tasks), isTrue);
  });

  testWidgets('a title takes a second line as its words come to it', (
    tester,
  ) async {
    await studio.open(tester, 'page=detail', width: 360);
    final field = find.byType(RetroDesktopTextField).first;
    final one = tester.getSize(field).height;
    await tester.showKeyboard(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    tester.testTextInput.enterText(
      'Proof the studio map and the walking route with Sam',
    );
    await tester.pump();
    expect(tester.getSize(field).height, greaterThan(one + 12));
    // The keyboard stays with it.
    expect(tester.testTextInput.hasAnyClients, isTrue);
    expect(
      tester
          .state<EditableTextState>(
            find.descendant(of: field, matching: find.byType(EditableText)),
          )
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a talk opens beside the page on a wide desk', (tester) async {
    await studio.open(tester, 'page=tasks', width: 2560, height: 1300);
    await press(tester, 'Noor Haddad');
    final page = tester.getRect(window(w.tasks).first);
    final talk = tester.getRect(window('Noor Haddad').first);
    expect(talk.left - page.right, 12);
    expect(talk.top, page.top);
  });

  testWidgets('two wide initials are whole on a small face', (tester) async {
    for (final style in siteStyles.keys) {
      await studio.open(
        tester,
        'page=tasks&lang=es&preset=$style',
        width: 1024,
      );
      final faces = [
        for (final part in find.text('SO').evaluate())
          tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.byWidget(part.widget),
              matching: find.byType(RichText),
            ),
          ),
      ];
      expect(faces, isNotEmpty, reason: style);
      for (final face in faces) {
        expect(
          face.size.width,
          greaterThanOrEqualTo(face.getMaxIntrinsicWidth(double.infinity) - .1),
          reason: style,
        );
        final box = face.parent!.parent! as RenderBox;
        Offset middle(RenderBox part) =>
            part.localToGlobal(part.size.center(Offset.zero));
        expect(
          (middle(face) - middle(box)).distance,
          lessThan(1),
          reason: 'In $style they stand off the middle.',
        );
      }
    }
  });

  // Too narrow for one line of controls, the switch took the whole of its line,
  // and the key at the end lay over it.
  for (final language in StintLanguage.values) {
    testWidgets('New task stands beside the views, not over them, '
        '${language.name}', (tester) async {
      final w = StintWords(language);
      for (final width in [680.0, 834.0, 1024.0, 1280.0, 1440.0]) {
        for (final letters in ['1', '1.5', '2']) {
          for (final view in ['board', 'list']) {
            final page =
                'page=tasks&layout=$view&scale=$letters&lang=${language.name}';
            await studio.open(tester, page, width: width);
            fits(tester, '$page at ${width.round()}');
            final key = tester.getRect(drawn(w.newTask).last);
            for (final arrangement in Arrangement.values) {
              final view = tester.getRect(
                drawn(w.arrangementName(arrangement)).first,
              );
              // The faces reach out beyond their words.
              expect(
                view.inflate(8).overlaps(key.inflate(8)),
                isFalse,
                reason: '$page at ${width.round()}: $view, $key',
              );
            }
          }
        }
      }
    });
  }

  // Where the close key stands at a title's end, the grip of the title lay over it.
  for (final (language, close) in [('en', 'Close'), ('ar', 'الإغلاق')]) {
    testWidgets('a press on its close key closes a window, $language', (
      tester,
    ) async {
      for (final style in siteStyles.keys) {
        await studio.open(
          tester,
          'page=chat&id=quill&lang=$language&preset=$style',
          width: 1024,
        );
        expect(window('Quill'), findsWidgets, reason: style);
        await tester.tapAt(
          tester.getCenter(find.bySemanticsLabel(close).last),
          kind: PointerDeviceKind.mouse,
        );
        await settle(tester);
        expect(window('Quill'), findsNothing, reason: style);
      }
    });
  }

  for (final language in ['en', 'ar']) {
    testWidgets('a window goes where its title is pulled, $language', (
      tester,
    ) async {
      await studio.open(
        tester,
        'page=chat&id=quill&lang=$language',
        width: 1440,
      );
      Rect at() => tester.getRect(window('Quill').first);
      final was = at();
      Future<void> pull(Offset from, Offset by) async {
        final mouse = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        for (var step = 0; step < 10; step++) {
          await mouse.moveBy(by / 10);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await mouse.up();
        await settle(tester);
      }

      final title = Offset(was.center.dx + 90, was.top + 12);
      await pull(title, const Offset(-200, -60));
      expect(at().size, was.size);
      expect(at().left, closeTo(was.left - 200, 24));
      expect(at().top, closeTo(was.top - 60, 24));
      // It can't be lost: its title stays in reach.
      await pull(
        Offset(at().center.dx + 90, at().top + 12),
        const Offset(0, -900),
      );
      expect(at().top, greaterThanOrEqualTo(40));
      expect(tester.takeException(), isNull);
    });
  }
}
