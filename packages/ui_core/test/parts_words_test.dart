// The words the small parts for change say by themselves: a mark for work, a
// followed list, code, sound as bars, in the reader's language.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Words that extend RawWidgetsLocalizations itself, not the English.
class _Bare extends RawWidgetsLocalizations {
  const _Bare();

  @override
  String formatDecimal(num value, {int? fractionDigits}) => '$value';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Each word the parts say, by what it is for.
Map<String, String> _said(RawWidgetsLocalizations words) => {
  for (final state in RawWorkState.values)
    state.name: words.workStateLabel(state),
  'followEnd': words.followEndLabel,
  'showSidebar': words.showSidebarTooltip,
  'hideSidebar': words.hideSidebarTooltip,
  'copied': words.copiedLabel,
  'added': words.codeLineAddedLabel,
  'removed': words.codeLineRemovedLabel,
  'voice': words.voiceMessageLabel,
  'recording': words.recordingLabel,
  'position': words.playbackPositionLabel(
    const Duration(seconds: 12),
    const Duration(minutes: 72, seconds: 5),
  ),
  'new': words.newCountLabel(3),
};

Widget _in(Locale locale, Widget child) => Localizations(
  locale: locale,
  delegates: const [
    RawWidgetsLocalizations.delegate,
    RawWidgetsLocalizations.widgetsDelegate,
  ],
  child: DefaultTextStyle(
    style: const TextStyle(fontSize: 10, height: 1),
    child: Center(child: SizedBox(width: 300, child: child)),
  ),
);

void main() {
  const english = {
    'waiting': 'Waiting',
    'working': 'Working',
    'needsYou': 'Needs you',
    'paused': 'Paused',
    'done': 'Done',
    'failed': 'Failed',
    'followEnd': 'Go to the newest',
    'showSidebar': 'Show the side list',
    'hideSidebar': 'Hide the side list',
    'copied': 'Copied',
    'added': 'Added',
    'removed': 'Removed',
    'voice': 'Voice message',
    'recording': 'Recording',
    'position': '0:12 of 1:12:05',
    'new': '3 new',
  };

  test('English, and words that have none of their own', () {
    expect(_said(const DefaultRawWidgetsLocalizations()), english);
    expect(_said(const _Bare()), english);
  });

  test('every other language has its own, the six states apart', () {
    // Filipino says voice message as English does.
    const alike = {'fil': 'voice'};
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final words = RawWidgetsLocalizations.forLocale(locale);
      for (final MapEntry(:key, :value) in _said(words).entries) {
        if (alike[locale.languageCode] == key) continue;
        expect(value, isNot(english[key]), reason: '$locale $key');
      }
      expect(
        RawWorkState.values.map(words.workStateLabel).toSet(),
        hasLength(RawWorkState.values.length),
        reason: '$locale',
      );
    }
  });

  test('counts and times in the language\'s forms and digits', () {
    String counted(String language, int n) =>
        RawWidgetsLocalizations.forLocale(Locale(language)).newCountLabel(n);
    expect([1, 2, 5, 21].map((n) => counted('uk', n)), [
      '1 нове',
      '2 нові',
      '5 нових',
      '21 нове',
    ]);
    expect([1, 2, 3].map((n) => counted('ar', n)), [
      'واحد جديد',
      'اثنان جديدان',
      '٣ جديدة',
    ]);
    expect(
      RawWidgetsLocalizations.forLocale(const Locale('fa'))
          .playbackPositionLabel(
            const Duration(seconds: 5),
            const Duration(seconds: 65),
          ),
      '۰:۰۵ از ۱:۰۵',
    );
    expect(
      [
        const Duration(minutes: 59, seconds: 59),
        const Duration(hours: 1, minutes: 5, seconds: 30),
      ].map(
        RawWidgetsLocalizations.forLocale(const Locale('en'))
            .formatPlaybackTime,
      ),
      ['59:59', '1:05:30'],
    );
  });

  testWidgets('the parts say them', (tester) async {
    final handle = tester.ensureSemantics();
    const de = Locale('de');
    await tester.pumpWidget(
      _in(
        de,
        RawWorkMark(
          state: RawWorkState.needsYou,
          builder: (context, details) => const SizedBox.square(dimension: 20),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Wartet auf Sie'), findsOne);

    Widget sound({double? level}) => level == null
        ? RawSoundBars(
            levels: const [.2, .7],
            position: const Duration(seconds: 4),
            duration: const Duration(seconds: 20),
            onSeek: (_) {},
            builder: (context, details) => const SizedBox.expand(),
          )
        : RawSoundBars.recording(
            level: level,
            builder: (context, details) => const SizedBox.expand(),
          );
    await tester.pumpWidget(_in(de, sound()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sprachnachricht')),
      isSemantics(value: '0:04 von 0:20', isSlider: true),
    );
    await tester.pumpWidget(_in(de, sound(level: .5)));
    expect(find.bySemanticsLabel('Aufnahme läuft'), findsOne);

    late RawCodeBlockDetails code;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      _in(
        de,
        RawCodeBlock(
          lines: const [
            RawCodeLine('one', change: RawLineChange.added),
            RawCodeLine('two', change: RawLineChange.removed),
          ],
          textStyle: const TextStyle(fontSize: 10),
          builder: (context, details, child) {
            code = details;
            return child;
          },
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('^Hinzugefügt\none')), findsOne);
    expect(find.bySemanticsLabel(RegExp('^Entfernt\ntwo')), findsOne);
    code.copy();
    await tester.pump();
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement('Kopiert'),
    ]);
    await tester.pump(const Duration(seconds: 2));
    handle.dispose();
  });
}
