// DesignContrastCheck: each word and icon's contrast against what is drawn
// under it, measured as advisories; problems only under the levels a test
// passes.
@Tags(['goldens'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

String get _flutterRoot =>
    Platform.environment['FLUTTER_ROOT'] ??
    File(Platform.resolvedExecutable)
        .parent
        .parent
        .parent
        .parent
        .parent
        .parent
        .path;

// The Flutter SDK's Roboto and Material's icon font, so words and icons are
// drawn in a typeface, not the test's boxes.
Future<void> _loadFonts() async {
  final fonts = '$_flutterRoot/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Bold']) {
    final file = File('$fonts/Roboto-$weight.ttf');
    roboto.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await roboto.load();
  final icons = File('$fonts/MaterialIcons-Regular.otf');
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
      .load();
}

const _white = Color(0xFFFFFFFF);
const _night = Color(0xFF121212);

// 1.x's faults, as levels a test passes: what neither Material nor Cupertino
// draws in its own palettes.
const _floors = DesignContrastLevels(
  words: 2.6,
  largeWords: 2.6,
  icons: 1.9,
  hints: 1.7,
);

// Material's bar, WCAG 2's AA; a hint is held as words of its size.
const _bars = DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3);

TextStyle _words(Color colour, {double size = 14, bool bold = false}) =>
    TextStyle(
      fontFamily: 'Roboto',
      fontSize: size,
      height: 1.2,
      color: colour,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    );

final _key = GlobalKey();

Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  Color ground = _white,
}) async {
  tester.view.physicalSize = const Size(600, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(600, 400)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: _key,
          child: ColoredBox(
            color: ground,
            child: Center(child: body),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<DesignReport> _check(
  WidgetTester tester,
  Widget body, {
  Color ground = _white,
  DesignContrastLevels levels = _floors,
}) async {
  await _pump(tester, body, ground: ground);
  return DesignContrastCheck(
    label: 'Fixture',
    failUnder: levels,
  ).check(_key.currentContext!, runAsync: tester.runAsync);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('words under a level the test passes are a problem, named '
      'with their colours', (tester) async {
    final report = await _check(
      tester,
      Text('Stop the timer', style: _words(const Color(0xFF1F3A68))),
      ground: _night,
    );
    expect(report.problems, [
      allOf(
        contains('words "Stop the timer" (14.0 px): #1f3a68 on #121212 reads'),
        contains('under 2.6:1'),
      ),
    ]);
    expect(report.verify, throwsA(isA<DesignCheckError>()));
  });

  testWidgets('with no levels it measures: each reading an advisory, never '
      'a problem', (tester) async {
    // Cupertino's secondaryLabel on white: 3.43:1.
    final report = await _check(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Fieldwork Studio', style: _words(const Color(0xFF8A8A8E))),
          Text('Save changes', style: _words(_white)),
        ],
      ),
      levels: const DesignContrastLevels(),
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, [
      'words "Fieldwork Studio" (14.0 px): #8a8a8e on #ffffff reads 3.43:1',
      'words "Save changes" (14.0 px): #ffffff on #ffffff reads 1.00:1',
    ]);
    report.verify();
    expect(
      const DesignContrastCheck(label: 'Fixture').failUnder,
      const DesignContrastLevels(),
    );
  });

  testWidgets("words under Material's 4.5:1, held to it, are a problem", (
    tester,
  ) async {
    final report = await _check(
      tester,
      Text('Fieldwork Studio', style: _words(const Color(0xFF8A8A8E))),
      levels: _bars,
    );
    expect(report.problems, [
      allOf(contains('words "Fieldwork Studio"'), contains('under 4.5:1')),
    ]);
  });

  testWidgets('words that read at 4.5:1 pass it', (tester) async {
    final report = await _check(
      tester,
      Text('Today', style: _words(const Color(0xFF595959))),
      levels: _bars,
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, [contains('words "Today"')]);
  });

  testWidgets('large words are held to 3:1, small ones to 4.5:1', (
    tester,
  ) async {
    const grey = Color(0xFF888888); // 3.54:1 on white
    final large = await _check(
      tester,
      Text('01:42', style: _words(grey, size: 26)),
      levels: _bars,
    );
    expect(large.problems, isEmpty);
    expect(large.advisories, [contains('large words "01:42"')]);
    final bold = await _check(
      tester,
      Text('01:42', style: _words(grey, size: 19, bold: true)),
      levels: _bars,
    );
    expect(bold.problems, isEmpty);
    final small = await _check(
      tester,
      Text('01:42', style: _words(grey, size: 18)),
      levels: _bars,
    );
    expect(small.problems, [contains('words "01:42"')]);
    // Large words with no level of their own are held to the words'.
    final asWords = await _check(
      tester,
      Text('01:42', style: _words(grey, size: 26)),
      levels: const DesignContrastLevels(words: 4.5),
    );
    expect(asWords.problems, [
      allOf(contains('large words "01:42"'), contains('under 4.5:1')),
    ]);
  });

  testWidgets('an icon is held to the icons level, and to none unset', (
    tester,
  ) async {
    const chevron = IconData(0xe15f, fontFamily: 'MaterialIcons');
    const faintIcon = Icon(chevron, size: 24, color: Color(0xFFAEAEB2));
    final faint = await _check(tester, faintIcon); // 2.21:1
    expect(faint.problems, isEmpty);
    expect(faint.advisories, [allOf(contains('an icon'), contains('2.21:1'))]);
    final bar = await _check(tester, faintIcon, levels: _bars);
    expect(bar.problems, [allOf(contains('an icon'), contains('under 3:1'))]);
    const goneIcon = Icon(chevron, size: 24, color: Color(0xFFDDDDDD));
    final gone = await _check(tester, goneIcon); // 1.36:1
    expect(gone.problems, [
      allOf(contains('an icon'), contains('under 1.9:1')),
    ]);
    final wordsOnly = await _check(
      tester,
      goneIcon,
      levels: const DesignContrastLevels(words: 4.5),
    );
    expect(wordsOnly.problems, isEmpty);
  });

  testWidgets(
    'a separator alone is held as an icon is, words with it are not',
    (tester) async {
      const faint = Color(0xFFAAAAAA); // 2.32:1 on white
      final dot = await _check(
        tester,
        Text('·', style: _words(faint, size: 20)),
      );
      expect(dot.problems, isEmpty);
      final dotBar = await _check(
        tester,
        Text('·', style: _words(faint, size: 20)),
        levels: _bars,
      );
      expect(dotBar.problems, [
        allOf(contains('a separator "·"'), contains('under 3:1')),
      ]);
      final words = await _check(
        tester,
        Text('Nov 20 · Field guide', style: _words(faint)),
      );
      expect(words.problems, [contains('words "Nov 20 · Field guide"')]);
      final gone = await _check(
        tester,
        Text('/', style: _words(const Color(0xFFDDDDDD), size: 20)), // 1.36:1
      );
      expect(gone.problems, [
        allOf(contains('a separator "/"'), contains('under 1.9:1')),
      ]);
    },
  );

  testWidgets('a hint is held to the hints level, or as words unset', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    Widget field(Color hint) => SizedBox(
      width: 240,
      height: 24,
      child: Stack(
        children: [
          EditableText(
            controller: controller,
            focusNode: focus,
            style: _words(const Color(0xFF000000)),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF888888),
          ),
          IgnorePointer(child: Text('Search tasks', style: _words(hint))),
        ],
      ),
    );
    // 2.0:1: over the floor for a hint, under it for words.
    const faint = Color(0xFFB7B7B7);
    final hint = await _check(tester, field(faint));
    expect(hint.problems, isEmpty);
    expect(hint.advisories, [contains('a hint "Search tasks"')]);
    final words = await _check(
      tester,
      Text('Search tasks', style: _words(faint)),
    );
    expect(words.problems, [contains('under 2.6:1')]);
    // 1.35:1: under the floor for a hint too.
    final gone = await _check(tester, field(const Color(0xFFDDDDDD)));
    expect(gone.problems, [
      allOf(contains('a hint "Search tasks"'), contains('under 1.7:1')),
    ]);
    final asWords = await _check(
      tester,
      field(faint),
      levels: const DesignContrastLevels(words: 2.6),
    );
    expect(asWords.problems, [
      allOf(contains('a hint "Search tasks"'), contains('under 2.6:1')),
    ]);
  });

  testWidgets('words in a layer of their own read on the ground under it', (
    tester,
  ) async {
    // A list paints each row in a repaint boundary of its own, which holds
    // the words but not the page under them.
    final report = await _check(
      tester,
      SizedBox(
        width: 300,
        height: 120,
        child: ListView(
          children: [
            Text('Open studio', style: _words(const Color(0xFF191C20))),
            Text('Field guide', style: _words(const Color(0xFF44474E))),
          ],
        ),
      ),
      levels: _bars,
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, hasLength(2));
  });

  testWidgets('a large hint is held to 3:1, as large words are', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    final report = await _check(
      tester,
      SizedBox(
        width: 300,
        height: 34,
        child: Stack(
          children: [
            EditableText(
              controller: controller,
              focusNode: focus,
              style: _words(const Color(0xFF000000), size: 26),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF888888),
            ),
            IgnorePointer(
              child: Text(
                'Amount',
                style: _words(const Color(0xFF888888), size: 26),
              ),
            ),
          ],
        ),
      ),
      levels: _bars,
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, [contains('a hint "Amount"')]);
  });

  testWidgets('a ratio just under a level is never printed as the level', (
    tester,
  ) async {
    // 2.9958:1, which rounds to 3.00.
    final report = await _check(
      tester,
      Text('Due soon', style: _words(const Color(0xFF959595))),
      levels: const DesignContrastLevels(words: 3),
    );
    expect(report.advisories, [contains('reads 2.99:1')]);
    expect(report.problems, [contains('reads 2.99:1, under 3:1')]);
  });

  testWidgets("words in their ground's own colour read 1:1, not hidden", (
    tester,
  ) async {
    final report = await _check(
      tester,
      Text('Save changes', style: _words(_white)),
    );
    expect(report.problems, [
      allOf(contains('words "Save changes"'), contains('reads 1.00:1')),
    ]);
  });

  testWidgets('words in a transparent colour are left out', (tester) async {
    final report = await _check(
      tester,
      Text('Reserved room', style: _words(const Color(0x00000000))),
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, isEmpty);
  });

  testWidgets(
    'words over a ground the boundary holds translucent are left out',
    (tester) async {
      // A dialog's surface read without the page behind it.
      for (final ground in const [Color(0x00000000), Color(0xCCF2F2F2)]) {
        final report = await _check(
          tester,
          Text('Cancel', style: _words(const Color(0xFF007AFF))),
          ground: ground,
        );
        expect(report.problems, isEmpty, reason: '$ground');
        expect(report.advisories, isEmpty, reason: '$ground');
      }
    },
  );

  testWidgets("a button whose own focus can't be taken is off", (tester) async {
    const faint = Color(0xFFDDDDDD); // 1.35:1
    Widget send() => Text('Send', style: _words(faint));
    // A disabled CupertinoButton: its focus round its semantics.
    final cupertino = await _check(
      tester,
      Focus(
        canRequestFocus: false,
        child: Semantics(button: true, onTap: () {}, child: send()),
      ),
    );
    expect(cupertino.problems, isEmpty);
    expect(cupertino.advisories, isEmpty);
    // A disabled DropdownButton: its focus inside its semantics.
    final dropdown = await _check(
      tester,
      Semantics(
        button: true,
        child: Focus(canRequestFocus: false, child: send()),
      ),
    );
    expect(dropdown.problems, isEmpty);
    // A CupertinoDialogAction: a live button with no focus of its own.
    final action = await _check(
      tester,
      Semantics(button: true, onTap: () {}, child: send()),
    );
    expect(action.problems, [contains('words "Send"')]);
    // A focus that can't be taken round words, no button.
    final bare = await _check(
      tester,
      Focus(canRequestFocus: false, child: send()),
    );
    expect(bare.problems, [contains('words "Send"')]);
    // A live button in a field that takes no focus itself
    // (DropdownButtonFormField): the nearest focus says.
    final field = await _check(
      tester,
      Focus(
        canRequestFocus: false,
        child: Semantics(button: true, child: Focus(child: send())),
      ),
    );
    expect(field.problems, [contains('words "Send"')]);
    // A focus off round a semantics boundary a live button stands in.
    final page = await _check(
      tester,
      Focus(
        canRequestFocus: false,
        child: Semantics(
          explicitChildNodes: true,
          child: Semantics(button: true, onTap: () {}, child: send()),
        ),
      ),
    );
    expect(page.problems, [contains('words "Send"')]);
    // A disabled DropdownButton's arrow: beside its item's button semantics,
    // under the focus that holds them.
    final arrow = await _check(
      tester,
      Focus(
        canRequestFocus: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(button: true, child: send()),
            Text('▾', style: _words(faint)),
          ],
        ),
      ),
    );
    expect(arrow.problems, isEmpty);
    // Words beside live controls, under a focus that holds their focuses.
    final shortcuts = await _check(
      tester,
      Focus(
        canRequestFocus: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Title', style: _words(faint)),
            Semantics(button: true, child: Focus(child: send())),
          ],
        ),
      ),
    );
    expect(shortcuts.problems, [
      contains('words "Title"'),
      contains('words "Send"'),
    ]);
    // A focus off round a page: the buttons its boundary holds are not the
    // focus's own.
    final route = await _check(
      tester,
      Focus(
        canRequestFocus: false,
        child: Semantics(
          explicitChildNodes: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(button: true, onTap: () {}, child: send()),
              Text('Title', style: _words(faint)),
            ],
          ),
        ),
      ),
    );
    expect(route.problems, [
      contains('words "Send"'),
      contains('words "Title"'),
    ]);
  });

  test('levels compare by value and say what they hold', () {
    const wcag = DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3);
    expect(wcag, _bars);
    expect(wcag.hashCode, _bars.hashCode);
    expect(wcag, isNot(_floors));
    expect(
      wcag.toString(),
      'DesignContrastLevels(words: 4.5, largeWords: 3.0, icons: 3.0, '
      'hints: null, controls: null)',
    );
  });

  testWidgets('a level is named as it is set', (tester) async {
    final report = await _check(
      tester,
      Text('Due soon', style: _words(const Color(0xFFA0A0A0))),
      levels: const DesignContrastLevels(words: 2.65),
    );
    expect(report.problems, [contains('under 2.65:1')]);
  });

  testWidgets("one word in the test's own font gives that problem, not 1:1", (
    tester,
  ) async {
    final report = await _check(
      tester,
      const Text(
        'Cancel',
        style: TextStyle(
          fontFamily: 'NotLoaded',
          fontSize: 14,
          color: Color(0xFF007AFF),
        ),
      ),
    );
    expect(report.problems, [contains("the test's own font")]);
  });

  testWidgets("a disabled control's words are left out", (tester) async {
    final report = await _check(
      tester,
      Semantics(
        enabled: false,
        button: true,
        child: Text('Save changes', style: _words(const Color(0xFFE4E4E4))),
      ),
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, isEmpty);
  });

  testWidgets('words are read through the opacity they are drawn at', (
    tester,
  ) async {
    final report = await _check(
      tester,
      Opacity(
        opacity: 0.45,
        child: Text('Later this week', style: _words(const Color(0xFF000000))),
      ),
    );
    expect(report.advisories, [contains('words "Later this week"')]);
  });

  testWidgets('words over a ground of many colours are left out', (
    tester,
  ) async {
    final report = await _check(
      tester,
      DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF000000), Color(0xFFFFFFFF), Color(0xFF0000FF)],
          ),
        ),
        child: Text('Over a picture', style: _words(const Color(0xFF777777))),
      ),
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, isEmpty);
  });

  testWidgets('words painted over are left out', (tester) async {
    final report = await _check(
      tester,
      Stack(
        children: [
          Text('Hidden', style: _words(const Color(0xFFEEEEEE))),
          const Positioned.fill(child: ColoredBox(color: _white)),
        ],
      ),
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, isEmpty);
  });

  // Words an open popover covers are
  // skipped, never read as the test's own font or as 1:1.
  // A look's test may run it from the root element, above every View
  // (`tester.binding.rootElement!`): it finds the view from what it reads.
  for (final (away, fromRoot) in [
    (false, false),
    (true, false),
    (false, true),
    (true, true),
  ]) {
    testWidgets(
      '${away ? 'words beside an open popover are read as before' : 'words an open popover covers are left out'}'
      '${fromRoot ? ', from the root element' : ''}',
      (tester) async {
        final controller = OverlayPortalController();
        final page = OverlayEntry(
          builder: (context) => Center(
            child: OverlayPortal(
              controller: controller,
              overlayChildBuilder: (context) => Positioned(
                left: away ? 0 : 150,
                top: away ? 0 : 140,
                width: away ? 120 : 300,
                height: away ? 60 : 120,
                child: ColoredBox(
                  color: _white,
                  child: Text(
                    'Mon Tue Wed Thu Fri\nSat Sun Mon Tue Wed\n'
                    'Thu Fri Sat Sun Mon\nTue Wed Thu Fri Sat',
                    style: _words(const Color(0xFF202020), size: 22),
                  ),
                ),
              ),
              child: ColoredBox(
                color: away ? const Color(0xFF888888) : const Color(0xFF1F3A68),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Save book',
                    style: _words(away ? const Color(0xFF777777) : _white),
                  ),
                ),
              ),
            ),
          ),
        );
        await _pump(
          tester,
          SizedBox(
            width: 600,
            height: 400,
            child: Overlay(initialEntries: [page]),
          ),
        );
        controller.show();
        await tester.pump();
        final report =
            await const DesignContrastCheck(
              label: 'Fixture',
              failUnder: _floors,
            ).check(
              fromRoot ? tester.binding.rootElement! : _key.currentContext!,
              runAsync: tester.runAsync,
            );
        if (away) {
          expect(report.problems, [contains('words "Save book"')]);
        } else {
          expect(report.problems, isEmpty);
          expect(
            report.advisories.where((a) => a.contains('Save book')),
            isEmpty,
          );
        }
        page.remove();
        await tester.pump();
        page.dispose();
      },
    );
  }

  testWidgets("words in the test's own font give that one problem", (
    tester,
  ) async {
    final report = await _check(
      tester,
      const Text(
        'Unloaded face',
        style: TextStyle(
          fontFamily: 'NotLoaded',
          fontSize: 14,
          color: Color(0xFFE0E0E0),
        ),
      ),
    );
    expect(report.problems, [contains("the test's own font")]);
  });

  testWidgets('sweep reads each palette by day and by night, headed', (
    tester,
  ) async {
    final shown = <String>[];
    final report =
        await const DesignContrastCheck(
          label: 'Fixture',
          failUnder: _floors,
        ).sweep(
          show: (palette, brightness) async {
            shown.add('${palette?.name}/${brightness.name}');
            final dark = brightness == Brightness.dark;
            await _pump(
              tester,
              Text(
                'Stop',
                style: _words(
                  palette?.accent ?? (dark ? _white : const Color(0xFF000000)),
                ),
              ),
              ground: dark ? _night : (palette?.neutral ?? _white),
            );
          },
          screen: () => _key.currentContext!,
          runAsync: tester.runAsync,
        );
    expect(shown, hasLength(12));
    expect(
      shown,
      containsAll(['null/light', 'null/dark', 'pastel + cream/dark']),
    );
    expect(
      report.problems,
      contains(startsWith('navy + white, night: words "Stop"')),
    );
    expect(
      report.problems.where((p) => p.startsWith('its own palette')),
      isEmpty,
    );
  });

  // A control at rest, 40 by 40, saying [checked] (or [toggled]): an 18 px
  // box in it, edged 2 px in [edge], or nothing drawn.
  Widget control({
    Color? edge,
    bool checked = false,
    bool? toggled,
    bool? mixed,
    bool enabled = true,
    bool radio = false,
  }) => Semantics(
    checked: toggled == null ? checked : null,
    toggled: toggled,
    mixed: mixed,
    enabled: enabled,
    inMutuallyExclusiveGroup: radio,
    label: 'Remember me',
    child: SizedBox.square(
      dimension: 40,
      child: Center(
        child: SizedBox.square(
          dimension: 18,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: edge == null ? null : Border.all(color: edge, width: 2),
            ),
          ),
        ),
      ),
    ),
  );

  const held = DesignContrastLevels(controls: 3);

  testWidgets('a checkbox at rest that draws nothing reads 1:1, a problem '
      'under the controls level', (tester) async {
    final report = await _check(tester, control(), levels: held);
    expect(report.problems, [
      'a checkbox "Remember me" at rest: #ffffff on #ffffff reads 1.00:1, '
          'under 3:1',
    ]);
  });

  testWidgets("one edged 3:1 or more passes, one under it doesn't", (
    tester,
  ) async {
    final dark = await _check(
      tester,
      control(edge: const Color(0xFF767676)),
      levels: held,
    );
    expect(dark.problems, isEmpty);
    expect(dark.advisories, [
      'a checkbox "Remember me" at rest: #767676 on #ffffff reads 4.54:1',
    ]);
    final pale = await _check(
      tester,
      control(edge: const Color(0xFFC4C4C4)),
      levels: held,
    );
    expect(pale.problems, [
      allOf(contains('#c4c4c4 on #ffffff reads 1.'), endsWith('under 3:1')),
    ]);
  });

  testWidgets('a radio and a switch at rest are read; checked, partly '
      'checked or disabled, a control is not', (tester) async {
    final radio = await _check(tester, control(radio: true), levels: held);
    expect(radio.problems, [startsWith('a radio "Remember me" at rest')]);
    final off = await _check(tester, control(toggled: false), levels: held);
    expect(off.problems, [startsWith('a switch "Remember me" at rest')]);
    // A radio whose own focus can't be taken, as a disabled RawRadio's.
    final focusOff = await _check(
      tester,
      Semantics(
        checked: false,
        inMutuallyExclusiveGroup: true,
        child: Focus(canRequestFocus: false, child: control(radio: true)),
      ),
      levels: held,
    );
    expect(focusOff.problems, isEmpty);
    for (final other in [
      control(checked: true),
      control(toggled: true),
      control(mixed: true),
      control(enabled: false),
    ]) {
      final report = await _check(tester, other, levels: held);
      expect(report.problems, isEmpty);
      expect(report.advisories, isEmpty);
    }
  });

  testWidgets('a segment wearing its words at its middle is left out; '
      'words beside the mark are not read as its edge', (tester) async {
    final segment = await _check(
      tester,
      Semantics(
        checked: false,
        inMutuallyExclusiveGroup: true,
        child: SizedBox(
          width: 96,
          height: 40,
          child: Center(
            child: Text('Daily', style: _words(const Color(0xFF000000))),
          ),
        ),
      ),
      levels: held,
    );
    expect(segment.problems, isEmpty);
    expect(segment.advisories, [startsWith('words "Daily"')]);
    final row = await _check(
      tester,
      Semantics(
        checked: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(dimension: 40),
            Text('Remember me', style: _words(const Color(0xFF000000))),
          ],
        ),
      ),
      levels: held,
    );
    expect(row.problems, [
      'a checkbox at rest: #ffffff on #ffffff reads 1.00:1, under 3:1',
    ]);
  });

  testWidgets('a thin edge is read at three times its size at least, so it '
      'covers whole pixels', (tester) async {
    await _pump(
      tester,
      Semantics(
        checked: false,
        child: SizedBox.square(
          dimension: 40,
          child: Padding(
            padding: const EdgeInsets.all(10.5),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF767676)),
              ),
            ),
          ),
        ),
      ),
    );
    final report = await const DesignContrastCheck(
      failUnder: held,
      pixelRatio: 1,
    ).check(_key.currentContext!, runAsync: tester.runAsync);
    expect(report.problems, isEmpty);
    expect(report.advisories, [
      'a checkbox at rest: #767676 on #ffffff reads 4.54:1',
    ]);
  });

  testWidgets('a control at rest is measured, never a problem, unheld', (
    tester,
  ) async {
    final report = await _check(
      tester,
      control(),
      levels: const DesignContrastLevels(),
    );
    expect(report.problems, isEmpty);
    expect(report.advisories, [contains('at rest')]);
  });

  test('the common palettes are the five people ask for most', () {
    expect(DesignPalette.common, hasLength(5));
    expect(DesignPalette.common.map((p) => p.accent.toARGB32()), [
      0xFF1F3A68,
      0xFF2E7D32,
      0xFFC9A227,
      0xFF6D28D9,
      0xFFF4A7B9,
    ]);
    expect(DesignPalette.purple.neutral, isNull);
    expect(DesignPalette.blackAndGold.neutral, const Color(0xFF111111));
  });
}
