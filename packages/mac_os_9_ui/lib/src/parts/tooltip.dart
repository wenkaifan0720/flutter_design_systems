import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A balloon with a short text about a control. It points at the control while the
/// mouse rests on it, on a long press and when the control gets the keyboard's
/// focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// MacOs9Tooltip(
///   message: 'Stops the timer and keeps the time.',
///   child: MacOs9Button(onPressed: stop, child: const Text('Stop')),
/// )
/// ```
///
/// {@category Status}
class MacOs9Tooltip extends StatefulWidget {
  /// A balloon for [child].
  const MacOs9Tooltip({
    super.key,
    required this.message,
    this.style,
    required this.child,
  });

  /// The text, which a screen reader says too.
  final String message;

  /// Its style, over [MacOs9ThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final MacOs9Style? style;

  /// The control.
  final Widget child;

  @override
  State<MacOs9Tooltip> createState() => _MacOs9TooltipState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9TooltipState extends State<MacOs9Tooltip> {
  // The text is as wide as this at most, and this far from the edge.
  static const int _width = 175, _edge = 11;

  static MacOs9Colors _filled(MacOs9Colors c, Color ground) =>
      c.copyWith(shades: [...c.shades.take(15), ground]);

  // The balloon lies on the side of the control with more room.
  bool _isBefore = false, _isAbove = false;

  // The corner of the control that the tip points at, in from its edges.
  Offset _place(TooltipPositionContext at) {
    final grid = MacOs9Grid.of(context);
    final left = _isBefore != (Directionality.of(context) == TextDirection.rtl);
    final target = Rect.fromCenter(
      center: at.target,
      width: at.targetSize.width,
      height: at.targetSize.height,
    );
    final tip = Offset(
      left ? target.left + grid.size(3) : target.right - grid.size(3),
      _isAbove ? target.top + grid.size(2) : target.bottom - grid.size(2),
    );
    final size = at.tooltipSize;
    final x = left ? tip.dx - size.width : tip.dx;
    final y = _isAbove
        ? tip.dy + grid.size(5) - size.height
        : tip.dy - grid.size(4);
    return Offset(
      x.clamp(0, (at.overlaySize.width - size.width).clamp(0, double.infinity)),
      y.clamp(
        0,
        (at.overlaySize.height - size.height).clamp(0, double.infinity),
      ),
    );
  }

  void _choose() {
    final target = context.findRenderObject();
    final overlay = Overlay.of(context).context.findRenderObject();
    if (target is! RenderBox || overlay is! RenderBox) return;
    final place =
        target.localToGlobal(Offset.zero, ancestor: overlay) & target.size;
    final grid = MacOs9Grid.of(context);
    final left = place.left, right = overlay.size.width - place.right;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (before, after) = rtl ? (right, left) : (left, right);
    _isBefore = after < grid.size(_width + 2 * _edge + 12) && before > after;
    final above = place.top, below = overlay.size.height - place.bottom;
    _isAbove = below < grid.size(120) && above > below;
  }

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltip(
      semanticsTooltip: widget.message,
      hoverDelay: const Duration(milliseconds: 600),
      dismissDelay: Duration.zero,
      animationStyle: AnimationStyle.noAnimation,
      positionDelegate: _place,
      ignorePointer: true,
      tooltipBuilder: (context, _) {
        _choose();
        return ExcludeSemantics(child: Builder(builder: _build));
      },
      child: RawTooltipFocusTrigger(child: widget.child),
    ),
  );

  static final MacOs9Picture _body = MacOs9Picture(const [
    '.....000000.....',
    '...000ffff000...',
    '..00ffffffff00..',
    '.00ffffffffff00.',
    '.0fffffffffff00.',
    '00ffffffffffff00',
    '0fffffffffffff00',
    '0fffffffffffff00',
    '0fffffffffffff00',
    '0ffffffffffff000',
    '00fffffffffff000',
    '.0ffffffffff000.',
    '.00ffffffff0000.',
    '..000ffff00000..',
    '...0000000000...',
    '....00000000....',
  ]);

  // The tip and the gap that it makes in the edge of the balloon.
  static const List<String> _tipRows = [
    '00..........',
    '0000........',
    '.0f000......',
    '..0ff000....',
    '...0fff000..',
    '...00ffff000',
    '....00ffffff',
    '.....00fffff',
    '......00ffff',
    '.......00fff',
    '........00ff',
    '.........00f',
    '..........00',
  ];
  static String _turned(String row) => row.split('').reversed.join();
  static final Map<(bool, bool), MacOs9Picture> _tips = {
    for (final before in const [false, true])
      for (final above in const [false, true])
        (before, above): MacOs9Picture([
          for (final row in above ? _tipRows.reversed : _tipRows)
            before ? _turned(row) : row,
        ]),
  };

  Widget _build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([widget.style, theme.tooltipStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final wide = _width * macOs9TimesOf(context, words);
    final before = _isBefore, above = _isAbove;
    return MacOs9Paint(
      painter: (canvas) {
        final colors = switch (look.backgroundColor) {
          final ground? => _filled(c, ground),
          null when c.isDark => _filled(c, c.shades[9]),
          null => c,
        };
        final x = before ? 0 : 11, w = canvas.width - 11, h = canvas.height;
        canvas
          ..stretch(_body, x, 0, w, h, colors, column: 7, row: 7)
          ..picture(
            _tips[(before, above)]!,
            // Without the shadow beside the balloon.
            before ? w - 2 : 0,
            above ? h - 1 - 17 : 4,
            colors,
            directional: true,
          );
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: grid.size(wide + 2 * _edge + 12)),
        child: macOs9Padding(
          context,
          macOs9Label(
            Text(widget.message),
            style: words,
            color: look.foregroundColor ?? c.text,
            maxLines: null,
          ),
          start: _edge + (before ? 0 : 11),
          top: _edge,
          end: _edge + 1 + (before ? 11 : 0),
          bottom: _edge + 1,
        ),
      ),
    );
  }
}
