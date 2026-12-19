import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart' show streamlineFieldSpacing;

/// A card: an enamel panel in a chrome bezel. The parts on it are set into
/// its enamel, each in a seat, rather than each in a bezel of its own.
///
/// ```dart
/// StreamlineCard(
///   child: Column(children: [
///     Text('Flight 214', style: StreamlineTheme.of(context).textTheme.heading),
///     const Text('Gate 9 · boards 10:40'),
///   ]),
/// )
/// ```
///
/// {@category Layout}
class StreamlineCard extends StatelessWidget {
  /// A card holding [child].
  const StreamlineCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 18, 22, 20),
  });

  /// What the card holds.
  final Widget child;

  /// Room between the bezel and [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return InkPaint(
      painter: _CardPainter(m, m.theme.shapes.card),
      child: StreamlineSeat(
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _CardPainter extends CustomPainter {
  _CardPainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), 3);

  @override
  bool shouldRepaint(_CardPainter old) => old.m != m || old.radius != radius;
}

/// A dialog: an enamel panel in a heavy chrome bezel, a chrome crest
/// standing on its top edge. It rises into place; with Reduce Motion it is
/// simply there.
///
/// Show one with [showStreamlineDialog].
///
/// {@category Overlays}
class StreamlineDialog extends StatelessWidget {
  /// A dialog with [title], [content] and [actions].
  const StreamlineDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.maxWidth = 440,
  });

  /// Its heading.
  final Widget? title;

  /// What it says, scrolling when long.
  final Widget? content;

  /// Its buttons, the leading action last.
  final List<Widget> actions;

  /// Its widest: 440, a message's measure. A dialog that shows a picture or
  /// a wide form takes more; the window still bounds it.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: InkPaint(
        painter: _DialogPainter(m, theme.shapes.dialog),
        child: StreamlineSeat(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Semantics(
                    header: true,
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.title,
                      child: title!,
                    ),
                  ),
                if (title != null && content != null)
                  SizedBox(
                    // The content stands as far under the lines as a
                    // field's label under the field above it.
                    height:
                        _LinesPainter.top +
                        _LinesPainter.height +
                        streamlineFieldSpacing,
                    child: InkPaint(painter: _LinesPainter(m)),
                  ),
                if (content != null)
                  Flexible(
                    child: SingleChildScrollView(
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.body.copyWith(color: c.ink),
                        child: content!,
                      ),
                    ),
                  ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  OverflowBar(
                    spacing: 12,
                    overflowSpacing: 12,
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowDirection: VerticalDirection.up,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogPainter extends CustomPainter {
  _DialogPainter(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) {
    if (m.effects.ornament) m.crest(c, s.width / 2);
    m.panel(c, rr(Offset.zero & s, radius), 5);
  }

  @override
  bool shouldRepaint(_DialogPainter old) => old.m != m || old.radius != radius;
}

class _LinesPainter extends CustomPainter {
  _LinesPainter(this.m);

  final Metal m;

  // Three lines, 5 apart and 1.6 thick, 10 under the title.
  static const double top = 10;
  static const double _gap = 5;
  static const double _thick = 1.6;
  static const double height = 2 * _gap + _thick;

  @override
  void paint(Canvas c, Size s) {
    if (m.effects.ornament) {
      m.speedLines(c, Rect.fromLTWH(0, top, s.width, 0), gap: _gap, h: _thick);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => old.m != m;
}

/// Shows a [StreamlineDialog] (or whatever [builder] builds) over a dark
/// scrim, as ui_core's modal dialog: focus held inside, Escape and a tap
/// on the scrim close it unless [barrierDismissible] is false, and a screen
/// reader hears it as a dialog ([isAlert] for an alert).
///
/// {@category Overlays}
Future<T?> showStreamlineDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = StreamlineTheme.of(context);
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => StreamlineTheme(
        data: theme,
        child: SafeArea(
          child: Center(
            child: Padding(
              // Room above for the crest.
              padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
              child: reduce
                  ? Builder(builder: builder)
                  : _Rise(
                      animation: details.animation,
                      child: Builder(builder: builder),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A dialog rising into place: up from below with one small overshoot, and
/// fading only as it leaves.
class _Rise extends StatelessWidget {
  const _Rise({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      // Rises on a slight overshoot; leaves straight down, fading.
      final leaving = animation.status == AnimationStatus.reverse;
      final t = leaving
          ? Curves.easeIn.transform(animation.value)
          : Curves.easeOutBack.transform(animation.value);
      return Opacity(
        opacity: leaving ? animation.value : 1,
        child: Transform.translate(
          offset: Offset(0, 28 * (1 - t)),
          child: child,
        ),
      );
    },
    child: child,
  );
}

/// A progress bar as a strip of square lamps behind glass: they light in
/// turn up to the value; when the length of the work is unknown ([value]
/// null) a run of lit lamps chases along the strip. With Reduce Motion the
/// chase stands still at its middle.
///
/// ```dart
/// StreamlineProgressBar(value: 0.6, semanticLabel: 'Boarding')
/// ```
///
/// {@category Feedback}
class StreamlineProgressBar extends StatefulWidget {
  /// A strip at [value], 0 to 1, or chasing when null.
  const StreamlineProgressBar({super.key, this.value, this.semanticLabel});

  /// How far the work is, 0 to 1; null when it is not known.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  State<StreamlineProgressBar> createState() => _ProgressState();
}

class _ProgressState extends State<StreamlineProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
    value: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(StreamlineProgressBar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final busy =
        widget.value == null &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (busy && !_chase.isAnimating) {
      _chase.repeat();
    } else if (!busy && _chase.isAnimating) {
      _chase
        ..stop()
        ..value = 0.45;
    }
  }

  @override
  void dispose() {
    _chase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final m = Metal.of(context);
      final seated = streamlineSeated(context, StreamlineProgressBar);
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final f = details.fraction;
      return SizedBox(
        height: 16,
        width: double.infinity,
        child: RepaintBoundary(
          child: f != null
              ? TweenAnimationBuilder<double>(
                  tween: Tween(end: f.clamp(0.0, 1.0)),
                  duration:
                      MediaQuery.maybeDisableAnimationsOf(context) ?? false
                      ? Duration.zero
                      : const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  builder: (context, t, _) => InkPaint(
                    painter: _Strip(m, seated, rtl, (i, n) {
                      return (t * n - i).clamp(0.0, 1.0);
                    }),
                  ),
                )
              : AnimatedBuilder(
                  animation: _chase,
                  builder: (context, _) => InkPaint(
                    painter: _Strip(m, seated, rtl, (i, n) {
                      final d = _chase.value * (n + 8) - 4 - i;
                      if (d < 0) return 0;
                      return d < 1 ? d : (1 - (d - 1) / 4).clamp(0.0, 1.0);
                    }),
                  ),
                ),
        ),
      );
    },
  );
}

class _Strip extends CustomPainter {
  _Strip(this.m, this.seated, this.rtl, this.lit);

  final Metal m;
  final bool seated;
  final bool rtl;
  final double Function(int i, int n) lit;

  @override
  void paint(Canvas c, Size s) =>
      m.lampCells(c, Offset.zero & s, seated, lit, rtl: rtl);

  @override
  bool shouldRepaint(_Strip old) => true;
}
