import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A row of a list on a plate: leading, a title over a subtitle, trailing.
/// With [onTap] it presses, loading the plate where it is touched; the rows
/// are not moulded on their own, so the stress runs on across the plate.
/// The [selected] row is printed, as every chosen item is.
///
/// {@category Containers}
class PolariscopeListTile extends StatelessWidget {
  /// A row reading [title].
  const PolariscopeListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
  });

  /// Its title.
  final Widget title;

  /// A line under the title.
  final Widget? subtitle;

  /// Before the title: an icon, an avatar.
  final Widget? leading;

  /// After the title: a value, a chevron, a switch.
  final Widget? trailing;

  /// What a press does; null: a row that does not press.
  final VoidCallback? onTap;

  /// Whether it is the chosen row.
  final bool selected;

  /// Whether it takes presses.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ground = groundOf(context);
    Widget body(Set<WidgetState> states) {
      final off = !enabled;
      final printed = selected && !off;
      final ink = off ? c.inkFaint : (printed ? c.onKey : c.ink);
      final soft = printed ? c.onKey.withValues(alpha: 0.78) : c.inkSoft;
      final sub = subtitle;
      final end = trailing;
      final row = Relief(
        ground: printed ? c.key : ground,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: sub == null ? 52 : 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: IconTheme.merge(
              data: IconThemeData(color: off ? c.inkFaint : soft, size: 20),
              // A trailing value takes what it needs up to two fifths of
              // the row, then wraps: at large text the row grows rather
              // than overflow. On a row too narrow for the text's size, it
              // goes under the title instead, so neither breaks mid-word.
              child: LayoutBuilder(
                builder: (context, box) {
                  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                  final under = end != null && box.maxWidth < 220 * scale;
                  final value = end == null
                      ? null
                      : relieved(
                          end,
                          theme.textTheme.body.copyWith(color: soft),
                          maxLines: 2,
                          textAlign: under ? TextAlign.start : TextAlign.end,
                        );
                  return Row(
                    children: [
                      if (leading != null) ...[leading!, const Gap(14)],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            relieved(
                              title,
                              theme.textTheme.body.copyWith(
                                color: ink,
                                fontVariations: const [
                                  FontVariation.weight(520),
                                ],
                              ),
                              maxLines: 2,
                            ),
                            if (sub != null)
                              relieved(
                                sub,
                                theme.textTheme.small.copyWith(
                                  color: off ? c.inkFaint : soft,
                                ),
                                maxLines: 2,
                              ),
                            if (value != null && under) ...[
                              const Gap(4),
                              value,
                            ],
                          ],
                        ),
                      ),
                      if (value != null && !under) ...[
                        const Gap(12),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth * 0.4,
                          ),
                          child: value,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      if (!printed) return row;
      return PrintedFace(radius: 12, child: row);
    }

    final tap = onTap;
    if (tap == null) return body(const {});
    return RawButton(
      onPressed: enabled ? tap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      builder: (context, states, _) => body(states),
    );
  }
}

/// A hairline between rows.
///
/// {@category Containers}
class PolariscopeDivider extends StatelessWidget {
  /// A line [indent] in from the start.
  const PolariscopeDivider({super.key, this.indent = 0, this.endIndent = 0});

  /// How far in from the start it begins.
  final double indent;

  /// How far in from the end it stops.
  final double endIndent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: PolariscopeTheme.of(context).colors.rule),
    ),
  );
}

/// A progress bar: a thin strip of plastic, the done part printed in the key
/// ink. With no [value] a short length sweeps along (still, with Reduce
/// Motion).
///
/// {@category Feedback}
class PolariscopeProgressBar extends StatefulWidget {
  /// A bar at [value] from 0 to 1, or busy with none.
  const PolariscopeProgressBar({super.key, this.value, this.semanticLabel});

  /// How much is done, 0 to 1; null while unknown.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  State<PolariscopeProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<PolariscopeProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PolariscopeProgressBar old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final busy =
        widget.value == null &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (busy && !_sweep.isAnimating) {
      _sweep.repeat();
    } else if (!busy && _sweep.isAnimating) {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      return LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _sweep,
          builder: (context, _) {
            final w = constraints.maxWidth;
            const h = 12.0;
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final f = details.fraction;
            final double head;
            final double tail;
            if (f != null) {
              tail = 0;
              head = (w - 12) * f.clamp(0.0, 1.0) + 6;
            } else {
              final t = _sweep.isAnimating ? _sweep.value : 0.5;
              head = 6 + (w - 12) * t;
              tail = (head - w * 0.3).clamp(0.0, w);
            }
            double x(double a) => rtl ? w - a : a;
            return SizedBox(
              width: w,
              height: h,
              child: Moulding(
                mould: Mould(
                  ground: groundOf(context),
                  radius: h / 2,
                  residual: 0.8,
                ),
                hover: false,
                enabled: false,
                child: CustomPaint(
                  painter: _BarPainter(
                    from: x(tail),
                    to: x(head),
                    color: c.key,
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
  );
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.from, required this.to, required this.color});

  final double from;
  final double to;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final a = from < to ? from : to;
    final b = from < to ? to : from;
    canvas.drawRRect(
      RRect.fromLTRBR(a + 3, y - 1.5, b, y + 1.5, const Radius.circular(1.5)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.from != from || old.to != to || old.color != color;
}
