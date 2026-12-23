import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawShortcutKeys;

import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

/// A key of a keyboard as help and menus write it: a small rounded cap of the page's ink, faint, with a darker lower edge, and its sign in
/// the page's second ink.
///
/// It isn't a control: no pointer, no ring. While [held] it sinks by a point and its lower edge goes. Its cap and sign grow with the text.
/// [GlassShortcut] shows the keys of a shortcut, each on one.
///
/// ```dart
/// const GlassKeyCap(child: Text('Esc'))
/// ```
class GlassKeyCap extends StatelessWidget {
  /// Creates a cap with [child] on it.
  const GlassKeyCap({
    super.key,
    required this.child,
    this.held = false,
    this.brightness,
  });

  /// Its sign: a [Text], or an icon as large as the text.
  final Widget child;

  /// Whether the key is down.
  final bool held;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final words = Sizes.of(context).note,
        unit = MediaQuery.textScalerOf(context).scale(words);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => Eased(
        to: held ? 1 : 0,
        seconds: Moves.of(context) == Moves.none ? 0 : .08,
        curve: Curves.easeOut,
        builder: (context, down, child) {
          final ink = _ink.at(dark, strong), sign = _second.at(dark, strong);
          return Transform.translate(
            offset: Offset(0, down),
            child: CustomPaint(
              painter: _Cap(
                fill: ink.withValues(
                  alpha: .06 + .08 * dark + (.05 + .01 * dark) * down,
                ),
                edge: ink.withValues(alpha: (.16 + .14 * strong) * (1 - down)),
                radius: unit * .38,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: unit * 1.7,
                  minHeight: unit * 1.7,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: unit * .35),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: IconTheme.merge(
                      data: IconThemeData(color: sign, size: unit),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: words,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: sign,
                          decoration: TextDecoration.none,
                        ),
                        child: child!,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('held', value: held, ifTrue: 'held'));
  }
}

// A rounded cap and its lower edge, a line that follows the lower corners up.
class _Cap extends CustomPainter {
  const _Cap({required this.fill, required this.edge, required this.radius});
  final Color fill, edge;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final cap = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.drawRRect(cap, Paint()..color = fill);
    if (edge.a == 0) return;
    canvas
      ..save()
      ..clipRRect(cap)
      ..clipRect(
        Rect.fromLTRB(0, size.height - radius, size.width, size.height),
      )
      // Half the stroke lies outside and is cut off: a line of one point.
      ..drawRRect(
        cap,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = edge,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Cap old) =>
      old.fill != fill || old.edge != edge || old.radius != radius;
}

/// The keys of a keyboard shortcut, each on a [GlassKeyCap], 3 points apart, in the platform's order and words: Apple's signs (⌃ ⌥ ⇧ ⌘) on
/// macOS and iOS, Ctrl, Alt and Shift elsewhere, as [rawShortcutKeys] gives them. It reads left to right on every page.
///
/// While the keys of [activator] are held on a keyboard, their caps sink. A screen reader hears the keys in words ("Command K").
///
/// ```dart
/// GlassShortcut(activator: const SingleActivator(LogicalKeyboardKey.keyK, meta: true))
/// ```
class GlassShortcut extends StatefulWidget {
  /// Shows the keys of [activator].
  const GlassShortcut({
    super.key,
    required this.activator,
    this.platform,
    this.brightness,
  });

  /// The shortcut: a [SingleActivator] or a [CharacterActivator].
  final MenuSerializableShortcut activator;

  /// Whose order and signs; [defaultTargetPlatform] when null.
  final TargetPlatform? platform;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  State<GlassShortcut> createState() => _GlassShortcutState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MenuSerializableShortcut>('activator', activator),
    );
  }
}

class _GlassShortcutState extends State<GlassShortcut> {
  bool _held = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  // Watches the keyboard; takes nothing from anyone.
  bool _key(KeyEvent event) {
    final held = _holds(HardwareKeyboard.instance);
    if (held != _held) setState(() => _held = held);
    return false;
  }

  bool _holds(HardwareKeyboard keys) {
    final s = widget.activator.serializeForMenu(), trigger = s.trigger;
    if (trigger == null) return false;
    bool same(bool? wanted, bool down) => (wanted ?? false) == down;
    return keys.logicalKeysPressed.contains(trigger) &&
        same(s.meta, keys.isMetaPressed) &&
        same(s.control, keys.isControlPressed) &&
        same(s.alt, keys.isAltPressed) &&
        same(s.shift, keys.isShiftPressed);
  }

  @override
  Widget build(BuildContext context) {
    final keys = rawShortcutKeys(
      context,
      widget.activator,
      platform: widget.platform,
    );
    final words = rawShortcutKeys(
      context,
      widget.activator,
      platform: widget.platform,
      appleSymbols: false,
    );
    return Semantics(
      container: true,
      label: words.join(' '),
      child: ExcludeSemantics(
        child: Directionality(
          // A shortcut reads the same way on every page.
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              for (final key in keys)
                GlassKeyCap(
                  held: _held,
                  brightness: widget.brightness,
                  child: _Sign.of(key) ?? Text(key),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Apple's sign for [key] as [rawShortcutKeys] spells it (⌘, ⇧, ⌥, ⌃, ↵ and the arrows), drawn in the [IconTheme]'s size and colour or,
/// beside words in a tone of the glass, in their [ink], as a text face may not have it; null for a key written in letters.
Widget? shortcutSign(String key, {Paint? ink}) => _Sign.of(key, ink: ink);

/// The pen of a key's sign, [width] wide, in [color] or, in place of it, in [ink].
Paint signPen(double width, Color color, Paint? ink) => Paint()
  ..color = ink?.color ?? color
  ..blendMode = ink?.blendMode ?? BlendMode.srcOver
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

// The signs a text face may not have, drawn: Apple's modifiers, Return and the arrows.
enum _Sign {
  command,
  shift,
  option,
  control,
  enter,
  left,
  right,
  up,
  down;

  static Widget? of(String key, {Paint? ink}) {
    final sign = switch (key) {
      '⌘' => command,
      '⇧' => shift,
      '⌥' => option,
      '⌃' => control,
      '↵' => enter,
      '←' => left,
      '→' => right,
      '↑' => up,
      '↓' => down,
      _ => null,
    };
    return sign == null ? null : _SignIcon(sign, ink);
  }
}

class _SignIcon extends StatelessWidget {
  const _SignIcon(this.sign, this.ink);
  final _Sign sign;
  final Paint? ink;

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context), size = icons.size ?? 13;
    return CustomPaint(
      size: Size.square(size),
      painter: _SignPainter(sign, icons.color ?? const Color(0xFF000000), ink),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.sign, this.color, this.ink);
  final _Sign sign;
  final Color color;
  final Paint? ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide, c = size.center(Offset.zero);
    // One path, so that no place where two strokes cross is inked twice.
    final path = Path();
    Offset at(double x, double y) =>
        Offset((size.width - s) / 2 + s * x, (size.height - s) / 2 + s * y);
    void line(List<(double, double)> points, {bool close = false}) =>
        path.addPolygon([for (final (x, y) in points) at(x, y)], close);

    switch (sign) {
      case _Sign.command:
        // ⌘: a small square whose sides run on past its corners and curl round into four loops, each open towards the middle. Square and
        // loops are each a third of it, and it stands as tall as a capital.
        final h = s * .143, far = h + h;
        for (final (dx, dy) in const [
          (-1.0, -1.0),
          (1.0, -1.0),
          (1.0, 1.0),
          (-1.0, 1.0),
        ]) {
          final inward = math.atan2(-dy, -dx);
          path.addArc(
            Rect.fromCircle(center: c + Offset(dx * far, dy * far), radius: h),
            inward + math.pi / 4,
            math.pi * 1.5,
          );
        }
        for (final side in [-h, h]) {
          path
            ..addPolygon([c + Offset(-far, side), c + Offset(far, side)], false)
            ..addPolygon([
              c + Offset(side, -far),
              c + Offset(side, far),
            ], false);
        }
      case _Sign.shift:
        line(const [
          (.5, .12),
          (.89, .51),
          (.68, .51),
          (.68, .86),
          (.32, .86),
          (.32, .51),
          (.11, .51),
        ], close: true);
      case _Sign.option:
        line(const [(.1, .25), (.38, .25), (.66, .78), (.9, .78)]);
        line(const [(.6, .25), (.9, .25)]);
      case _Sign.control:
        line(const [(.2, .58), (.5, .26), (.8, .58)]);
      case _Sign.enter:
        line(const [(.82, .2), (.82, .64), (.18, .64)]);
        line(const [(.38, .44), (.18, .64), (.38, .84)]);
      case _Sign.left || _Sign.right || _Sign.up || _Sign.down:
        final way = Offset.fromDirection(switch (sign) {
          _Sign.left => math.pi,
          _Sign.up => -math.pi / 2,
          _Sign.down => math.pi / 2,
          _ => 0,
        }, s);
        Offset along(double x, double y) =>
            c + way * x + Offset(-way.dy, way.dx) * y;
        path
          ..addPolygon([along(-.34, 0), along(.34, 0)], false)
          ..addPolygon([
            along(.06, -.28),
            along(.34, 0),
            along(.06, .28),
          ], false);
    }
    canvas.drawPath(path, signPen(s * .085, color, ink));
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.sign != sign ||
      old.color != color ||
      old.ink?.color != ink?.color ||
      old.ink?.blendMode != ink?.blendMode;
}
