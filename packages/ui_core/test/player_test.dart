// RawPlayerControls: what people press, tap and type, when the controls go and
// come back, the line, and the picture over the whole window.
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/browser_full_screen.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _english = RawPlayerTrack('en', label: 'English');
const _german = RawPlayerTrack('de', label: 'Deutsch');
const _chapters = [
  RawPlayerChapter(Duration.zero, label: 'Hello'),
  RawPlayerChapter(Duration(seconds: 60), label: 'Budget'),
  RawPlayerChapter(Duration(seconds: 120), label: 'Dates'),
];

Duration _s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

late RawPlayerDetails _details;
RawPlayerLineDetails? _bubble;
int _built = 0;
final _menu = MenuController();

Widget _button(String name, VoidCallback? onPressed, [FocusNode? node]) =>
    onPressed == null
    ? const SizedBox.shrink()
    : RawButton(
        onPressed: onPressed,
        focusNode: node,
        semanticLabel: name,
        builder: (context, states, _) =>
            SizedBox(width: 60, height: 30, child: Text(name)),
      );

Widget _controls(BuildContext context, RawPlayerDetails details) {
  _details = details;
  _built++;
  return Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(details.showsControls ? 'shown' : 'gone'),
      Row(
        children: [
          _button(
            details.playback.isPlaying ? 'Pause' : 'Play',
            details.playOrPause,
            details.playFocusNode,
          ),
          _button('Mute', details.toggleMute),
          RawPopover(
            controller: _menu,
            anchorBuilder: (context, anchor) => _button('More', anchor.toggle),
            overlayBuilder: (context, info) => SizedBox(
              width: 120,
              height: 60,
              child: _button('Deutsch', () {
                details.setSubtitle?.call('de');
                info.close();
              }),
            ),
          ),
        ],
      ),
      if (!details.playback.isLive)
        RawPlayerLine(
          details: details,
          thumbSize: const Size(20, 20),
          trackBuilder: (context, line) => const SizedBox.expand(),
          bubbleBuilder: (context, line) {
            _bubble = line;
            return const SizedBox(
              key: ValueKey('bubble'),
              width: 60,
              height: 20,
            );
          },
        ),
    ],
  );
}

// Counts how often the picture is built.
class _Picture extends StatefulWidget {
  const _Picture();

  @override
  State<_Picture> createState() => _PictureState();
}

int _pictures = 0;
int _states = 0;

class _PictureState extends State<_Picture> {
  @override
  void initState() {
    super.initState();
    _states++;
  }

  @override
  Widget build(BuildContext context) {
    _pictures++;
    return const AspectRatio(aspectRatio: 16 / 9);
  }
}

// An app with a player that does what it is told, and writes it down.
class _App extends StatefulWidget {
  const _App({
    super.key,
    this.picture = const _Picture(),
    this.follows = true,
    this.canSeek = true,
    this.canFill = true,
    this.canVolume = true,
    this.hidesAfter = const Duration(seconds: 3),
    this.semanticLabel,
  });

  final Widget? picture;
  final bool follows, canSeek, canFill, canVolume;
  final Duration? hidesAfter;
  final String? semanticLabel;

  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> {
  RawPlayback playback = RawPlayback(
    position: _s(30),
    duration: _s(180),
    isPlaying: true,
  );
  String? subtitle;
  bool hasError = false;
  final List<String> calls = [];

  void put(RawPlayback to) => setState(() => playback = to);

  void fail() => setState(() => hasError = true);

  void go({
    num? at,
    bool? isPlaying,
    bool? isWaiting,
    double? speed,
    double? volume,
    num? loaded,
  }) => put(
    RawPlayback(
      position: at == null ? playback.position : _s(at),
      duration: playback.duration ?? _s(180),
      loaded: loaded == null ? playback.loaded : _s(loaded),
      isPlaying: isPlaying ?? playback.isPlaying,
      isWaiting: isWaiting ?? playback.isWaiting,
      speed: speed ?? playback.speed,
      volume: volume ?? playback.volume,
    ),
  );

  @override
  Widget build(BuildContext context) => RawPlayerControls(
    playback: playback,
    onPlay: () {
      calls.add('play');
      go(isPlaying: true);
    },
    onPause: () {
      calls.add('pause');
      go(isPlaying: false);
    },
    onSeek: widget.canSeek
        ? (to) {
            calls.add('seek ${to.inMilliseconds / 1000}');
            if (widget.follows) go(at: to.inMilliseconds / 1000);
          }
        : null,
    onSpeedChanged: (speed) {
      calls.add('speed $speed');
      go(speed: speed);
    },
    onVolumeChanged: widget.canVolume
        ? (volume) {
            calls.add('volume $volume');
            go(volume: volume);
          }
        : null,
    onFullScreenChanged: widget.canFill ? (on) => calls.add('full $on') : null,
    onSubtitleChanged: (id) {
      calls.add('subtitle $id');
      setState(() => subtitle = id);
    },
    subtitle: subtitle,
    subtitles: const [_english, _german],
    chapters: _chapters,
    hidesAfter: widget.hidesAfter,
    hasError: hasError,
    semanticLabel: widget.semanticLabel,
    controlsBuilder: _controls,
    child: widget.picture,
  );
}

final _app = GlobalKey<_AppState>();
_AppState get _player => _app.currentState!;

// The calls since the last time.
List<String> _calls() {
  final calls = [..._player.calls];
  _player.calls.clear();
  return calls;
}

Widget _page({
  Widget? app,
  Widget? above,
  TextDirection textDirection = TextDirection.ltr,
  bool accessibleNavigation = false,
}) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?above,
        SizedBox(width: 480, child: app ?? _App(key: _app)),
      ],
    ),
  ),
  textDirection: textDirection,
  accessibleNavigation: accessibleNavigation,
);

Future<void> _key(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  String? character,
}) async {
  await tester.sendKeyEvent(key, character: character);
  await tester.pump();
}

Future<TestGesture> _mouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  addTearDown(mouse.removePointer);
  await tester.pump();
  await tester.pump();
  return mouse;
}

// Focuses the player as a click on its picture does.
Future<void> _focus(WidgetTester tester) async {
  Focus.of(tester.element(find.text(_details.showsControls ? 'shown' : 'gone')))
      .ancestors
      .firstWhere((node) => node.debugLabel == 'RawPlayerControls')
      .requestFocus();
  await tester.pump();
}

String? get _focused => FocusManager.instance.primaryFocus?.debugLabel;

void main() {
  setUp(() {
    _bubble = null;
    _built = _pictures = _states = 0;
  });

  group('RawPlayback', () {
    test('is equal to another with the same values', () {
      RawPlayback at(num seconds) => RawPlayback(
        position: _s(seconds),
        duration: _s(60),
        loaded: _s(30),
        isPlaying: true,
      );
      expect(at(5), at(5));
      expect(at(5).hashCode, at(5).hashCode);
      expect(at(5), isNot(at(6)));
      expect(
        const RawPlayback.live(isPlaying: true),
        const RawPlayback.live(isPlaying: true),
      );
    });

    test('is at its end once it has stopped there', () {
      bool ended(num at, {bool isPlaying = false, num of = 60}) => RawPlayback(
        position: _s(at),
        duration: _s(of),
        isPlaying: isPlaying,
      ).isAtEnd;
      expect(ended(60), isTrue);
      expect(ended(59.9), isTrue);
      expect(ended(59), isFalse);
      expect(ended(60, isPlaying: true), isFalse);
      expect(ended(0, of: 0), isFalse);
      expect(const RawPlayback.live(isPlaying: false).isAtEnd, isFalse);
    });
  });

  testWidgets('the position moves without building picture and controls', (
    tester,
  ) async {
    await tester.pumpWidget(_page());
    _built = _pictures = 0;
    for (var i = 0; i < 50; i++) {
      _player.go(at: 30 + i / 50, loaded: 60 + i);
      await tester.pump();
    }
    expect((_pictures, _built), (0, 0));
    expect(_details.position.value, _s(30.98));

    // Another chapter is news.
    _player.go(at: 61);
    await tester.pump();
    expect((_pictures, _built), (0, 1));
    expect(_details.chapter!.label, 'Budget');
  });

  group('the controls', () {
    testWidgets('go after three seconds and come with a tap', (tester) async {
      await tester.pumpWidget(_page());
      expect(find.text('shown'), findsOne);
      await tester.pump(const Duration(milliseconds: 2900));
      expect(find.text('shown'), findsOne);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('gone'), findsOne);

      // Nothing waits for a second tap.
      await tester.tapAt(const Offset(240, 80));
      await tester.pump();
      expect(find.text('shown'), findsOne);
      await tester.pump(const Duration(seconds: 1));
      await tester.tapAt(const Offset(240, 80));
      await tester.pump();
      expect(find.text('gone'), findsOne);
      expect(_calls(), isEmpty);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('can\'t be pressed or read while they are gone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_page());
      expect(find.semantics.byLabel('Mute'), findsOne);
      await tester.pump(const Duration(seconds: 4));
      expect(find.semantics.byLabel('Mute'), findsNothing);
      expect(find.semantics.byLabel('Video'), findsOne);
      await tester.tap(find.text('Mute'), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(_calls(), isEmpty);
      handle.dispose();
    });

    testWidgets('stay while it is paused, has failed, or never hides', (
      tester,
    ) async {
      await tester.pumpWidget(_page());
      _player.go(isPlaying: false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);
      _player.go(isPlaying: true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('gone'), findsOne);
      _player.fail();
      await tester.pump();
      expect(find.text('shown'), findsOne);

      await tester.pumpWidget(_page(app: const _App(hidesAfter: null)));
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);
      await tester.pumpWidget(_page(app: const _App(picture: null)));
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);
      await tester.pumpWidget(
        _page(app: const _App(), accessibleNavigation: true),
      );
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);
    });

    testWidgets('come with the mouse, and go as it leaves', (tester) async {
      await tester.pumpWidget(_page());
      await tester.pump(const Duration(seconds: 4));
      final mouse = await _mouse(tester, const Offset(600, 500));
      expect(find.text('gone'), findsOne);
      await mouse.moveTo(const Offset(240, 80));
      await tester.pump();
      expect(find.text('shown'), findsOne);
      expect(_details.hasMouse, isTrue);
      await mouse.moveTo(const Offset(600, 500));
      await tester.pump();
      expect(find.text('gone'), findsOne);

      await mouse.moveTo(const Offset(240, 80));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('gone'), findsOne);
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.none,
      );
      // A mouse that rests on a button.
      await mouse.moveTo(tester.getCenter(find.text('Mute')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);
    });

    testWidgets(
      'are those of a mouse on a computer, until a finger touches it',
      (tester) async {
        await tester.pumpWidget(_page());
        expect(_details.hasMouse, isTrue);
        await tester.tapAt(const Offset(240, 80));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
        expect(_details.hasMouse, isFalse);
        await _mouse(tester, const Offset(600, 500));
        await tester.pump();
        await tester.pump();
        expect(_details.hasMouse, isTrue);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets('a finger that lifts in a browser doesn\'t bring them', (
      tester,
    ) async {
      await tester.pumpWidget(_page());
      await tester.pump(const Duration(seconds: 1));
      await tester.tapAt(const Offset(240, 80));
      await fingerLifts(tester, const Offset(240, 80));
      expect(find.text('gone'), findsOne);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('stay while a menu of theirs is open', (tester) async {
      await tester.pumpWidget(_page());
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);
      // Its keys are its own.
      await _key(tester, LogicalKeyboardKey.keyM);
      expect(_calls(), isEmpty);
      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();
      expect(_calls(), ['subtitle de']);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('gone'), findsOne);
    });

    testWidgets('stay while the keyboard is on one, and come with Tab', (
      tester,
    ) async {
      await tester.pumpWidget(_page(above: _button('Before', () {})));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused, 'RawPlayerControls play');
      await tester.pump(const Duration(seconds: 9));
      expect(find.text('shown'), findsOne);

      // From elsewhere, while they are gone.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _key(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('gone'), findsOne);
      await _key(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.text('shown'), findsOne);
      expect(_focused, 'RawPlayerControls play');
    });

    testWidgets('leave the focus to the player as they go', (tester) async {
      await tester.pumpWidget(_page());
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_focused, 'RawPlayerControls play');
      await tester.tapAt(const Offset(240, 80));
      await tester.pump();
      expect(find.text('gone'), findsOne);
      expect(_focused, 'RawPlayerControls');
      await _key(tester, LogicalKeyboardKey.keyK);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_calls(), ['pause', 'play']);

      // Pressed by a finger, a button doesn't hold them.
      await tester.tap(find.text('Mute'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('gone'), findsOne);
      _calls();
      await _focus(tester);
      expect(_focused, 'RawPlayerControls');
      await _key(tester, LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.text('shown'), findsOne);
      expect(_focused, 'RawPlayerControls play');
    });
  });

  group('a finger', () {
    testWidgets('goes back and on with two taps at a side', (tester) async {
      await tester.pumpWidget(_page());
      await tester.pump(const Duration(seconds: 4));
      await tester.tapAt(const Offset(440, 80));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('shown'), findsOne);
      await tester.tapAt(const Offset(440, 80));
      await tester.pump();
      // As they were before the first tap.
      expect(find.text('gone'), findsOne);
      expect(_calls(), ['seek 40.0']);
      expect(_details.notice!.kind, RawPlayerNoticeKind.forward);
      expect(_details.notice!.label, '10 seconds');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tapAt(const Offset(440, 80));
      await tester.pump();
      expect(_calls(), ['seek 50.0']);
      expect(_details.notice!.label, '20 seconds');

      await tester.tapAt(const Offset(40, 80));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(const Offset(40, 80));
      await tester.pump();
      expect(_calls(), ['seek 40.0']);
      expect(_details.notice!.kind, RawPlayerNoticeKind.back);
      expect(_details.notice!.label, '10 seconds');
      await tester.pump(const Duration(seconds: 1));
      expect(_details.notice, isNull);
    });

    testWidgets('two taps in the middle show and hide', (tester) async {
      await tester.pumpWidget(_page());
      for (final word in ['gone', 'shown']) {
        await tester.tapAt(const Offset(240, 80));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text(word), findsOne);
      }
      expect(_calls(), isEmpty);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('a mouse', () {
    Future<void> click(WidgetTester tester) async {
      await tester.tapAt(const Offset(240, 80), kind: PointerDeviceKind.mouse);
      await tester.pump();
    }

    testWidgets('plays and pauses, and twice fills the window', (tester) async {
      await tester.pumpWidget(_page());
      await click(tester);
      await tester.pump(kDoubleTapTimeout);
      expect(_calls(), ['pause']);
      // Without a pause between the two clicks.
      await click(tester);
      await tester.pump(const Duration(milliseconds: 150));
      await click(tester);
      await tester.pump(kDoubleTapTimeout);
      expect(_calls(), ['full true']);
    });

    testWidgets('plays at once where nothing fills the window', (tester) async {
      await tester.pumpWidget(_page(app: _App(key: _app, canFill: false)));
      await click(tester);
      expect(_calls(), ['pause']);
      await click(tester);
      expect(_calls(), ['play']);
    });
  });

  group('the keys', () {
    testWidgets('do what people know from a browser', (tester) async {
      await tester.pumpWidget(_page());
      await _focus(tester);
      Future<List<String>> press(
        LogicalKeyboardKey key, [
        String? character,
      ]) async {
        await _key(tester, key, character: character);
        return _calls();
      }

      expect(await press(LogicalKeyboardKey.space), ['pause']);
      expect(_details.notice!.label, 'Pause');
      expect(await press(LogicalKeyboardKey.keyK), ['play']);
      expect(await press(LogicalKeyboardKey.arrowRight), ['seek 35.0']);
      expect(await press(LogicalKeyboardKey.arrowRight), ['seek 40.0']);
      expect(_details.notice!.label, '10 seconds');
      expect(await press(LogicalKeyboardKey.arrowLeft), ['seek 35.0']);
      expect(_details.notice!.label, '5 seconds');
      expect(await press(LogicalKeyboardKey.keyL), ['seek 45.0']);
      expect(await press(LogicalKeyboardKey.keyJ), ['seek 35.0']);
      expect(await press(LogicalKeyboardKey.arrowDown), ['volume 0.95']);
      expect(_details.notice!.label, '95%');
      expect(await press(LogicalKeyboardKey.keyM), ['volume 0.0']);
      expect(_details.notice!.label, 'Muted');
      expect(await press(LogicalKeyboardKey.keyM), ['volume 0.95']);
      expect(await press(LogicalKeyboardKey.keyC), ['subtitle en']);
      expect(_details.notice!.label, 'English');
      expect(await press(LogicalKeyboardKey.keyC), ['subtitle null']);
      expect(_details.notice!.label, 'Subtitles: Off');
      expect(await press(LogicalKeyboardKey.period, '>'), ['speed 1.25']);
      expect(_details.notice!.label, '1.25×');
      expect(await press(LogicalKeyboardKey.comma, '<'), ['speed 1.0']);
      expect(await press(LogicalKeyboardKey.digit5, '5'), ['seek 90.0']);
      expect(_details.notice!.label, '1:30');
      expect(await press(LogicalKeyboardKey.home), ['seek 0.0']);
      expect(await press(LogicalKeyboardKey.end), ['seek 180.0']);
      expect(await press(LogicalKeyboardKey.mediaPause), ['pause']);
      expect(await press(LogicalKeyboardKey.mediaPause), isEmpty);
      expect(await press(LogicalKeyboardKey.keyF), ['full true']);
      expect(await press(LogicalKeyboardKey.escape), ['full false']);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('play again from the start at the end', (tester) async {
      await tester.pumpWidget(_page());
      await _focus(tester);
      _player.go(at: 180, isPlaying: false);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.space);
      expect(_calls(), ['seek 0.0', 'play']);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('go from chapter to chapter with Control', (tester) async {
      await tester.pumpWidget(_page());
      await _focus(tester);
      Future<void> step(LogicalKeyboardKey key) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await _key(tester, key);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }

      await step(LogicalKeyboardKey.arrowRight);
      expect(_calls(), ['seek 60.0']);
      expect(_details.notice!.label, 'Budget');
      // Near its start back is the one before.
      await step(LogicalKeyboardKey.arrowLeft);
      expect(_calls(), ['seek 0.0']);
      _player.go(at: 100);
      await tester.pump();
      await step(LogicalKeyboardKey.arrowLeft);
      expect(_calls(), ['seek 60.0']);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('a button keeps the space bar', (tester) async {
      await tester.pumpWidget(_page());
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.space);
      expect(_calls(), ['volume 0.0']);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_calls(), ['pause']);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('without a callback a key is the page\'s', (tester) async {
      final page = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _page(
          app: Focus(
            canRequestFocus: false,
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) page.add(event.logicalKey);
              return KeyEventResult.handled;
            },
            child: _App(
              key: _app,
              canSeek: false,
              canVolume: false,
              canFill: false,
            ),
          ),
        ),
      );
      await _focus(tester);
      const keys = [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.keyM,
        LogicalKeyboardKey.keyF,
        LogicalKeyboardKey.keyJ,
        LogicalKeyboardKey.escape,
        LogicalKeyboardKey.keyX,
      ];
      for (final key in keys) {
        await _key(tester, key);
      }
      expect(page, keys);
      // A shortcut of the browser.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _key(tester, LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(page.last, LogicalKeyboardKey.keyK);
      expect(_calls(), isEmpty);
    });

    testWidgets('work after a click on a button, but not while writing', (
      tester,
    ) async {
      final text = TextEditingController(), node = FocusNode();
      addTearDown(text.dispose);
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _page(
          above: plainField(controller: text, focusNode: node),
        ),
      );
      await _mouse(tester, const Offset(1, 1));
      await tester.tap(find.text('Mute'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_calls(), ['volume 0.0']);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_calls(), ['pause']);

      node.requestFocus();
      await tester.pump();
      await tester.tap(find.text('Mute'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_calls(), ['volume 1.0']);
      expect(node.hasFocus, isTrue);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('work after a click on a button of a sound', (tester) async {
      await tester.pumpWidget(_page(app: _App(key: _app, picture: null)));
      await _mouse(tester, const Offset(1, 1));
      await tester.tap(find.text('Mute'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_calls(), ['volume 0.0']);
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(_calls(), ['pause']);
    });

    testWidgets('a field on the page gets its letters', (tester) async {
      final text = TextEditingController(), node = FocusNode();
      addTearDown(text.dispose);
      addTearDown(node.dispose);
      await tester.pumpWidget(
        _page(
          above: plainField(controller: text, focusNode: node),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.keyK);
      await _key(tester, LogicalKeyboardKey.space);
      expect(_calls(), isEmpty);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('a field among the controls gets its letters', (tester) async {
      final text = TextEditingController(), node = FocusNode();
      addTearDown(text.dispose);
      addTearDown(node.dispose);
      final calls = <String>[];
      await tester.pumpWidget(
        _page(
          app: RawPlayerControls(
            playback: const RawPlayback.live(isPlaying: true),
            onPlay: () => calls.add('play'),
            onPause: () => calls.add('pause'),
            controlsBuilder: (context, details) =>
                plainField(controller: text, focusNode: node),
            child: const _Picture(),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.keyK);
      expect(calls, isEmpty);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a field in a menu of the controls gets its letters', (
      tester,
    ) async {
      final text = TextEditingController(), node = FocusNode();
      addTearDown(text.dispose);
      addTearDown(node.dispose);
      final calls = <String>[];
      await tester.pumpWidget(
        _page(
          app: RawPlayerControls(
            playback: RawPlayback(
              position: Duration.zero,
              duration: _s(60),
              isPlaying: true,
            ),
            onPlay: () => calls.add('play'),
            onPause: () => calls.add('pause'),
            controlsBuilder: (context, details) => RawPopover(
              anchorBuilder: (context, anchor) =>
                  _button('Comment', anchor.toggle),
              overlayBuilder: (context, info) =>
                  plainField(controller: text, focusNode: node),
            ),
            child: const _Picture(),
          ),
        ),
      );
      await tester.tap(find.text('Comment'));
      await tester.pumpAndSettle();
      node.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.keyK);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(calls, isEmpty);
    });
  });

  group('the position', () {
    testWidgets('stays where people went until the player is there', (
      tester,
    ) async {
      await tester.pumpWidget(_page(app: _App(key: _app, follows: false)));
      _details.seek!(_s(90));
      await tester.pump();
      expect(_details.position.value, _s(90));
      // The player goes on at the old place for a moment.
      _player.go(at: 30.5);
      await tester.pump();
      expect(_details.position.value, _s(90));
      _player.go(at: 89.8);
      await tester.pump();
      expect(_details.position.value, _s(89.8));

      // One that never goes there.
      _details.seek!(_s(150));
      await tester.pump(const Duration(milliseconds: 2100));
      expect(_details.position.value, _s(89.8));
    });

    testWidgets('a drag along the line goes there once', (tester) async {
      await tester.pumpWidget(_page());
      final line = tester.getRect(find.byType(RawPlayerLine));
      final finger = await tester.startGesture(
        line.centerLeft + const Offset(10, 0),
      );
      await finger.moveBy(const Offset(60, 0));
      await finger.moveTo(line.centerLeft + const Offset(240, 0));
      await tester.pump();
      expect(_details.position.value, _s(90));
      expect(_bubble!.pointed, _s(90));
      expect(_bubble!.chapter!.label, 'Budget');
      expect(_calls(), isEmpty);
      // It plays on meanwhile, and they stay.
      _player.go(at: 34);
      await tester.pump(const Duration(seconds: 5));
      expect(_details.position.value, _s(90));
      expect(find.text('shown'), findsOne);
      await finger.up();
      await tester.pump();
      expect(_calls(), ['seek 90.0']);
      expect(find.byKey(const ValueKey('bubble')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('Escape takes a drag back', (tester) async {
      await tester.pumpWidget(_page());
      final line = tester.getRect(find.byType(RawPlayerLine));
      final finger = await tester.startGesture(line.center);
      await finger.moveBy(const Offset(60, 0));
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_details.position.value, _s(30));
      await finger.up();
      await tester.pump();
      expect(_calls(), isEmpty);
    });

    testWidgets('the time over the line stays between its ends', (
      tester,
    ) async {
      await tester.pumpWidget(_page(textDirection: TextDirection.rtl));
      final line = tester.getRect(find.byType(RawPlayerLine));
      final mouse = await _mouse(tester, line.centerLeft + const Offset(2, 0));
      Rect bubble() => tester.getRect(find.byKey(const ValueKey('bubble')));
      expect(bubble().left, line.left);
      expect(bubble().bottom, line.top);
      // From left to right in every language.
      expect(_bubble!.pointed, Duration.zero);
      await mouse.moveTo(line.center);
      await tester.pump();
      expect(bubble().center.dx, line.center.dx);
      expect(_bubble!.pointed, _s(90));
      expect(_bubble!.chapterFractions, [1 / 3, 2 / 3]);
      await mouse.moveTo(line.centerRight - const Offset(2, 0));
      await tester.pump();
      expect(bubble().right, line.right);
      await mouse.moveTo(const Offset(600, 500));
      await tester.pump();
      expect(find.byKey(const ValueKey('bubble')), findsNothing);
    });
  });

  group('the whole window', () {
    testWidgets('holds the same picture, and gives it back', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _page(above: const Text('Article', key: ValueKey('article'))),
      );
      final place = tester.getRect(find.byType(_Picture));
      _details.toggleFullScreen!();
      await tester.pump();
      await tester.pump();
      expect(_calls(), ['full true']);
      expect(_details.isFullScreen, isTrue);
      expect(tester.getSize(find.byType(_Picture)), const Size(800, 450));
      expect(_states, 1);
      expect(find.semantics.byLabel('Article'), findsNothing);
      expect(find.semantics.byLabel('Mute'), findsOne);
      // The page didn't move.
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('article'))),
        Offset.zero,
      );

      // A menu opens over it.
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deutsch'));
      await tester.pumpAndSettle();
      expect(_calls(), ['subtitle de']);

      // Back leaves the whole window, and not the page.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pump();
      await tester.pump();
      expect(_calls(), ['full false']);
      expect(tester.getRect(find.byType(_Picture)), place);
      expect(_states, 1);
      expect(find.semantics.byLabel('Article'), findsOne);
      await tester.pump(const Duration(seconds: 4));
      handle.dispose();
    });

    testWidgets('gives it back as the browser leaves its own', (tester) async {
      final hear = BrowserFullScreen.hear;
      addTearDown(() => BrowserFullScreen.hear = hear);
      VoidCallback? leave;
      BrowserFullScreen.hear = (onLeft) {
        leave = onLeft;
        return () => leave = null;
      };
      await tester.pumpWidget(_page());
      _details.toggleFullScreen!();
      await tester.pump();
      leave!();
      await tester.pump();
      expect(_calls(), ['full true', 'full false']);
      expect(leave, isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('goes with the player', (tester) async {
      await tester.pumpWidget(_page());
      _details.toggleFullScreen!();
      await tester.pump();
      await tester.pumpWidget(_page(app: const SizedBox()));
      expect(find.byType(_Picture), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a ring turns only after it has waited a while', (tester) async {
    await tester.pumpWidget(_page());
    _player.go(isWaiting: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_details.isWaiting, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_details.isWaiting, isTrue);
    _player.go(isWaiting: false);
    await tester.pump();
    expect(_details.isWaiting, isFalse);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('something live has no line and no times', (tester) async {
    await tester.pumpWidget(_page());
    _player.put(const RawPlayback.live(isPlaying: true));
    await tester.pump();
    expect(find.byType(RawPlayerLine), findsNothing);
    expect(_details.seek, isNull);
    expect(_details.skipBack, isNull);
    expect(_details.setSpeed, isNull);
    await _focus(tester);
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.keyM);
    expect(_calls(), ['volume 0.0']);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the time that is left is remembered', (tester) async {
    await tester.pumpWidget(_page());
    _details.toggleTimeLeft();
    await tester.pump();
    expect(_details.showsTimeLeft, isTrue);
  });

  group('a screen reader', () {
    testWidgets('hears what plays', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_page());
      expect(find.semantics.byLabel('Video'), findsOne);
      await tester.pumpWidget(
        _page(app: const _App(semanticLabel: 'The harbour')),
      );
      expect(find.semantics.byLabel('The harbour'), findsOne);
      await tester.pumpWidget(_page(app: const _App(picture: null)));
      expect(find.semantics.byLabel('Audio'), findsOne);
      await tester.pump(const Duration(seconds: 4));
      handle.dispose();
    });

    testWidgets('hears the position as it comes to the line, not each second', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_page(accessibleNavigation: true));
      SemanticsNode node() => tester.getSemantics(
        find
            .descendant(
              of: find.byType(RawPlayerLine),
              matching: find.byType(MergeSemantics),
            )
            .first,
      );
      SemanticsData line() => node().getSemanticsData();
      expect(line().label, 'Position');
      expect(line().value, '0:30 of 3:00');
      _player.go(at: 31);
      await tester.pump();
      expect(line().value, '0:31 of 3:00');

      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.didGainAccessibilityFocus,
          viewId: tester.view.viewId,
          nodeId: node().id,
        ),
      );
      _player.go(at: 40);
      await tester.pump();
      expect(line().value, '0:31 of 3:00');
      expect(line().increasedValue, '0:36 of 3:00');
      tester.semantics.increase(find.semantics.byLabel('Position'));
      await tester.pump();
      expect(_calls(), ['seek 45.0']);
      expect(line().value, '0:45 of 3:00');
      _player.go(at: 46);
      await tester.pump();
      expect(line().value, '0:45 of 3:00');
      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.didLoseAccessibilityFocus,
          viewId: tester.view.viewId,
          nodeId: node().id,
        ),
      );
      _player.go(at: 47);
      await tester.pump();
      expect(line().value, '0:47 of 3:00');
      expect(line().flagsCollection.isEnabled, Tristate.isTrue);
      await tester.pump(const Duration(seconds: 3));
      handle.dispose();
    });
  });
}
