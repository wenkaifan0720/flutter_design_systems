import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The small parts of a conversation with an assistant, each to be tried on its own.

/// A sign of these parts' own.
enum Sign { play, pause, send, stop, copy, check }

/// Draws a [Sign] in the colour and size of the icons round it, larger with the text where they are.
class SignIcon extends StatelessWidget {
  const SignIcon(this.sign, {super.key, this.size, this.color});

  final Sign sign;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context), across = size ?? theme.size ?? 20;
    return CustomPaint(
      size: Size.square(
        theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(across)
            : across,
      ),
      painter: _SignPainter(
        sign,
        color ?? theme.color ?? const Color(0xFF000000),
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color);

  final Sign sign;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        fill = Paint()..color = color,
        pen = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = .1 * s
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    RRect box(double l, double t, double r, double b, double round) =>
        RRect.fromLTRBR(l * s, t * s, r * s, b * s, Radius.circular(round * s));
    switch (sign) {
      case Sign.play:
        canvas.drawPath(
          Path()
            ..moveTo(.26 * s, .17 * s)
            ..lineTo(.84 * s, .5 * s)
            ..lineTo(.26 * s, .83 * s)
            ..close(),
          Paint()
            ..color = color
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(
          Path()
            ..moveTo(.26 * s, .17 * s)
            ..lineTo(.84 * s, .5 * s)
            ..lineTo(.26 * s, .83 * s)
            ..close(),
          pen,
        );
      case Sign.pause:
        canvas
          ..drawRRect(box(.2, .13, .42, .87, .07), fill)
          ..drawRRect(box(.58, .13, .8, .87, .07), fill);
      case Sign.send:
        canvas.drawPath(
          Path()
            ..moveTo(.5 * s, .86 * s)
            ..lineTo(.5 * s, .14 * s)
            ..moveTo(.2 * s, .44 * s)
            ..lineTo(.5 * s, .14 * s)
            ..lineTo(.8 * s, .44 * s),
          pen,
        );
      case Sign.stop:
        canvas.drawRRect(box(.18, .18, .82, .82, .12), fill);
      case Sign.copy:
        canvas
          ..drawRRect(box(.08, .3, .64, .94, .13), pen)
          ..drawPath(
            Path()
              ..moveTo(.36 * s, .08 * s)
              ..lineTo(.78 * s, .08 * s)
              ..arcToPoint(
                Offset(.92 * s, .22 * s),
                radius: Radius.circular(.14 * s),
              )
              ..lineTo(.92 * s, .72 * s),
            pen,
          );
      case Sign.check:
        canvas.drawPath(
          Path()
            ..moveTo(.12 * s, .54 * s)
            ..lineTo(.38 * s, .84 * s)
            ..lineTo(.88 * s, .16 * s),
          pen,
        );
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign || old.color != color;
}

Widget _small(String text) => DefaultGlassTextTone(
  tone: GlassTextTone.secondary,
  child: Text(text, style: const TextStyle(fontSize: 13)),
);

/// Things that turn into others where they stand.
class SwapTrial extends StatefulWidget {
  const SwapTrial({super.key});

  @override
  State<SwapTrial> createState() => _SwapTrialState();
}

class _SwapTrialState extends State<SwapTrial> {
  bool _playing = false, _copied = false, _working = false;
  Timer? _back;

  @override
  void dispose() {
    _back?.cancel();
    super.dispose();
  }

  void _copy() {
    _back?.cancel();
    _back = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
    setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      GlassButton.round(
        onPressed: () => setState(() => _playing = !_playing),
        semanticLabel: _playing ? 'Pause' : 'Play',
        icon: GlassSwap<bool>.symbol(
          value: _playing,
          builder: (context, playing) =>
              SignIcon(playing ? Sign.pause : Sign.play),
        ),
      ),
      GlassButton(
        onPressed: _copy,
        icon: GlassSwap<bool>.symbol(
          value: _copied,
          builder: (context, copied) =>
              SignIcon(copied ? Sign.check : Sign.copy, size: 18),
        ),
        child: GlassSwap<bool>(
          value: _copied,
          builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
        ),
      ),
      GlassButton(
        onPressed: () => setState(() => _working = !_working),
        tint: GlassScope.accentOf(context),
        child: GlassSwap<bool>(
          value: _working,
          builder: (context, working) => Text(working ? 'Stop' : 'Ask'),
        ),
      ),
    ],
  );
}

/// A number that rolls.
class CounterTrial extends StatefulWidget {
  const CounterTrial({super.key});

  @override
  State<CounterTrial> createState() => _CounterTrialState();
}

class _CounterTrialState extends State<CounterTrial> {
  int _steps = 1298;

  static String _write(num value) => value.toString().replaceAllMapped(
    RegExp(r'(?<=\d)(?=(\d{3})+$)'),
    (_) => ',',
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 14,
    children: [
      GlassCounter(
        value: _steps,
        format: _write,
        style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (name, by) in const [
            ('+ 1', 1),
            ('+ 240', 240),
            ('− 300', -300),
          ])
            GlassButton(
              size: GlassButtonSize.small,
              onPressed: () =>
                  setState(() => _steps = math.max(0, _steps + by)),
              child: Text(name, textDirection: TextDirection.ltr),
            ),
        ],
      ),
    ],
  );
}

/// Rows that come, go and move.
class RowsTrial extends StatefulWidget {
  const RowsTrial({super.key});

  @override
  State<RowsTrial> createState() => _RowsTrialState();
}

class _RowsTrialState extends State<RowsTrial> {
  static const _more = [
    'Ask about the ferry',
    'Print the ridge map',
    'Book the guide',
    'Pack the stove',
  ];
  List<String> _rows = [
    'Read the trail notes',
    'Compare two huts',
    'Check the weather',
  ];
  int _next = 0;

  void _add() => setState(() {
    final name = _more[_next % _more.length];
    _next++;
    _rows = [
      ..._rows.take(1),
      if (!_rows.contains(name)) name,
      ..._rows.skip(1),
    ];
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 14,
    children: [
      GlassAnimatedRows<String>(
        items: _rows,
        // The card's.
        background: MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? const Color(0xFF1C1C1E)
            : const Color(0xFFFFFFFF),
        itemBuilder: (context, name) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            spacing: 4,
            children: [
              GlassCheckCircle(
                value: false,
                onChanged: (_) =>
                    setState(() => _rows = [..._rows]..remove(name)),
                semanticLabel: name,
              ),
              Expanded(child: Text(name, style: const TextStyle(fontSize: 15))),
            ],
          ),
        ),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: _add,
            child: const Text('Add'),
          ),
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: _rows.length < 2
                ? null
                : () => setState(
                    () => _rows = [_rows.last, ..._rows.take(_rows.length - 1)],
                  ),
            child: const Text('Last to the top'),
          ),
        ],
      ),
    ],
  );
}

/// An answer that comes in pieces.
class ArrivingTrial extends StatefulWidget {
  const ArrivingTrial({super.key});

  @override
  State<ArrivingTrial> createState() => _ArrivingTrialState();
}

class _ArrivingTrialState extends State<ArrivingTrial> {
  // The words are English: on a right-to-left page a mark keeps their full stop at their end.
  static const _answer =
      'The northern path is dry again after Tuesday. Leave by seven: the wind turns at noon, and the last ferry goes at half past five. '
      'If the hut is full, the shepherd lets two tents stand by the wall.\u200E';
  int _far = _answer.length;
  Timer? _pieces;

  @override
  void dispose() {
    _pieces?.cancel();
    super.dispose();
  }

  void _write() {
    _pieces?.cancel();
    setState(() => _far = 0);
    var piece = 0;
    // Pieces of several lengths, as they come over a network.
    _pieces = Timer.periodic(const Duration(milliseconds: 110), (timer) {
      setState(
        () => _far = math.min(
          _answer.length,
          _far + const [6, 14, 3, 22, 9][piece++ % 5],
        ),
      );
      if (_far == _answer.length) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 14,
    children: [
      Stack(
        children: [
          // Keeps the height of the whole answer, so that nothing under it moves.
          const ExcludeSemantics(
            child: Opacity(
              opacity: 0,
              child: Text(_answer, style: TextStyle(fontSize: 15, height: 1.4)),
            ),
          ),
          GlassArrivingText(
            _answer.substring(0, _far),
            done: _far == _answer.length,
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
        ],
      ),
      GlassButton(
        size: GlassButtonSize.small,
        onPressed: _write,
        child: const Text('Write it again'),
      ),
    ],
  );
}

/// A conversation that stays at its newest message, with the way back over it.
class FollowTrial extends StatefulWidget {
  const FollowTrial({super.key});

  @override
  State<FollowTrial> createState() => _FollowTrialState();
}

class _FollowTrialState extends State<FollowTrial> {
  // With the mark that keeps an English sentence's end in its place on a right-to-left page.
  static const _said = [
    'Is the northern path open?\u200E',
    'Yes, since Tuesday. It is dry as far as the second bridge.\u200E',
    'And the hut?\u200E',
    'Two beds are free on Friday, none on Saturday.\u200E',
    'Then Friday it is.\u200E',
    'I have asked them to hold both until six this evening.\u200E',
  ];
  static const _question = 'What should I pack for two days?\u200E';
  static const _answer = [
    'For two days on the northern path, in this order.\u200E',
    'To wear: a shell against the wind, a warm layer that stays dry in its bag, a hat, and shoes you have walked in before.\u200E',
    'To eat: bread and cheese for both days, something sweet for the last climb, and two litres of water each. The spring at the hut has been '
        'good all summer; the one at the second bridge is dry.\u200E',
    'To sleep: the hut has blankets, so a thin sleeping bag will do. Bring something for your ears: twelve people share a room.\u200E',
    'Just in case: a torch, a map on paper, plasters, and the number of the ferry, whose last boat goes at half past five.\u200E',
  ];
  final _scroll = ScrollController();
  final _talk = <({bool mine, String text, Key? key})>[
    for (var i = 0; i < 9; i++)
      (mine: i.isEven, text: _said[i % _said.length], key: null),
  ];
  // The question whose answer is read from its start, and the answer's pieces as they come.
  GlobalKey? _asked;
  Timer? _pieces;
  int _new = 0;
  bool _following = true;

  @override
  void dispose() {
    _pieces?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _say() => setState(() {
    final i = _talk.length;
    _talk.add((mine: i.isEven, text: _said[i % _said.length], key: null));
    _asked = null;
    if (!_following) _new++;
  });

  void _ask() {
    _pieces?.cancel();
    setState(() {
      _asked = GlobalKey();
      _talk.add((mine: true, text: _question, key: _asked));
    });
    var piece = 0;
    _pieces = Timer.periodic(const Duration(milliseconds: 450), (timer) {
      setState(
        () => _talk.add((mine: false, text: _answer[piece++], key: null)),
      );
      if (piece == _answer.length) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 14,
    children: [
      SizedBox(
        height: 300,
        child: GlassFollowEnd(
          controller: _scroll,
          newCount: _new,
          keepInView: _asked,
          onFollowingChanged: (following) => setState(() {
            _following = following;
            if (following) _new = 0;
          }),
          // Its words can be marked and copied.
          child: GlassSelectionArea(
            child: ListView.builder(
              controller: _scroll,
              primary: false,
              itemCount: _talk.length,
              // Room for the scroll bar beside the words.
              padding: const EdgeInsetsDirectional.only(end: 10),
              itemBuilder: (context, i) {
                final (:mine, :text, :key) = _talk[i];
                return Padding(
                  key: key,
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Align(
                    alignment: mine
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: GlassChatBubble(
                      side: mine ? RawChatSide.outgoing : RawChatSide.incoming,
                      text: text,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: _say,
            child: const Text('A new message'),
          ),
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: _ask,
            child: const Text('A long answer'),
          ),
        ],
      ),
    ],
  );
}

/// The six states of a piece of work, at two sizes, and one that goes through them.
class MarkTrial extends StatefulWidget {
  const MarkTrial({super.key});

  @override
  State<MarkTrial> createState() => _MarkTrialState();
}

class _MarkTrialState extends State<MarkTrial> {
  static const _names = {
    RawWorkState.waiting: 'Waiting',
    RawWorkState.working: 'Working',
    RawWorkState.needsYou: 'Needs you',
    RawWorkState.paused: 'Paused',
    RawWorkState.done: 'Done',
    RawWorkState.failed: 'Failed',
  };
  static const _way = [
    RawWorkState.waiting,
    RawWorkState.working,
    RawWorkState.done,
    RawWorkState.working,
    RawWorkState.paused,
    RawWorkState.needsYou,
    RawWorkState.working,
    RawWorkState.failed,
  ];
  int _at = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Wrap(
        spacing: 22,
        runSpacing: 14,
        children: [
          for (final MapEntry(key: state, value: name) in _names.entries)
            // Three beside each other on a phone and on a Mac.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 84),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      GlassWorkMark(state: state, size: 16, semanticLabel: ''),
                      GlassWorkMark(state: state, size: 24, semanticLabel: ''),
                    ],
                  ),
                  _small(name),
                ],
              ),
            ),
        ],
      ),
      Wrap(
        spacing: 14,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlassWorkMark(state: _way[_at], size: 40),
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: () => setState(() => _at = (_at + 1) % _way.length),
            child: const Text('Next state'),
          ),
          _small(_names[_way[_at]]!),
        ],
      ),
    ],
  );
}

/// Code to copy, and a change to look through.
class CodeTrial extends StatelessWidget {
  const CodeTrial({super.key});

  // Only a browser has none of its own.
  static const _font = TextStyle(fontFamily: 'Plex Mono');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      GlassCodeBlock(
        'flutter pub add liquid_glass_design_ui',
        label: 'Terminal',
        style: _font,
      ),
      const GlassCodeBlock.lines(
        [
          RawCodeLine('final huts = await search(region);', number: 12),
          RawCodeLine(
            'return huts.first;',
            number: 13,
            change: RawLineChange.removed,
          ),
          RawCodeLine(
            'return huts.where((hut) => hut.beds >= party.length).firstOrNull;',
            number: 13,
            change: RawLineChange.added,
          ),
          RawCodeLine('}', number: 14),
        ],
        label: 'huts.dart',
        lineNumbers: true,
        style: _font,
      ),
    ],
  );
}

/// A voice message to play and move through, and one being recorded.
class SoundTrial extends StatefulWidget {
  const SoundTrial({super.key});

  @override
  State<SoundTrial> createState() => _SoundTrialState();
}

class _SoundTrialState extends State<SoundTrial> {
  static const _whole = Duration(seconds: 21);
  static final _levels = [
    for (var i = 0; i < 160; i++)
      (.18 + .8 * math.pow(math.sin(i * .31) * math.cos(i * .083 + .6), 2))
          .toDouble(),
  ];
  Duration _at = const Duration(seconds: 6);
  Timer? _plays, _records;
  double _level = 0;
  int _tick = 0;

  @override
  void dispose() {
    _plays?.cancel();
    _records?.cancel();
    super.dispose();
  }

  void _play() => setState(() {
    if (_plays != null) {
      _plays!.cancel();
      _plays = null;
      return;
    }
    if (_at >= _whole) _at = Duration.zero;
    _plays = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _at += const Duration(milliseconds: 50);
        if (_at < _whole) return;
        _at = _whole;
        timer.cancel();
        _plays = null;
      });
    });
  });

  void _record() => setState(() {
    if (_records != null) {
      _records!.cancel();
      _records = null;
      return;
    }
    _records = Timer.periodic(const Duration(milliseconds: 80), (_) {
      setState(() => _level = _levels[_tick++ % _levels.length]);
    });
  });

  static String _time(Duration at) =>
      '${at.inMinutes}:${(at.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 18,
    children: [
      Row(
        spacing: 12,
        children: [
          GlassButton.round(
            diameter: 36,
            onPressed: _play,
            semanticLabel: _plays == null ? 'Play' : 'Pause',
            icon: GlassSwap<bool>.symbol(
              value: _plays != null,
              builder: (context, playing) =>
                  SignIcon(playing ? Sign.pause : Sign.play, size: 16),
            ),
          ),
          Expanded(
            child: GlassSoundBars(
              levels: _levels,
              position: _at,
              duration: _whole,
              onSeek: (to) => setState(() => _at = to),
            ),
          ),
          _small(_time(_at)),
        ],
      ),
      Row(
        spacing: 12,
        children: [
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: _record,
            child: GlassSwap<bool>(
              value: _records != null,
              builder: (context, records) => Text(records ? 'Stop' : 'Record'),
            ),
          ),
          Expanded(
            child: _records == null
                ? const SizedBox(height: 32)
                : GlassSoundBars.recording(level: _level),
          ),
        ],
      ),
    ],
  );
}
