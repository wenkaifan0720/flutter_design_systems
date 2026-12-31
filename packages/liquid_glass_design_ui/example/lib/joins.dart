import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/services.dart' show LogicalKeyboardKey, TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

/// The styles the page shows, by name.
const joinStyles = <String, GlassStyle>{
  'Default': GlassStyle.standard,
  'Soap bubble': GlassStyle.soapBubble,
  'Ice': GlassStyle.ice,
};

/// Glass that comes out of glass and goes back into it, on a photograph, in each of [joinStyles]: a button that brings a second one out
/// beside it, a button that turns into a panel in its place, a bell that sends a note across the page to its foot, and two buttons close
/// enough to run together into one, which make everything slower or faster again; while it is slower, a button out of reach of the others
/// comes by itself where it stands, to make it as fast as life again. Under them three buttons apart are drawn as one glass while Join
/// has joined them ([Glass.union]). Turn back starts the first three and turns each back half way, after 150 ms. The page opens straight at the
/// address `#/joins`.
class JoinsPage extends StatefulWidget {
  /// The page, light or dark at first as asked, in [style] where that is one of [joinStyles].
  const JoinsPage({
    super.key,
    this.brightness,
    this.style,
    this.slower = 1,
    this.onClose,
  });

  /// Whether the app was opened at the page's own address, `#/joins`.
  static bool get addressed => Uri.base.fragment.startsWith('/joins');

  /// Light or dark at first; the platform's when null.
  final Brightness? brightness;

  /// The style at first; Default where it is none of [joinStyles].
  final GlassStyle? style;

  /// How many times slower than life everything runs at first, and again once the page has gone.
  final double slower;

  /// Called by the back button.
  final VoidCallback? onClose;

  @override
  State<JoinsPage> createState() => _JoinsPageState();
}

class _JoinsPageState extends State<JoinsPage> {
  static const _moreKey = ValueKey('more'),
      _newKey = ValueKey('new list'),
      _bellKey = ValueKey('bell');

  // How many times slower than life everything runs.
  static const _slower = [1.0, 2.0, 5.0, 10.0];

  late bool _dark =
      (widget.brightness ??
          WidgetsBinding.instance.platformDispatcher.platformBrightness) ==
      Brightness.dark;
  late String _style = joinStyles.entries
      .firstWhere(
        (e) => e.value == widget.style,
        orElse: () => joinStyles.entries.first,
      )
      .key;
  bool _more = false, _liked = false, _open = false, _told = false;
  bool _joined = false;
  final _styled = <String>{};
  late int _speed = math.max(0, _slower.indexOf(widget.slower));
  final _name = TextEditingController();
  final _field = FocusNode(debugLabel: 'name'),
      _composer = FocusNode(debugLabel: 'new list');
  Timer? _back;

  @override
  void dispose() {
    _back?.cancel();
    timeDilation = widget.slower;
    _name.dispose();
    _field.dispose();
    _composer.dispose();
    super.dispose();
  }

  Brightness get _brightness => _dark ? Brightness.dark : Brightness.light;

  void _compose(bool open) {
    setState(() => _open = open);
    // The field has the keys while the panel is there, and the button gets them back as the panel turns into it again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) (open ? _field : _composer).requestFocus();
    });
  }

  void _slow(int step) => setState(() {
    _speed = (_speed + step).clamp(0, _slower.length - 1);
    timeDilation = _slower[_speed];
  });

  void _flip() => setState(() {
    _more = !_more;
    _open = !_open;
    _told = !_told;
  });

  // Starts the three and turns each back 150 ms later, where Apple's was filmed turning back.
  void _halfWay() {
    _back?.cancel();
    _flip();
    _back = Timer(
      Duration(microseconds: (150000 * timeDilation).round()),
      () => mounted ? _flip() : null,
    );
  }

  Widget _round(
    Key? key,
    String label,
    _Mark mark,
    VoidCallback? onPressed, {
    bool shown = true,
    FocusNode? focusNode,
  }) => GlassButton.round(
    key: key,
    onPressed: onPressed,
    diameter: 48,
    brightness: _brightness,
    shown: shown,
    focusNode: focusNode,
    semanticLabel: label,
    icon: _Sign(mark),
  );

  // The panel the button turns into, where the button was.
  Widget _panel(Color ink) => Glass(
    from: _newKey,
    shown: _open,
    shape: const GlassShape.rounded(24),
    brightness: _brightness,
    child: ExcludeSemantics(
      excluding: !_open,
      child: ExcludeFocus(
        excluding: !_open,
        child: IgnorePointer(
          ignoring: !_open,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  _compose(false),
            },
            child: Semantics(
              container: true,
              child: SizedBox(
                width: 240,
                height: 180,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'New list',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: GlassTextField(
                          controller: _name,
                          focusNode: _field,
                          hintText: 'Name',
                          brightness: _brightness,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _compose(false),
                        ),
                      ),
                      const Spacer(),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: _Words(
                          'Done',
                          color: ink,
                          onPressed: () => _compose(false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // The note the bell sends to the foot of the page.
  Widget _note(Color ink) => Glass(
    from: _bellKey,
    shown: _told,
    brightness: _brightness,
    child: ExcludeSemantics(
      excluding: !_told,
      child: Semantics(
        container: true,
        liveRegion: true,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: IconTheme(
              data: IconThemeData(color: ink, size: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Sign(_Mark.bell),
                  const SizedBox(width: 8),
                  Text(
                    'Reminder set',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final brightness = _brightness,
        ink = _dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
        slower = _slower[_speed];
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(platformBrightness: brightness),
      child: GlassHost(
        brightness: brightness,
        pageColor: _dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7),
        textStyle: const TextStyle(fontFamily: 'Plex', height: 1.3),
        child: GlassScope(
          style: joinStyles[_style],
          // An overlay of its own, on the page, for the menu's glass to look through.
          child: Overlay.wrap(
            child: LayoutBuilder(
              builder: (context, box) {
                final inset = MediaQuery.paddingOf(context),
                    width = math.min(360.0, box.maxWidth - 32),
                    start = (box.maxWidth - width) / 2,
                    first = inset.top + 156,
                    second = first + 80,
                    third = second + 212,
                    fourth = third + 80,
                    foot = math.max(
                      fourth + 80,
                      box.maxHeight - inset.bottom - 72,
                    );
                Widget at(double x, double y, Widget child) =>
                    PositionedDirectional(
                      start: start + x,
                      top: y,
                      child: child,
                    );
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        _dark ? 'assets/night.jpg' : 'assets/meadow.jpg',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Positioned.fill(
                      child: GlassGroup(
                        child: Stack(
                          children: [
                            // A second button comes out of the first, beside it, and goes back into it.
                            at(
                              0,
                              first,
                              _round(
                                _moreKey,
                                _more ? 'Less' : 'More',
                                _Mark.dots,
                                () => setState(() => _more = !_more),
                              ),
                            ),
                            at(
                              56,
                              first,
                              _round(
                                null,
                                _liked ? 'Liked' : 'Like',
                                _liked ? _Mark.liked : _Mark.heart,
                                () => setState(() => _liked = !_liked),
                                shown: _more,
                              ),
                            ),
                            // It sends a note across the page.
                            at(
                              width - 48,
                              first,
                              _round(
                                _bellKey,
                                _told ? 'Take the reminder back' : 'Remind me',
                                _Mark.bell,
                                () => setState(() => _told = !_told),
                              ),
                            ),
                            // A button that turns into a panel in its place, and back.
                            at(
                              0,
                              second,
                              _round(
                                _newKey,
                                'New list',
                                _Mark.pencil,
                                () => _compose(true),
                                shown: !_open,
                                focusNode: _composer,
                              ),
                            ),
                            at(0, second, _panel(ink)),
                            // Two close enough to run together into one.
                            at(
                              0,
                              third,
                              _round(
                                null,
                                'Slower',
                                _Mark.minus,
                                _speed == _slower.length - 1
                                    ? null
                                    : () => _slow(1),
                              ),
                            ),
                            at(
                              50,
                              third,
                              _round(
                                null,
                                'Faster',
                                _Mark.plus,
                                _speed == 0 ? null : () => _slow(-1),
                              ),
                            ),
                            // While it is slower, one that comes by itself, where it stands: no other glass is within its reach.
                            PositionedDirectional(
                              end: start,
                              top: third,
                              height: 48,
                              child: Center(
                                child: GlassButton(
                                  onPressed: () => _slow(-_speed),
                                  shown: _speed > 0,
                                  brightness: brightness,
                                  child: const Text('Normal speed'),
                                ),
                              ),
                            ),
                            // Three apart that are drawn as one glass while they are joined, and each on its own again when parted.
                            for (final (i, (name, letter)) in const [
                              ('Bold', 'B'),
                              ('Italic', 'I'),
                              ('Underline', 'U'),
                            ].indexed)
                              at(
                                i * 72.0,
                                fourth,
                                GlassButton.round(
                                  union: _joined ? 'format' : null,
                                  diameter: 48,
                                  brightness: brightness,
                                  semanticLabel: name,
                                  onPressed: () => setState(
                                    () => _styled.contains(name)
                                        ? _styled.remove(name)
                                        : _styled.add(name),
                                  ),
                                  icon: ExcludeSemantics(
                                    child: Text(
                                      letter,
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: i == 0
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontStyle: i == 1
                                            ? FontStyle.italic
                                            : FontStyle.normal,
                                        decoration: i == 2
                                            ? TextDecoration.underline
                                            : null,
                                        color: _styled.contains(name)
                                            ? const Color(0xFF0A84FF)
                                            : ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            PositionedDirectional(
                              end: start,
                              top: fourth,
                              height: 48,
                              child: Center(
                                child: GlassButton(
                                  onPressed: () =>
                                      setState(() => _joined = !_joined),
                                  brightness: brightness,
                                  child: Text(_joined ? 'Part' : 'Join'),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              top: foot - 48,
                              child: Center(child: _note(ink)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: start,
                      top: inset.top + 92,
                      width: width,
                      child: GlassSegmentedControl<String>(
                        value: _style,
                        onChanged: (name) => setState(() => _style = name),
                        semanticLabel: 'Glass style',
                        brightness: brightness,
                        children: {
                          for (final name in joinStyles.keys) name: Text(name),
                        },
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: GlassNavigationBar(
                        title: const Text('Buttons'),
                        subtitle: slower == 1
                            ? null
                            : Text('${slower.round()} times slower'),
                        brightness: brightness,
                        leading: [
                          if (widget.onClose case final close?)
                            GlassButtonGroup(
                              brightness: brightness,
                              items: [GlassBarItem.back(onPressed: close)],
                            ),
                        ],
                        trailing: [
                          GlassButtonGroup(
                            brightness: brightness,
                            items: [
                              GlassBarItem(
                                label: const Text('Turn back'),
                                onPressed: _halfWay,
                              ),
                              GlassBarItem(
                                icon: _Sign(_dark ? _Mark.sun : _Mark.moon),
                                semanticLabel: _dark ? 'Light' : 'Dark',
                                onPressed: () => setState(() => _dark = !_dark),
                              ),
                            ],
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

// Words to press, in the ink and semibold, as a panel's Done.
class _Words extends StatelessWidget {
  const _Words(this.words, {required this.color, required this.onPressed});

  final String words;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    actions: {
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) => onPressed(),
      ),
    },
    mouseCursor: SystemMouseCursors.click,
    child: Semantics(
      button: true,
      onTap: onPressed,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(
            words,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ),
    ),
  );
}

enum _Mark { dots, heart, liked, bell, pencil, minus, plus, sun, moon }

// A sign in the icon's colour, at the icon's size.
class _Sign extends StatelessWidget {
  const _Sign(this.mark);

  final _Mark mark;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SizedBox.square(
      dimension: MediaQuery.textScalerOf(context).scale(theme.size ?? 24),
      child: CustomPaint(
        painter: _SignPainter(mark, theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.mark, this.color);

  final _Mark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero),
        h = size.shortestSide * .42,
        line = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.shortestSide * .085
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
        fill = Paint()..color = color;
    Offset p(double x, double y) => c + Offset(x * h, y * h);
    switch (mark) {
      case _Mark.dots:
        for (final x in const [-.8, 0.0, .8]) {
          canvas.drawCircle(p(x, 0), h * .16, fill);
        }
      case _Mark.heart || _Mark.liked:
        final heart = Path()
          ..moveTo(p(0, .85).dx, p(0, .85).dy)
          ..cubicTo(
            p(-1.25, 0).dx,
            p(-1.25, 0).dy,
            p(-.85, -1.05).dx,
            p(-.85, -1.05).dy,
            p(0, -.45).dx,
            p(0, -.45).dy,
          )
          ..cubicTo(
            p(.85, -1.05).dx,
            p(.85, -1.05).dy,
            p(1.25, 0).dx,
            p(1.25, 0).dy,
            p(0, .85).dx,
            p(0, .85).dy,
          )
          ..close();
        canvas.drawPath(heart, mark == _Mark.liked ? fill : line);
      case _Mark.bell:
        final bell = Path()
          ..moveTo(p(-.85, .5).dx, p(-.85, .5).dy)
          ..lineTo(p(-.65, .25).dx, p(-.65, .25).dy)
          ..lineTo(p(-.65, -.2).dx, p(-.65, -.2).dy)
          ..quadraticBezierTo(
            p(-.6, -.85).dx,
            p(-.6, -.85).dy,
            p(0, -.85).dx,
            p(0, -.85).dy,
          )
          ..quadraticBezierTo(
            p(.6, -.85).dx,
            p(.6, -.85).dy,
            p(.65, -.2).dx,
            p(.65, -.2).dy,
          )
          ..lineTo(p(.65, .25).dx, p(.65, .25).dy)
          ..lineTo(p(.85, .5).dx, p(.85, .5).dy)
          ..close();
        canvas
          ..drawPath(bell, line)
          ..drawCircle(p(0, .82), h * .15, fill);
      case _Mark.pencil:
        final pencil = Path()
          ..moveTo(p(-.85, .85).dx, p(-.85, .85).dy)
          ..lineTo(p(-.7, .3).dx, p(-.7, .3).dy)
          ..lineTo(p(.45, -.85).dx, p(.45, -.85).dy)
          ..lineTo(p(.85, -.45).dx, p(.85, -.45).dy)
          ..lineTo(p(-.3, .7).dx, p(-.3, .7).dy)
          ..close();
        canvas
          ..drawPath(pencil, line)
          ..drawLine(p(.2, -.6), p(.6, -.2), line);
      case _Mark.minus:
        canvas.drawLine(p(-.75, 0), p(.75, 0), line);
      case _Mark.plus:
        canvas
          ..drawLine(p(-.75, 0), p(.75, 0), line)
          ..drawLine(p(0, -.75), p(0, .75), line);
      case _Mark.sun:
        canvas.drawCircle(c, h * .38, line);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4, d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(c + d * h * .68, c + d * h * .92, line);
        }
      case _Mark.moon:
        canvas.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(Rect.fromCircle(center: c, radius: h * .8)),
            Path()
              ..addOval(Rect.fromCircle(center: p(.45, -.35), radius: h * .65)),
          ),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.mark != mark || old.color != color;
}
