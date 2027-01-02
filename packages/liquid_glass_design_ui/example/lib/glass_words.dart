import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// A clock, a word to tap and two lines of glass over a photograph.
/// Tap the sign under the clock to stop it or start it again.
class GlassWordsPage extends StatefulWidget {
  const GlassWordsPage({
    super.key,
    this.brightness,
    this.style,
    this.onClose,
    this.now = DateTime.now,
  });

  /// Whether the app opened at `#/words`.
  static bool get addressed => Uri.base.fragment.startsWith('/words');

  final Brightness? brightness;
  final GlassStyle? style;
  final VoidCallback? onClose;
  final DateTime Function() now;

  @override
  State<GlassWordsPage> createState() => _GlassWordsPageState();
}

class _GlassWordsPageState extends State<GlassWordsPage> {
  static const _words = ['Tap', 'Tide', 'Time', 'Tune'];
  late bool _dark =
      (widget.brightness ??
          WidgetsBinding.instance.platformDispatcher.platformBrightness) ==
      Brightness.dark;
  bool _readable = true;
  double get _legibility => _readable ? 1 : 0;
  int _word = 0;
  GlassShapeChange _change = GlassShapeChange.flow;

  final _time = ValueNotifier('');
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  // Read the clock afresh and wake at the start of the next second.
  void _tick() {
    final now = widget.now();
    String two(int n) => n.toString().padLeft(2, '0');
    _time.value = '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
    _timer = Timer(Duration(milliseconds: 1000 - now.millisecond), _tick);
  }

  void _playOrPause() => setState(() {
    if (_timer == null) {
      _tick();
    } else {
      _timer!.cancel();
      _timer = null;
    }
  });

  @override
  void dispose() {
    _timer?.cancel();
    _time.dispose();
    super.dispose();
  }

  Widget _clock() {
    final running = _timer != null;
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: _time,
          builder: (context, time, _) => FittedBox(
            fit: BoxFit.scaleDown,
            child: GlassText(
              time,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Plex',
                fontSize: 120,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              legibility: _legibility,
            ),
          ),
        ),
        GlassButton.plain(
          semanticLabel: running ? 'Pause clock' : 'Play clock',
          onPressed: _playOrPause,
          child: GlassSilhouette(
            value: running,
            legibility: _legibility,
            child: CustomPaint(
              size: const Size.square(96),
              painter: _PlayOrPause(running),
            ),
          ),
        ),
      ],
    );
  }

  Widget _changingWord({required bool short}) => Column(
    spacing: 12,
    children: [
      GlassButton.plain(
        onPressed: () => setState(() => _word = (_word + 1) % _words.length),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: GlassText(
            _words[_word],
            semanticsLabel: 'Change word, ${_words[_word]}',
            style: TextStyle(
              fontSize: short ? 76 : 96,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            change: _change,
            legibility: _legibility,
          ),
        ),
      ),
      SizedBox(
        width: 340,
        child: GlassSegmentedControl<GlassShapeChange>(
          semanticLabel: 'How the word changes',
          value: _change,
          onChanged: (change) => setState(() => _change = change),
          trackColor: _dark ? const Color(0xDD252528) : const Color(0xDDE5E5EA),
          color: _dark ? const Color(0xFF636366) : const Color(0xFFFFFFFF),
          children: const {
            GlassShapeChange.flow: Text('Flow'),
            GlassShapeChange.fade: Text('Fade'),
            GlassShapeChange.none: Text('At once'),
          },
        ),
      ),
    ],
  );

  Widget _readability() => Glass(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          const Flexible(child: ExcludeSemantics(child: Text('Readability'))),
          GlassSwitch(
            semanticLabel: 'Readability',
            value: _readable,
            onChanged: (on) => setState(() => _readable = on),
          ),
        ],
      ),
    ),
  );

  Widget _page(BuildContext context, double top) => Padding(
    padding: EdgeInsets.only(top: top),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, box) {
          final short = box.maxHeight < 640;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: GlassGroup(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  spacing: short ? 12 : 20,
                  children: [
                    _clock(),
                    _changingWord(short: short),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GlassText(
                        _dark ? 'City\nlights' : 'Over the\nhills',
                        style: TextStyle(
                          fontSize: short ? 60 : 76,
                          height: 1.05,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        legibility: _legibility,
                      ),
                    ),
                    _readability(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => GlassHost(
    brightness: _dark ? Brightness.dark : Brightness.light,
    style: widget.style,
    textStyle: const TextStyle(fontFamily: 'Plex', height: 1.2),
    child: Stack(
      fit: StackFit.expand,
      children: [
        // In a layer of its own: a word that gets wider lays out the page again in each frame, and this needn't be painted for that.
        RepaintBoundary(
          child: Image.asset(
            _dark ? 'assets/night.jpg' : 'assets/meadow.jpg',
            fit: BoxFit.cover,
            alignment: _dark ? Alignment.centerLeft : Alignment.center,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('Glass words'),
                scrollEdge: false,
                leading: [
                  if (widget.onClose case final close?)
                    GlassButtonGroup(
                      items: [GlassBarItem.back(onPressed: close)],
                    ),
                ],
                trailing: [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem(
                        label: Text(_dark ? 'Light' : 'Dark'),
                        onPressed: () => setState(() => _dark = !_dark),
                      ),
                    ],
                  ),
                ],
              ),
              builder: _page,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PlayOrPause extends CustomPainter {
  const _PlayOrPause(this.running);

  final bool running;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint();
    if (running) {
      for (final x in [20.0, 56.0]) {
        canvas.drawRRect(
          RRect.fromLTRBR(x, 14, x + 20, 82, const Radius.circular(6)),
          fill,
        );
      }
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(24, 21)
          ..quadraticBezierTo(24, 11, 33, 16)
          ..lineTo(79, 43)
          ..quadraticBezierTo(87, 48, 79, 53)
          ..lineTo(33, 80)
          ..quadraticBezierTo(24, 85, 24, 75)
          ..close(),
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_PlayOrPause old) => old.running != running;
}
