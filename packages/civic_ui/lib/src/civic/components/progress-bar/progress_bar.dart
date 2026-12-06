import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// How far a task the reader is waiting on has come, in words and a bar:
/// its [label] over it ("Uploading proof of address"), a square-ended bar
/// in the action colour filling a track of the action's tint on a
/// hairline, and under
/// it how far in words ([valueLabel], or the share: "40%"). A new [value]
/// springs the bar to it. With no [value] it is a wait without a measure:
/// a block slides along the track (it stands still in the middle under
/// Reduce Motion), and [valueLabel] says what is happening.
///
/// It is for a wait the reader watches (a file going up); a page's own
/// steps are said in words (the page's caption), and the steps of a form
/// in a [CivicStepIndicator]. A screen reader hears a progress bar called
/// [label] (with [valueLabel]), at its share; without a measure, a wait.
///
/// Reads [CivicStyle]'s fill (the track), foreground (the bar), textStyle
/// (the label) and corners (or shape, the track's): its `style:`, then
/// [CivicThemeData.progressBarStyle].
///
/// ```dart
/// CivicProgressBar(
///   label: Text('Uploading proof of address'),
///   value: 0.4,
///   valueLabel: '2 of 5 pages uploaded',
/// )
/// ```
class CivicProgressBar extends StatelessWidget {
  /// A progress bar.
  const CivicProgressBar({
    super.key,
    required this.label,
    this.value,
    this.valueLabel,
    this.style,
  });

  /// What is under way, over the bar.
  final Widget label;

  /// How far, 0 to 1; null: a wait without a measure.
  final double? value;

  /// How far in words, under the bar; null: the share ("40%"), or nothing
  /// for a wait without a measure.
  final String? valueLabel;

  /// Overrides for this bar's look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CivicStyle? style;

  /// The bar's height.
  static const double thickness = 10;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.progressBarStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    final v = value?.clamp(0.0, 1.0);
    final share = v == null ? null : l.formatPercent(v);
    final under = valueLabel ?? share;
    final track = so.backgroundColor ?? t.secondaryFill;
    final bar = so.foregroundColor ?? t.action;
    final outline = civicShape(t, so, RawCorner.extraSmall);
    // A progress bar's share is a number from 0 to 100, as the platforms
    // read it; the words go with its name.
    final words = civicWordsOf(label) ?? '';
    final heard = valueLabel == null
        ? words
        : '$words${l.listSeparator}$valueLabel';
    // An app's size asks the bar's height and the whole part's width.
    final high = civicAsksSize(so)
        ? civicAskedSize(so, const Size(0, thickness)).height
        : thickness;
    final rule = so.side ?? BorderSide(color: t.rule);
    return civicWidthOf(
      so,
      Semantics(
        container: true,
        role: v == null
            ? SemanticsRole.loadingSpinner
            : SemanticsRole.progressBar,
        label: heard,
        value: v == null ? null : '${(v * 100).round()}',
        minValue: v == null ? null : '0',
        maxValue: v == null ? null : '100',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            civicText(
              label,
              text.label.copyWith(color: t.textPrimary).merge(so.textStyle),
            ),
            const SizedBox(height: CivicSpacing.s8),
            SizedBox(
              height: high,
              child: v == null
                  ? _Sliding(
                      track: track,
                      bar: bar,
                      rule: rule,
                      outline: outline,
                    )
                  : CivicSpringValue(
                      value: v,
                      role: CivicMotionRole.state,
                      builder: (context, at, _) => CustomPaint(
                        painter: _Bar(
                          from: 0,
                          to: at.clamp(0.0, 1.0),
                          track: track,
                          bar: bar,
                          rule: rule,
                          outline: outline,
                          rtl: Directionality.of(context) == TextDirection.rtl,
                        ),
                      ),
                    ),
            ),
            if (under != null) ...[
              const SizedBox(height: CivicSpacing.s8),
              Text(under, style: text.body.copyWith(color: t.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The block that slides along a track while there is no measure.
class _Sliding extends StatefulWidget {
  const _Sliding({
    required this.track,
    required this.bar,
    required this.rule,
    required this.outline,
  });

  final Color track;
  final Color bar;
  final BorderSide rule;
  final OutlinedBorder outline;

  @override
  State<_Sliding> createState() => _SlidingState();
}

class _SlidingState extends State<_Sliding>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (RawMotionPolicy.of(context).reduceMotion) {
      _run
        ..stop()
        ..value = 0.5;
    } else if (!_run.isAnimating) {
      _run.repeat();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _run,
      builder: (context, _) {
        // A third of the track, coming in at one end and going out at the
        // other; in the middle when it stands still.
        final at = Curves.easeInOut.transform(_run.value) * (4 / 3) - 1 / 3;
        return CustomPaint(
          painter: _Bar(
            from: at,
            to: at + 1 / 3,
            track: widget.track,
            bar: widget.bar,
            rule: widget.rule,
            outline: widget.outline,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
      },
    ),
  );
}

class _Bar extends CustomPainter {
  _Bar({
    required this.from,
    required this.to,
    required this.track,
    required this.bar,
    required this.rule,
    required this.outline,
    required this.rtl,
  });

  final double from;
  final double to;
  final Color track;
  final Color bar;
  final BorderSide rule;
  final OutlinedBorder outline;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
    canvas
      ..save()
      ..clipPath(outline.getOuterPath(whole, textDirection: direction))
      ..drawRect(whole, Paint()..color = track);
    final a = from.clamp(0.0, 1.0) * size.width;
    final b = to.clamp(0.0, 1.0) * size.width;
    if (b > a) {
      canvas.drawRect(
        rtl
            ? Rect.fromLTRB(size.width - b, 0, size.width - a, size.height)
            : Rect.fromLTRB(a, 0, b, size.height),
        Paint()..color = bar,
      );
    }
    canvas.restore();
    // The track's end, on a hairline, so its whole length shows.
    outline.copyWith(side: rule).paint(canvas, whole, textDirection: direction);
  }

  @override
  bool shouldRepaint(_Bar old) =>
      old.from != from ||
      old.to != to ||
      old.track != track ||
      old.bar != bar ||
      old.rule != rule ||
      old.outline != outline ||
      old.rtl != rtl;
}
