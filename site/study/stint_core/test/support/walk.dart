import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'asides.dart';
import 'broken_words.dart';
import 'controls.dart';
import 'dates.dart';
import 'deal.dart';
import 'english.dart';
import 'figures.dart';
import 'kept.dart';
import 'lines.dart';
import 'overflow.dart';
import 'ready.dart';
import 'runs_off.dart';
import 'screen.dart';

// A window and the size of the letters in it. The narrowest phone and the largest
// letters are where words have the least room.
typedef _Room = ({double width, double height, double letters});
const _byFinger = <_Room>[
  (width: 360, height: 740, letters: 1),
  (width: 402, height: 874, letters: 2),
  (width: 680, height: 900, letters: 1),
  (width: 834, height: 1112, letters: 1.5),
];
const _byMouse = <_Room>[
  (width: 1024, height: 768, letters: 1),
  (width: 1440, height: 960, letters: 2),
  (width: 1920, height: 1080, letters: 1),
];

// A page, what is pressed on it, and whether it has nothing in it.
typedef _State = ({
  String page,
  List<Pattern> Function(StintWords w) presses,
  bool empty,
});

const _places = {'today', 'tasks', 'projects', 'chats', 'time', 'settings'};

List<Pattern> _nothing(StintWords _) => const [];

// A project's own tab, not the place of the same name.
Pattern _tab(String name) => RegExp('^${RegExp.escape(name)}(\$|[,،]|\n)');

final _states = <_State>[
  for (final page in [
    'today',
    'tasks',
    'tasks&layout=list',
    'detail',
    'comments',
    'time',
    'report',
    'projects',
    'team',
    'project&id=guide',
    'project&id=workshops',
    'chats',
    'chat&id=quill',
    'chat&id=tally',
    'chat&id=pin',
    'chat&id=noor',
    'chat&id=chat-1',
    'chat&id=new',
    'settings',
  ])
    (page: page, presses: _nothing, empty: false),
  for (final (page, presses) in <(String, List<Pattern> Function(StintWords))>[
    ('today', (w) => [w.keep]),
    ('today', (w) => [w.startNew]),
    ('today', (w) => [w.startNew, w.aProject]),
    ('today', (w) => [starting(w.searchOrAsk)]),
    ('today', (w) => [w.sendNow]),
    ('tasks', (w) => [starting(w.filters)]),
    ('tasks', (w) => [w.newTask]),
    ('detail', (_) => [starting('studio-map')]),
    ('project&id=guide', (w) => [_tab(w.tasks)]),
    ('project&id=guide', (w) => [starting(w.files)]),
    ('project&id=guide', (w) => [w.editProject]),
    ('chat&id=tally', (w) => [w.saveBoth]),
    ('chat&id=pin', (w) => [starting(w.aboutIt)]),
    ('chat&id=noor', (w) => [starting(w.aboutIt)]),
    ('chat&id=pin', (w) => [w.more]),
    ('time', (w) => [w.addEntry]),
    ('settings', (w) => [w.takeTour]),
  ])
    (page: page, presses: presses, empty: false),
  for (final page in [
    'today',
    'tasks',
    'time',
    'report',
    'projects',
    'team',
    'project&id=guide',
    'chats',
  ])
    (page: page, presses: _nothing, empty: true),
];

// Light and dark, each with the room of its own and compact.
const _modes = [
  (Appearance.light, false),
  (Appearance.dark, false),
  (Appearance.light, true),
  (Appearance.dark, true),
];

/// What is wrong with the page now that can be wrong with any page:
///
/// - on a [place], a text runs past the card, the pane or the window it stands in;
/// - a line ends inside a word;
/// - a figure is cut, on a page that [counts];
/// - a press at the middle of a control doesn't reach it, or choices are heard as one
///   ([controlFaults]);
/// - something is said in English while the app speaks another [language];
/// - in English the day comes before the month.
Iterable<String> pageFaults(
  WidgetTester tester, {
  required StintLanguage language,
  required double width,
  double letters = 1,
  bool counts = false,
  bool place = false,
}) => [
  ...saidInEnglish(tester, language),
  if (language == StintLanguage.en) ...dayFirstDates(tester),
  // What is opened from a place may leave a part of it in sight, or lie over it.
  if (place && letters == 1) ...runsOff(tester, width),
  // Large words on a phone may have less room than one of them needs.
  if (letters < 2 && language != StintLanguage.zh)
    for (final word in brokenWords(tester)) 'a line ends inside the word $word',
  ...controlFaults(tester),
  if (counts && width > 400)
    for (final line in cutFigures(tester)) 'cut: $line',
];

/// Goes through every page and what opens over it, and asks of each that nothing
/// runs over, that no error comes, and all of [pageFaults].
///
/// The windows, the size of the letters, the languages, light and dark, compact and
/// a design system's [styles] and palettes are dealt out ([deal]): any two of them
/// come together, and each with every page. [design] is the turn they are dealt in,
/// so that what 34 design systems share is seen in most threes, too.
void checkWalk({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  required Future<void> Function() loadFonts,
  required String design,
  List<String> styles = const [],

  /// Styles whose letters are so large that a phone has no room for them twice as
  /// large, and why.
  Map<String, String> notLarge = const {},

  /// Whether each look opens the page anew, instead of changing the one that stands.
  bool anew = false,
}) {
  final studio = StudioTester(app, loadFonts: loadFonts);
  final several = styles.isEmpty ? 1 : styles.length;
  const rooms = [..._byFinger, ..._byMouse];
  const languages = StintLanguage.values;
  final turn = design.codeUnits.fold(
    7,
    (sum, unit) => (sum * 31 + unit) % 9973,
  );
  // What opens over a page is opened anew for each look, and is not dealt every
  // style: those come round.
  final still = _states.indexWhere((state) => state.presses != _nothing);
  final last = _states.lastIndexWhere((state) => state.presses != _nothing);
  final plain = [
    for (final (i, _) in _states.indexed)
      if (i < still || i > last) i,
  ];
  final rows = [
    for (final row in deal([
      plain.length,
      rooms.length,
      languages.length,
      _modes.length,
      several,
      6,
    ], turn: turn))
      [plain[row.first], ...row.skip(1)],
    for (final (i, row) in deal([
      last - still + 1,
      rooms.length,
      languages.length,
      _modes.length,
    ], turn: turn).indexed)
      [still + row.first, ...row.skip(1), i % several, i % 6],
  ];

  for (final (device, own) in [
    ('a phone and a tablet', _byFinger),
    ('a computer', _byMouse),
  ]) {
    testWidgets('every page holds in the windows of $device', (tester) async {
      await mouseOn(tester, own.first.width);
      final faults = <String, List<String>>{};
      var where = '', palettes = <String>[];
      void found(String fault) => (faults[fault] ??= []).add(where);
      final report = FlutterError.onError;
      try {
        for (final (at, state) in _states.indexed) {
          final looks = [
            for (final row in rows)
              if (row.first == at && own.contains(rooms[row[1]])) row,
          ];
          final again = state.presses != _nothing;
          StintRepository? repository() => state.empty
              ? StintRepository(clock: () => studyMorning, empty: true)
              : null;
          StintSettings? settings;
          StintLanguage? spoken;
          final compared = <double>{};
          for (var i = 0; i < looks.length; i++) {
            final row = looks[i];
            final room = rooms[row[1]], language = languages[row[2]];
            final (appearance, compact) = _modes[row[3]];
            var style = styles.length > 1 ? styles[row[4]] : null;
            if (room.letters == 2 &&
                room.width < 600 &&
                notLarge.containsKey(style)) {
              style = styles.firstWhere(
                (other) => !notLarge.containsKey(other),
              );
            }
            final w = StintWords(language);
            final query = [
              'page=${state.page}',
              'lang=${language.name}',
              if (room.letters != 1) 'scale=${room.letters}',
              if (appearance == Appearance.dark) 'theme=dark',
              if (compact) 'density=compact',
              if (style != null) 'preset=$style',
              if (palettes.isNotEmpty)
                'palette=${palettes[row.last % palettes.length]}',
            ].join('&');
            where = [
              '${room.width.round()}, $query',
              if (state.empty) 'with nothing in it',
            ].join(', ');
            final wrong = <String>[];
            FlutterError.onError = (details) {
              if (!isSeen(details)) return;
              wrong.add(details.exceptionAsString().split('\n').first);
            };
            // An open task keeps its words as they were written, in the language they
            // were in.
            final open =
                anew ||
                settings == null ||
                again ||
                language != spoken &&
                    const {'detail', 'comments'}.contains(state.page);
            spoken = language;
            if (open) {
              (_, settings) = await studio.start(
                tester,
                query,
                width: room.width,
                height: room.height,
                step: 300,
                repository: repository(),
              );
              for (final label in state.presses(w)) {
                // Some of it stands open on a wide window, or on a tab of its own
                // on a phone.
                if (control(label).evaluate().isEmpty) break;
                await press(tester, label, step: 300);
                where = '$where, "$label" pressed';
              }
            } else {
              studio.resize(tester, room.width, room.height);
              settings.update(
                () => settings!
                  ..language = language
                  ..scale = room.letters
                  ..appearance = appearance
                  ..compact = compact
                  ..preset = style ?? settings.preset
                  ..accent = palettes.isEmpty
                      ? null
                      : palettes[row.last % palettes.length],
              );
              await settle(tester, 900, 450);
            }
            palettes = [for (final palette in settings.palettes) palette.id];
            // A task's page turns once it has its words, and hears no press until then.
            await settle(tester, 300, 100);
            FlutterError.onError = report;
            if (await standIn(tester)) {
              settings = null;
              looks.add(row);
              continue;
            }
            wrong.forEach(found);
            pageFaults(
              tester,
              language: language,
              width: room.width,
              letters: room.letters,
              // A new project's dates stand in a field, which is the design system's
              // own and has one line.
              counts:
                  const {'today', 'time', 'report'}.contains(state.page) &&
                  !state.presses(w).contains(w.aProject),
              place: !again && _places.contains(state.page),
            ).forEach(found);
            holesInFilters(tester).forEach(found);
            if (room.letters == 1) {
              if (room.width > 1000) namesTogether(tester).forEach(found);
              createFaults(
                tester,
                w: w,
                design: design,
                width: room.width,
              ).forEach(found);
            }
            // A talk has only what was said last.
            if (room.letters > 1 &&
                !again &&
                !state.page.startsWith('chat&') &&
                compared.add(room.letters)) {
              // All of the page is there in a window this high, however it scrolls.
              studio.resize(tester, room.width, 12000);
              await settle(tester, 600, 300);
              final large = await pressable(tester);
              (_, settings) = await studio.start(
                tester,
                query.replaceFirst('&scale=${room.letters}', ''),
                width: room.width,
                height: 12000,
                step: 300,
                repository: repository(),
              );
              final usual = await pressable(tester);
              // What takes another form has another name: tabs may be one menu. And a
              // page may take the form it has on a phone, which sorts no table.
              var gone = usual.difference(large);
              if (large.difference(usual).isNotEmpty) gone = {};
              if (gone.isNotEmpty && room.width > 600) {
                studio.resize(tester, 402, 12000);
                await settle(tester, 600, 300);
                gone = gone.intersection(await pressable(tester));
              }
              for (final name in gone) {
                found('"$name" can\'t be pressed in large letters');
              }
            }
            if ((room.width == 360 || room.width == 1024) &&
                const {StintLanguage.en, StintLanguage.es}.contains(language)) {
              lineFaults(tester, phone: room.width < 600).forEach(found);
              if (state.page == 'today' && !again && room.width < 600) {
                footFaults(tester, [
                  for (final place in Place.tabs) w.nameOf(place),
                ], room.height).forEach(found);
              }
            }
          }
          await tester.pumpWidget(const SizedBox.shrink());
        }
      } finally {
        FlutterError.onError = report;
      }
      expect(
        faults,
        isEmpty,
        reason: [
          for (final MapEntry(key: fault, value: places) in faults.entries)
            '$fault (${places.take(2).join('; ')}'
                '${places.length > 2 ? ' and ${places.length - 2} more' : ''})',
        ].join('\n'),
      );
    }, variant: deviceAt(own.first.width));
  }
}
