import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// The package's glass styles by name, as the gallery offers them, from the loosest to the most rigid.
const glassStyles = <String, GlassStyle>{
  'Soap bubble': GlassStyle.soapBubble,
  'Default': GlassStyle.standard,
  'Ice': GlassStyle.ice,
};

/// The name of [style] among [glassStyles]; Default for any other.
String glassStyleName(GlassStyle style) => glassStyles.entries
    .firstWhere(
      (e) => e.value == style,
      orElse: () => const MapEntry('Default', GlassStyle.standard),
    )
    .key;

/// The tint amount a link asks for, as `?amount=75`: Apple's Tint Amount slider in per cent, 50 its default; null when it asks for none.
double? askedTintAmount() {
  final asked =
      Uri.base.queryParameters['amount'] ??
      Uri.tryParse(Uri.base.fragment)?.queryParameters['amount'];
  final percent = double.tryParse(asked ?? '');
  return percent == null ? null : percent.clamp(0, 100) / 50 - 1;
}

/// The style a link asks for, as `?glass=ice` or `#/parts?glass=soap`: by its name, or the start of it, as `soap` for Soap bubble; null
/// when it asks for none, or for none the gallery knows, which it says in the console.
GlassStyle? askedGlassStyle() {
  final asked =
      Uri.base.queryParameters['glass'] ??
      Uri.tryParse(Uri.base.fragment)?.queryParameters['glass'];
  if (asked == null) return null;
  final name = glassStyleNamed(asked, glassStyles.keys);
  if (name == null) {
    // ignore: avoid_print
    print(
      'No glass style "$asked": showing Default. Known: ${glassStyles.keys.join(', ')}.',
    );
  }
  return glassStyles[name];
}

/// Among [names], the one [asked] names: the same letters, else the only one that starts with them; null for none.
String? glassStyleNamed(String asked, Iterable<String> names) {
  String letters(String s) => s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
  final want = letters(asked);
  if (want.isEmpty) return null;
  final starts = [
    for (final name in names)
      if (letters(name).startsWith(want)) name,
  ];
  return starts.where((n) => letters(n) == want).firstOrNull ??
      (starts.length == 1 ? starts.single : null);
}

/// Every glass style side by side, each on the same photograph: a segmented control, a group of buttons, a slider and a switch, two drops
/// to pull apart and let flow together again, and a tab bar. Its bar turns the page dark and its words right to left; a style's Use button
/// gives it to the rest of the gallery. The page opens straight at the address `#/styles`.
class StylesPage extends StatefulWidget {
  /// The page, light or dark at first as asked.
  const StylesPage({
    super.key,
    this.brightness,
    this.chosen = GlassStyle.standard,
    this.onChosen,
    this.onClose,
  });

  /// Whether the app was opened at the page's own address, `#/styles`.
  static bool get addressed => Uri.base.fragment.startsWith('/styles');

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// The style the rest of the gallery is in.
  final GlassStyle chosen;

  /// Called with the style whose Use button is pressed.
  final ValueChanged<GlassStyle>? onChosen;

  /// Called by the back button.
  final VoidCallback? onClose;

  @override
  State<StylesPage> createState() => _StylesPageState();
}

class _StylesPageState extends State<StylesPage> {
  late bool _dark =
      (widget.brightness ??
          WidgetsBinding.instance.platformDispatcher.platformBrightness) ==
      Brightness.dark;
  bool _rtl = false;
  late GlassStyle _chosen = widget.chosen;
  double _amount = askedTintAmount() ?? 0;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context),
        brightness = _dark ? Brightness.dark : Brightness.light,
        page = _dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
        ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    return MediaQuery(
      data: media.copyWith(platformBrightness: brightness),
      child: Directionality(
        textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
        child: GlassHost(
          brightness: brightness,
          color: page,
          tintAmount: _amount,
          textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
          // An overlay of its own, on the page, for the menu's glass to look through.
          child: Overlay.wrap(
            child: LayoutBuilder(
              builder: (context, box) {
                final inset = MediaQuery.paddingOf(context),
                    width = math.min(360.0, box.maxWidth - 32),
                    // As many across as fit, spread over rows evenly: no card alone in a row of its own.
                    fit = math.max(
                      1,
                      ((box.maxWidth - 32 - inset.horizontal + 16) /
                              (width + 16))
                          .floor(),
                    ),
                    across =
                        (glassStyles.length / (glassStyles.length / fit).ceil())
                            .ceil();
                return Stack(
                  children: [
                    Positioned.fill(
                      child: SingleChildScrollView(
                        controller: _scroll,
                        padding: EdgeInsets.fromLTRB(
                          16 + inset.left,
                          inset.top + 76,
                          16 + inset.right,
                          inset.bottom + 32,
                        ),
                        child: Center(
                          child: SizedBox(
                            width: across * width + (across - 1) * 16,
                            child: Column(
                              children: [
                                _Amount(
                                  value: _amount,
                                  ink: ink,
                                  brightness: brightness,
                                  onChanged: (v) => setState(() => _amount = v),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 16,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    for (final MapEntry(:key, :value)
                                        in glassStyles.entries)
                                      SizedBox(
                                        width: width,
                                        height: 444,
                                        child: _Scene(
                                          name: key,
                                          style: value,
                                          dark: _dark,
                                          chosen: value == _chosen,
                                          onUse: () {
                                            setState(() => _chosen = value);
                                            widget.onChosen?.call(value);
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: GlassNavigationBar(
                        title: const Text('Glass styles'),
                        controller: _scroll,
                        scrollEdgeColor: page,
                        brightness: brightness,
                        leading: [
                          if (widget.onClose case final close?)
                            GlassButtonGroup(
                              brightness: brightness,
                              items: [GlassBarItem.back(onPressed: close)],
                            ),
                        ],
                        trailing: [
                          GlassMenu(
                            brightness: brightness,
                            semanticLabel: 'Page settings',
                            items: [
                              GlassMenuItem(
                                label: 'Dark',
                                checked: _dark,
                                onSelected: () =>
                                    setState(() => _dark = !_dark),
                              ),
                              GlassMenuItem(
                                label: 'Right to left',
                                checked: _rtl,
                                onSelected: () => setState(() => _rtl = !_rtl),
                              ),
                            ],
                            child: SizedBox.square(
                              dimension: 44,
                              child: CustomPaint(
                                painter: _Glyph(_Mark.dots, ink),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// Apple's Tint Amount for all glass on the page, from clear through its default to tinted, as its slider in Settings > Appearance >
// Liquid Glass. Near one of its five stops it snaps to it.
class _Amount extends StatelessWidget {
  const _Amount({
    required this.value,
    required this.ink,
    required this.brightness,
    required this.onChanged,
  });

  final double value;
  final Color ink;
  final Brightness brightness;
  final ValueChanged<double> onChanged;

  static const _stops = [0.0, .25, .5, .75, 1.0];

  @override
  Widget build(BuildContext context) {
    final words = TextStyle(fontSize: 15, color: ink);
    return Row(
      children: [
        Text('Clear', style: words),
        const SizedBox(width: 12),
        Expanded(
          child: GlassSlider(
            value: (value + 1) / 2,
            brightness: brightness,
            semanticLabel: 'Tint amount',
            onChanged: (v) => onChanged(
              _stops.firstWhere((s) => (s - v).abs() < .02, orElse: () => v) *
                      2 -
                  1,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text('Tinted', style: words),
        SizedBox(
          width: 56,
          child: Text(
            '${((value + 1) * 50).round()} %',
            textAlign: TextAlign.end,
            style: words,
          ),
        ),
      ],
    );
  }
}

// One style on its photograph, with a part of every kind on it.
class _Scene extends StatefulWidget {
  const _Scene({
    required this.name,
    required this.style,
    required this.dark,
    required this.chosen,
    required this.onUse,
  });

  final String name;
  final GlassStyle style;
  final bool dark, chosen;
  final VoidCallback onUse;

  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  int _tab = 1, _span = 1;
  double _level = .6;
  bool _on = true;

  @override
  Widget build(BuildContext context) {
    final b = widget.dark ? Brightness.dark : Brightness.light;
    return Semantics(
      container: true,
      label: widget.name,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: GlassScope(
          style: widget.style,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  widget.dark ? 'assets/night.jpg' : 'assets/meadow.jpg',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              PositionedDirectional(
                start: 18,
                end: 12,
                top: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          widget.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFFFFFF),
                            shadows: [
                              Shadow(blurRadius: 8, color: Color(0x99000000)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (widget.chosen)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 6),
                        child: Text(
                          'In use',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFFFFFFF),
                            shadows: [
                              Shadow(blurRadius: 8, color: Color(0x99000000)),
                            ],
                          ),
                        ),
                      )
                    else
                      GlassButton(
                        brightness: b,
                        size: GlassButtonSize.small,
                        onPressed: widget.onUse,
                        semanticLabel: 'Use ${widget.name} in the gallery',
                        child: const Text('Use'),
                      ),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: 60,
                child: GlassSegmentedControl<int>(
                  value: _span,
                  brightness: b,
                  semanticLabel: 'Span',
                  onChanged: (i) => setState(() => _span = i),
                  children: const {
                    0: Text('Day'),
                    1: Text('Week'),
                    2: Text('Month'),
                  },
                ),
              ),
              PositionedDirectional(
                start: 16,
                top: 116,
                child: GlassGroup(
                  spacing: 12,
                  child: Row(
                    spacing: 10,
                    children: [
                      for (final label in const ['Share', 'Save', 'Edit'])
                        GlassButton(
                          brightness: b,
                          onPressed: () {},
                          child: Text(label),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: 176,
                child: Row(
                  children: [
                    Expanded(
                      child: GlassSlider(
                        value: _level,
                        brightness: b,
                        semanticLabel: 'Level',
                        onChanged: (v) => setState(() => _level = v),
                      ),
                    ),
                    const SizedBox(width: 14),
                    GlassSwitch(
                      value: _on,
                      brightness: b,
                      semanticLabel: 'On',
                      onChanged: (v) => setState(() => _on = v),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 226,
                height: 120,
                child: GlassGroup(
                  spacing: 24,
                  child: LayoutBuilder(
                    builder: (context, box) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PositionedDirectional(
                          start: 46,
                          top: 12,
                          child: Glass(
                            brightness: b,
                            shape: const GlassShape.capsule(),
                            child: const SizedBox.square(dimension: 88),
                          ),
                        ),
                        _Drop(
                          start: const Offset(144, 24),
                          size: 64,
                          room: box.biggest,
                          brightness: b,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: GlassTabBar(
                  index: _tab,
                  brightness: b,
                  onChanged: (i) => setState(() => _tab = i),
                  tabs: [
                    for (final (mark, label) in const [
                      (_Mark.sun, 'Today'),
                      (_Mark.grid, 'Places'),
                      (_Mark.drop, 'Glass'),
                      (_Mark.person, 'You'),
                    ])
                      GlassTab(label: label, icon: _TabIcon(mark)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A pull that is the drop's as soon as a finger is on it, before the page can take it for a scroll.
class _Grab extends PanGestureRecognizer {
  _Grab({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

// A drop of glass that follows a finger by its page's feel: at once for ice, a breath past its place for a soap bubble. With
// Reduce Motion it keeps under the finger.
class _Drop extends StatefulWidget {
  const _Drop({
    required this.start,
    required this.size,
    required this.room,
    required this.brightness,
  });

  final Offset start;
  final double size;
  final Size room;
  final Brightness brightness;

  @override
  State<_Drop> createState() => _DropState();
}

class _DropState extends State<_Drop> with SingleTickerProviderStateMixin {
  late Offset _at = widget.start, _to = widget.start;
  Offset _speed = Offset.zero;
  Duration? _last;
  late final Ticker _ticker = createTicker(_tick);

  // Within its room, wherever the finger goes.
  Offset _kept(Offset o) => Offset(
    o.dx.clamp(-widget.size / 2, widget.room.width - widget.size / 2),
    o.dy.clamp(-widget.size / 2, widget.room.height - widget.size / 2),
  );

  void _tick(Duration now) {
    final dt = _last == null ? 1 / 60 : (now - _last!).inMicroseconds / 1e6;
    _last = now;
    final spring = GlassScope.styleOf(context).feel.spring(
      SpringDescription.withDampingRatio(mass: 1, stiffness: 520, ratio: .86),
    );
    for (var i = 0; i < 8; i++) {
      final h = math.min(dt, 1 / 30) / 8;
      _speed += ((_to - _at) * spring.stiffness - _speed * spring.damping) * h;
      _at += _speed * h;
    }
    if ((_to - _at).distance < .05 && _speed.distance < .5) {
      _at = _to;
      _speed = Offset.zero;
      _last = null;
      _ticker.stop();
    }
    setState(() {});
  }

  void _pull(DragUpdateDetails d) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _to = _kept(_to + Offset(rtl ? -d.delta.dx : d.delta.dx, d.delta.dy));
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() => _at = _to);
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    start: _at.dx,
    top: _at.dy,
    child: Semantics(
      label: 'A drop to pull',
      child: RawGestureDetector(
        gestures: {
          _Grab: GestureRecognizerFactoryWithHandlers<_Grab>(
            () => _Grab(debugOwner: this),
            (r) => r.onUpdate = _pull,
          ),
        },
        child: Glass(
          brightness: widget.brightness,
          shape: const GlassShape.capsule(),
          touch: const GlassTouch(),
          child: SizedBox.square(dimension: widget.size),
        ),
      ),
    ),
  );
}

enum _Mark { sun, grid, drop, person, dots }

class _TabIcon extends StatelessWidget {
  const _TabIcon(this.mark);
  final _Mark mark;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 26,
    child: CustomPaint(
      painter: _Glyph(mark, DefaultTextStyle.of(context).style.color!),
    ),
  );
}

// The page's few symbols, drawn in [color].
class _Glyph extends CustomPainter {
  const _Glyph(this.mark, this.color);
  final _Mark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        c = size.center(Offset.zero),
        line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = s / 12
          ..strokeCap = StrokeCap.round,
        fill = Paint()..color = color;
    switch (mark) {
      case _Mark.sun:
        canvas.drawCircle(c, s * .2, line);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4, d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(c + d * s * .32, c + d * s * .42, line);
        }
      case _Mark.grid:
        for (final o in const [
          Offset(-1, -1),
          Offset(1, -1),
          Offset(-1, 1),
          Offset(1, 1),
        ]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: c + o * s * .19,
                width: s * .3,
                height: s * .3,
              ),
              Radius.circular(s * .06),
            ),
            line,
          );
        }
      case _Mark.drop:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy - s * .38)
            ..cubicTo(
              c.dx + s * .1,
              c.dy - s * .2,
              c.dx + s * .3,
              c.dy - s * .02,
              c.dx + s * .3,
              c.dy + s * .12,
            )
            ..arcToPoint(
              Offset(c.dx - s * .3, c.dy + s * .12),
              radius: Radius.circular(s * .3),
            )
            ..cubicTo(
              c.dx - s * .3,
              c.dy - s * .02,
              c.dx - s * .1,
              c.dy - s * .2,
              c.dx,
              c.dy - s * .38,
            ),
          line,
        );
      case _Mark.person:
        canvas.drawCircle(c - Offset(0, s * .16), s * .15, line);
        canvas.drawArc(
          Rect.fromCenter(
            center: c + Offset(0, s * .34),
            width: s * .62,
            height: s * .5,
          ),
          math.pi,
          math.pi,
          false,
          line,
        );
      case _Mark.dots:
        for (final x in const [-1, 0, 1]) {
          canvas.drawCircle(c + Offset(x * s * .2, 0), s * .045, fill);
        }
    }
  }

  @override
  bool shouldRepaint(_Glyph old) => old.mark != mark || old.color != color;
}
