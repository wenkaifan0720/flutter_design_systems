// MinimalVideoControls and MinimalAudioControls: what they show in which room,
// that each of it does what it says, and what stays readable over the picture.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart'
    show RawPlayerLine, RawWidgetsLocalizations;

Duration _s(int seconds) => Duration(seconds: seconds);

const _chapters = [
  RawPlayerChapter(Duration.zero, label: 'Hello'),
  RawPlayerChapter(Duration(seconds: 60), label: 'Budget'),
  RawPlayerChapter(Duration(seconds: 120), label: 'Dates'),
];
const _tracks = [
  RawPlayerTrack('en', label: 'English'),
  RawPlayerTrack('de', label: 'Deutsch'),
];

int _pictures = 0;

class _Picture extends StatelessWidget {
  const _Picture();

  @override
  Widget build(BuildContext context) {
    _pictures++;
    return const AspectRatio(aspectRatio: 16 / 9);
  }
}

// A player that does what it is told, and writes it down.
class _Player extends StatefulWidget {
  const _Player({
    super.key,
    this.isSound = false,
    this.hasSongs = false,
    this.isLive = false,
    this.caption,
  });

  final bool isSound, hasSongs, isLive;
  final String? caption;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  late RawPlayback playback = widget.isLive
      ? const RawPlayback.live(isPlaying: true)
      : RawPlayback(position: _s(30), duration: _s(180), isPlaying: false);
  String? subtitle, error;
  final List<String> said = [];

  void put({
    Duration? position,
    bool? isPlaying,
    bool isWaiting = false,
    double? speed,
    double? volume,
  }) => setState(
    () => playback = widget.isLive
        ? RawPlayback.live(
            isPlaying: isPlaying ?? playback.isPlaying,
            volume: volume ?? playback.volume,
          )
        : RawPlayback(
            position: position ?? playback.position,
            duration: playback.duration!,
            isPlaying: isPlaying ?? playback.isPlaying,
            isWaiting: isWaiting,
            speed: speed ?? playback.speed,
            volume: volume ?? playback.volume,
          ),
  );

  void fail(String? text) => setState(() => error = text);

  @override
  Widget build(BuildContext context) => widget.isSound
      ? MinimalAudioControls(
          playback: playback,
          onPlay: () => put(isPlaying: true),
          onPause: () => put(isPlaying: false),
          onSeek: (to) => put(position: to),
          onSpeedChanged: (to) => put(speed: to),
          onVolumeChanged: widget.hasSongs ? (to) => put(volume: to) : null,
          onPrevious: widget.hasSongs ? () => said.add('previous') : null,
          onNext: widget.hasSongs ? () => said.add('next') : null,
        )
      : MinimalVideoControls(
          playback: playback,
          onPlay: () => put(isPlaying: true),
          onPause: () => put(isPlaying: false),
          onSeek: (to) => put(position: to),
          onSpeedChanged: (to) => put(speed: to),
          onVolumeChanged: (to) => put(volume: to),
          onFullScreenChanged: (fills) => said.add(fills ? 'fills' : 'back'),
          onSubtitleChanged: (to) => setState(() => subtitle = to),
          subtitle: subtitle,
          subtitles: _tracks,
          caption: widget.caption,
          chapters: widget.isLive ? const [] : _chapters,
          errorText: error,
          onRetry: () => said.add('again'),
          child: const _Picture(),
        );
}

final _player = GlobalKey<_PlayerState>();
_PlayerState get _now => _player.currentState!;
TestGesture? _mouse;

Future<void> _show(
  WidgetTester tester, {
  double width = 720,
  double scale = 1,
  bool hasMouse = true,
  bool isSound = false,
  bool hasSongs = false,
  bool isLive = false,
  bool reduceMotion = false,
  MinimalThemeData? only,
  String? caption,
  Locale? locale,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 700);
  addTearDown(tester.view.reset);
  if (hasMouse && _mouse == null) {
    final mouse = _mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: const Offset(2, 690));
    addTearDown(() async {
      _mouse = null;
      await mouse.removePointer();
    });
  }
  if (!hasMouse && _mouse != null) {
    await _mouse!.removePointer();
    _mouse = null;
  }
  await tester.pumpWidget(
    MinimalApp(
      key: UniqueKey(),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: RawWidgetsLocalizations.delegates,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduceMotion,
        ),
        child: only == null ? app! : MinimalTheme(data: only, child: app!),
      ),
      home: MinimalScaffold(
        scroll: false,
        fullBleed: true,
        body: Align(
          alignment: Alignment.topCenter,
          child: _Player(
            key: _player,
            isSound: isSound,
            hasSongs: hasSongs,
            isLive: isLive,
            caption: caption,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _named(String label) => find.bySemanticsLabel(label);

Future<void> _press(WidgetTester tester, Finder what) async {
  await tester.tap(
    what,
    kind: _mouse == null ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

// The opacity something is painted with.
double _opacityOf(WidgetTester tester, Finder what) => tester
    .widgetList<FadeTransition>(
      find.ancestor(of: what, matching: find.byType(FadeTransition)),
    )
    .fold(1, (all, fade) => all * fade.opacity.value);

void main() {
  testWidgets('with a mouse everything is in one row', (tester) async {
    await _show(tester);
    final middles = [
      for (final name in [
        'Play',
        'Skip back, 10 seconds',
        'Skip forward, 10 seconds',
        'Subtitles',
        'Speed, 1×',
        'Chapters',
        'Mute',
        'Full screen',
      ])
        tester.getCenter(_named(name).first),
    ];
    for (var i = 1; i < middles.length; i++) {
      expect(middles[i].dy, moreOrLessEquals(middles.first.dy, epsilon: .5));
      expect(middles[i].dx, greaterThan(middles[i - 1].dx));
    }
    expect(find.byType(MinimalSlider), findsOne);
    expect(find.text('0:30'), findsOne);
    expect(find.text('3:00'), findsOne);
  });

  testWidgets('each button asks the app', (tester) async {
    await _show(tester);
    await _press(tester, _named('Play').first);
    expect(_now.playback.isPlaying, isTrue);
    await _press(tester, _named('Pause').first);
    expect(_now.playback.isPlaying, isFalse);
    await _press(tester, _named('Skip forward, 10 seconds').first);
    expect(_now.playback.position, _s(40));
    await _press(tester, _named('Skip back, 10 seconds').first);
    expect(_now.playback.position, _s(30));
    await _press(tester, _named('Mute').first);
    expect(_now.playback.volume, 0);
    await _press(tester, _named('Unmute').first);
    expect(_now.playback.volume, 1);
    await _press(tester, _named('Full screen').first);
    expect(_now.said, ['fills']);
    await _press(tester, _named('Exit full screen').first);
    expect(_now.said, ['fills', 'back']);
  });

  testWidgets('the menus say what is chosen and choose another', (
    tester,
  ) async {
    await _show(tester);
    await _press(tester, _named('Speed, 1×').first);
    await _press(tester, find.text('1.5×').last);
    expect(_now.playback.speed, 1.5);
    expect(_named('Speed, 1.5×'), findsWidgets);

    await _press(tester, _named('Subtitles').first);
    await _press(tester, find.text('Deutsch'));
    expect(_now.subtitle, 'de');

    await _press(tester, _named('Chapters').first);
    await _press(tester, find.textContaining('Budget'));
    expect(_now.playback.position, _s(60));
  });

  testWidgets('the length becomes the time that is left', (tester) async {
    await _show(tester);
    await _press(tester, find.text('3:00'));
    expect(find.text('−2:30'), findsOne);
    _now.put(position: _s(40));
    await tester.pump();
    expect(find.text('−2:20'), findsOne);
    await _press(tester, find.text('−2:20'));
    expect(find.text('3:00'), findsOne);
  });

  testWidgets('what has no room in the row goes into one menu', (tester) async {
    await _show(tester, width: 330, scale: 1.6);
    expect(find.byType(MinimalSlider), findsNothing);
    expect(_named('Speed, 1×'), findsNothing);
    for (final name in ['Play', 'Full screen']) {
      expect(_named(name), findsWidgets, reason: name);
    }
    await _press(tester, _named('More').first);
    expect(find.text('Mute'), findsOne);
    await _press(tester, find.text('Speed · 1×'));
    await _press(tester, find.text('2×').last);
    expect(_now.playback.speed, 2);
  });

  testWidgets('for a finger the large buttons are in the middle', (
    tester,
  ) async {
    await _show(tester, width: 390, hasMouse: false);
    final picture = tester.getRect(find.byType(MinimalVideoControls));
    final play = tester.getCenter(_named('Play').first);
    expect(play.dx, moreOrLessEquals(picture.center.dx, epsilon: .5));
    expect(find.byType(MinimalSlider), findsNothing);
    await _press(tester, _named('Play').first);
    expect(_now.playback.isPlaying, isTrue);

    await _press(tester, _named('More').first);
    expect(find.text('Speed · 1×'), findsOne);
    expect(find.text('Subtitles · Off'), findsOne);
    await _press(tester, find.text('Mute').last);
    expect(_now.playback.volume, 0);
  });

  testWidgets('a menu opens over the picture that fills the window', (
    tester,
  ) async {
    await _show(tester);
    await _press(tester, _named('Full screen').first);
    expect(
      tester.getCenter(find.byType(_Picture)).dy,
      350,
      reason: 'the picture is in the middle of the window',
    );
    await _press(tester, _named('Speed, 1×').first);
    await _press(tester, find.text('1.25×').last);
    expect(_now.playback.speed, 1.25);
  });

  testWidgets('an open menu keeps the controls', (tester) async {
    await _show(tester);
    await _press(tester, _named('Play').first);
    await _press(tester, _named('Speed, 1×').first);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(_opacityOf(tester, find.byType(RawPlayerLine)), 1);
  });

  group('the controls', () {
    Future<void> waitAway(WidgetTester tester) async {
      _now.put(isPlaying: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pump();
    }

    testWidgets('fade', (tester) async {
      await _show(tester);
      await waitAway(tester);
      await tester.pump(const Duration(milliseconds: 40));
      expect(
        _opacityOf(tester, find.byType(RawPlayerLine)),
        allOf(greaterThan(0), lessThan(1)),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_opacityOf(tester, find.byType(RawPlayerLine)), 0);
    });

    testWidgets('go at once with Reduce Motion', (tester) async {
      await _show(tester, reduceMotion: true);
      await waitAway(tester);
      await tester.pump(const Duration(milliseconds: 1));
      expect(_opacityOf(tester, find.byType(RawPlayerLine)), 0);
    });
  });

  group('the subtitles', () {
    const words = 'We open at eight.';

    testWidgets('stand above the controls, and below without them', (
      tester,
    ) async {
      await _show(tester, caption: words);
      final line = tester.getRect(find.byType(RawPlayerLine));
      final above = tester.getRect(find.text(words));
      expect(above.bottom, lessThanOrEqualTo(line.top));
      _now.put(isPlaying: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3100));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      final below = tester.getRect(find.text(words));
      expect(below.top, greaterThan(above.top + 20));
      expect(_opacityOf(tester, find.text(words)), 1);
    });

    testWidgets('leave the large buttons free in a low picture', (
      tester,
    ) async {
      await _show(tester, width: 390, hasMouse: false, caption: words);
      expect(_opacityOf(tester, find.text(words)), 1);
      await _show(
        tester,
        width: 390,
        scale: 2.4,
        hasMouse: false,
        caption: words,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_opacityOf(tester, find.text(words)), 0);
      _now.put(isPlaying: true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(_opacityOf(tester, find.text(words)), 1);
    });

    testWidgets('run as their own language does', (tester) async {
      await _show(tester, caption: words, locale: const Locale('ar'));
      expect(
        tester.widget<Text>(find.text(words)).textDirection,
        TextDirection.ltr,
      );
      await _show(tester, caption: '«نفتح في الثامنة.»');
      expect(
        tester.widget<Text>(find.text('«نفتح في الثامنة.»')).textDirection,
        TextDirection.rtl,
      );
    });
  });

  testWidgets('an error is said, and can be tried again', (tester) async {
    await _show(tester);
    _now.fail('The film can’t be loaded.');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('The film can’t be loaded.'), findsOne);
    await _press(tester, find.text('Try again'));
    expect(_now.said, ['again']);
    _now.fail(null);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('The film can’t be loaded.'), findsNothing);
  });

  testWidgets('a ring turns while it waits, and it can still be paused', (
    tester,
  ) async {
    for (final hasMouse in [true, false]) {
      await _show(tester, hasMouse: hasMouse, width: hasMouse ? 720 : 390);
      _now.put(isPlaying: true, isWaiting: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(MinimalCircularProgressIndicator), findsOne);
      await tester.tap(_named('Pause').first);
      await tester.pump();
      expect(_now.playback.isPlaying, isFalse);
    }
  });

  testWidgets('something live has no line and no times', (tester) async {
    for (final isSound in [false, true]) {
      await _show(tester, isLive: true, isSound: isSound);
      expect(find.text('Live'), findsOne);
      expect(find.byType(RawPlayerLine), findsNothing);
    }
  });

  testWidgets('over a picture everything is light, whatever the theme', (
    tester,
  ) async {
    Future<void> readable() async {
      final ink = tester.widget<Text>(find.text('0:30')).style!.color!;
      expect(ink.computeLuminance(), greaterThan(.7));
      final icon = tester.widget<RichText>(
        find.descendant(of: _named('Play'), matching: find.byType(RichText)),
      );
      expect(icon.text.style!.color!.computeLuminance(), greaterThan(.7));
    }

    await _show(tester);
    await readable();
    // An app whose theme has no dark one beside it.
    await _show(tester, only: MinimalThemeData.standard());
    await readable();
    await _show(tester, only: MinimalThemeData.standard(Brightness.dark));
    await readable();
  });

  testWidgets('the picture isn\'t built as the position moves', (tester) async {
    await _show(tester);
    final built = _pictures;
    for (var i = 31; i < 60; i++) {
      _now.put(position: _s(i));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(_pictures, built);
    expect(find.text('0:59'), findsOne);
  });

  group('a sound', () {
    testWidgets('has one row where there is room, else three', (tester) async {
      await _show(tester, isSound: true, hasSongs: true);
      final line = tester.getCenter(find.byType(RawPlayerLine));
      expect(
        tester.getCenter(_named('Play').first).dy,
        moreOrLessEquals(line.dy, epsilon: .5),
      );
      await _show(tester, width: 360, isSound: true, hasSongs: true);
      final play = tester.getCenter(_named('Play').first);
      expect(
        play.dy,
        greaterThan(tester.getRect(find.byType(RawPlayerLine)).bottom),
      );
      expect(play.dx, moreOrLessEquals(180, epsilon: .5));
    });

    testWidgets('goes 15 back and 30 on, and to the next', (tester) async {
      await _show(tester, width: 360, isSound: true, hasSongs: true);
      await _press(tester, _named('Skip forward, 30 seconds').first);
      expect(_now.playback.position, _s(60));
      await _press(tester, _named('Skip back, 15 seconds').first);
      expect(_now.playback.position, _s(45));
      await _press(tester, _named('Next').first);
      await _press(tester, _named('Previous').first);
      expect(_now.said, ['next', 'previous']);
    });

    testWidgets('the times begin and end where the line does', (tester) async {
      await _show(tester, width: 360, isSound: true);
      final line = tester.getRect(find.byType(RawPlayerLine));
      expect(tester.getRect(find.text('0:30')).left, line.left);
      expect(
        tester.getRect(find.text('3:00')).right,
        moreOrLessEquals(line.right, epsilon: 1),
      );
    });
  });

  testWidgets('everything fits in each width and letter size', (tester) async {
    for (final locale in const [Locale('en'), Locale('de'), Locale('ar')]) {
      for (final isSound in [false, true]) {
        for (final hasMouse in [true, false]) {
          for (final scale in [1.0, 1.5, 2.0]) {
            for (var width = 320.0; width <= 920; width += 60) {
              await _show(
                tester,
                width: width,
                scale: scale,
                hasMouse: hasMouse,
                isSound: isSound,
                hasSongs: isSound,
                locale: locale,
                caption: 'A line of what is being said at this moment.',
              );
              expect(
                tester.takeException(),
                isNull,
                reason:
                    '$locale ${isSound ? 'sound' : 'video'} $width × $scale '
                    '${hasMouse ? 'mouse' : 'finger'}',
              );
            }
          }
        }
      }
    }
  });

  testWidgets('every control has a name and is large enough', (tester) async {
    final handle = tester.ensureSemantics();
    for (final isSound in [false, true]) {
      await _show(
        tester,
        width: 390,
        hasMouse: false,
        isSound: isSound,
        hasSongs: isSound,
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });

  testWidgets('two taps at a side say so in place of the large buttons', (
    tester,
  ) async {
    await _show(tester, width: 390, hasMouse: false);
    final at =
        tester.getTopRight(find.byType(_Picture)) + const Offset(-20, 60);
    for (var i = 0; i < 2; i++) {
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 300));
    final play = find.byWidgetPredicate(
      (widget) => widget is MinimalGlyph && widget.role == MinimalGlyphs.play,
    );
    expect(_now.playback.position, _s(40));
    expect(find.text('10 seconds'), findsOne);
    expect(_opacityOf(tester, play), 0);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('10 seconds'), findsNothing);
    expect(_opacityOf(tester, play), 1);
  });

  testWidgets('a key says what it did', (tester) async {
    await _show(tester);
    await _press(tester, _named('Play').first);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    await tester.pump();
    expect(_now.playback.volume, 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Muted'), findsOne);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Muted'), findsNothing);
  });
}
