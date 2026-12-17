import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/stress.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import '../material/merge.dart';

/// What a badge, a tag, a banner or a status says about its subject.
///
/// {@category Feedback}
enum PolariscopeTone {
  /// Nothing in particular.
  neutral,

  /// For information.
  info,

  /// Done, or well.
  success,

  /// Needs a look.
  warning,

  /// Failed, or about to destroy something.
  danger,
}

/// The ink of [tone] in [c].
Color _toneInk(PolariscopeColors c, PolariscopeTone tone) => switch (tone) {
  PolariscopeTone.neutral => c.inkSoft,
  PolariscopeTone.info => c.info,
  PolariscopeTone.success => c.success,
  PolariscopeTone.warning => c.warning,
  PolariscopeTone.danger => c.danger,
};

/// Words that read on [ink]: dark on a light ink, light on a dark one.
Color _onInk(PolariscopeColors c, Color ink) =>
    ink.computeLuminance() > 0.4 ? const Color(0xFF0B0F17) : c.onDanger;

PolariscopeIconData _toneIcon(PolariscopeTone tone) => switch (tone) {
  PolariscopeTone.neutral || PolariscopeTone.info => PolariscopeIcons.info,
  PolariscopeTone.success => PolariscopeIcons.success,
  PolariscopeTone.warning => PolariscopeIcons.warning,
  PolariscopeTone.danger => PolariscopeIcons.error,
};

/// A count or a dot printed in ink: on its own, or at the top end corner of
/// [child] (an icon's unread count).
///
/// ```dart
/// PolariscopeBadge(
///   label: '3',
///   semanticLabel: '3 unread',
///   child: const PolariscopeIcon(PolariscopeIcons.bell),
/// )
/// ```
///
/// {@category Feedback}
class PolariscopeBadge extends StatelessWidget {
  /// A badge reading [label] (a dot when null).
  const PolariscopeBadge({
    super.key,
    this.label,
    this.child,
    this.tone = PolariscopeTone.danger,
    this.semanticLabel,
  });

  /// Its words, short: a count. A dot when null.
  final String? label;

  /// What it marks; the badge alone when null.
  final Widget? child;

  /// Its ink.
  final PolariscopeTone tone;

  /// What a screen reader says for it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ink = tone == PolariscopeTone.neutral ? c.key : _toneInk(c, tone);
    final words = label;
    final mark = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: words == null
          ? SizedBox.square(
              dimension: 9,
              child: DecoratedBox(
                decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
              ),
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      words,
                      maxLines: 1,
                      style: theme.textTheme.caption.copyWith(
                        color: _onInk(c, ink),
                        fontVariations: const [FontVariation.weight(650)],
                        fontFeatures: const [FontFeature.tabularFigures()],
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
    final marked = child;
    if (marked == null) return mark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        marked,
        PositionedDirectional(
          top: words == null ? -1 : -8,
          end: words == null ? -1 : -10,
          child: mark,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(EnumProperty('tone', tone));
  }
}

/// A short label moulded as a small clear part: a status, a category. Its
/// [tone] marks it with a printed dot; [onDeleted] adds a remove cross.
///
/// ```dart
/// const PolariscopeTag(label: 'Due today', tone: PolariscopeTone.warning)
/// ```
///
/// {@category Feedback}
class PolariscopeTag extends StatelessWidget {
  /// A tag reading [label].
  const PolariscopeTag({
    super.key,
    required this.label,
    this.tone = PolariscopeTone.neutral,
    this.icon,
    this.onDeleted,
    this.merge,
  });

  /// Its words.
  final String label;

  /// Its dot's ink; no dot when neutral.
  final PolariscopeTone tone;

  /// An icon in place of the dot.
  final Widget? icon;

  /// Shows a remove cross that calls this.
  final VoidCallback? onDeleted;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ink = _toneInk(c, tone);
    final delete = onDeleted;
    final mark = icon;
    return Moulding(
      kind: PolariscopeTag,
      merge: merge,
      mould: Mould(ground: groundOf(context), radius: 9, residual: 0.8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            10,
            3,
            delete == null ? 10 : 2,
            3,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mark != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: ink, size: 15),
                  child: mark,
                ),
                const Gap(6),
              ] else if (tone != PolariscopeTone.neutral) ...[
                SizedBox.square(
                  dimension: 7,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const Gap(7),
              ],
              Flexible(
                child: ReliefText(
                  label,
                  style: theme.textTheme.small.copyWith(color: c.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (delete != null)
                PolariscopeIconButton(
                  flat: true,
                  small: true,
                  icon: const PolariscopeIcon(PolariscopeIcons.close, size: 14),
                  semanticLabel:
                      '${RawWidgetsLocalizations.of(context).deleteButtonTooltip}'
                      ' $label',
                  onPressed: delete,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(EnumProperty('tone', tone));
  }
}

/// A message across a page, on a plate: its [tone]'s icon, the [title] and
/// [message], [actions] at the end and a close key when [onDismiss] is
/// given.
///
/// ```dart
/// PolariscopeBanner(
///   tone: PolariscopeTone.warning,
///   title: const Text('Offline'),
///   message: const Text('Changes save when you reconnect.'),
///   onDismiss: () {},
/// )
/// ```
///
/// {@category Feedback}
class PolariscopeBanner extends StatelessWidget {
  /// A banner saying [message].
  const PolariscopeBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = PolariscopeTone.info,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.merge,
  });

  /// What it says.
  final Widget message;

  /// Its heading.
  final Widget? title;

  /// Its icon's ink, and the icon when [icon] is null.
  final PolariscopeTone tone;

  /// An icon in place of the tone's.
  final Widget? icon;

  /// Keys at its end.
  final List<Widget> actions;

  /// Shows a close key that calls this.
  final VoidCallback? onDismiss;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ink = _toneInk(c, tone);
    final head = title;
    final close = onDismiss;
    return Semantics(
      container: true,
      liveRegion: tone == PolariscopeTone.danger,
      child: Moulding(
        kind: PolariscopeBanner,
        merge: merge,
        mould: Mould(
          ground: c.raised,
          radius: theme.shapes.control,
          plate: true,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            16,
            12,
            close == null ? 16 : 6,
            12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: 20),
                  child: icon ?? PolariscopeIcon(_toneIcon(tone)),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (head != null)
                      relieved(
                        head,
                        theme.textTheme.label.copyWith(color: c.ink),
                      ),
                    relieved(
                      message,
                      (head == null
                              ? theme.textTheme.body
                              : theme.textTheme.small)
                          .copyWith(color: head == null ? c.ink : c.inkSoft),
                      maxLines: 4,
                    ),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: actions),
                    ],
                  ],
                ),
              ),
              if (close != null) ...[
                const Gap(4),
                PolariscopeIconButton(
                  flat: true,
                  small: true,
                  icon: const PolariscopeIcon(PolariscopeIcons.close),
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .closeButtonLabel,
                  onPressed: close,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty('tone', tone))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A page's state when it has nothing to show, or failed: an icon on a
/// moulded disc, a [title], a [message] and [actions], centred.
///
/// ```dart
/// PolariscopeStatusView(
///   icon: const PolariscopeIcon(PolariscopeIcons.list),
///   title: const Text('No tasks yet'),
///   message: const Text('Tasks you add show here.'),
///   actions: [
///     PolariscopeButton.primary(
///       onPressed: () {},
///       child: const Text('Add a task'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class PolariscopeStatusView extends StatelessWidget {
  /// A status titled [title].
  const PolariscopeStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.actions = const [],
    this.compact = false,
    this.merge,
  });

  /// What happened, short.
  final Widget title;

  /// More about it, and what to do.
  final Widget? message;

  /// The disc's icon; the tone's when null and [tone] is given.
  final Widget? icon;

  /// The icon's ink; soft ink when null.
  final PolariscopeTone? tone;

  /// Keys under the words.
  final List<Widget> actions;

  /// Smaller, for a card or a list.
  final bool compact;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final t = tone;
    final shown = icon ?? (t == null ? null : PolariscopeIcon(_toneIcon(t)));
    final disc = compact ? 52.0 : 76.0;
    final more = message;
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shown != null) ...[
              SizedBox.square(
                dimension: disc,
                child: Moulding(
                  kind: PolariscopeStatusView,
                  merge: merge,
                  mould: Mould(ground: groundOf(context), radius: disc / 2),
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: t == null ? c.inkSoft : _toneInk(c, t),
                        size: compact ? 24 : 32,
                        applyTextScaling: false,
                      ),
                      child: shown,
                    ),
                  ),
                ),
              ),
              SizedBox(height: compact ? 12 : 18),
            ],
            Semantics(
              header: true,
              child: relieved(
                title,
                (compact ? theme.textTheme.label : theme.textTheme.title)
                    .copyWith(color: c.ink),
                textAlign: TextAlign.center,
                maxLines: 3,
              ),
            ),
            if (more != null) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: relieved(
                  more,
                  theme.textTheme.body.copyWith(color: c.inkSoft),
                  textAlign: TextAlign.center,
                  maxLines: 6,
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              SizedBox(height: compact ? 14 : 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: actions,
              ),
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
      ..add(EnumProperty('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'));
  }
}

/// A moulded ring with a load running round it, so its fringes travel: work
/// under way for an unknown time. With Reduce Motion the load stands at the
/// top.
///
/// {@category Feedback}
class PolariscopeSpinner extends StatefulWidget {
  /// A spinner [size] across.
  const PolariscopeSpinner({
    super.key,
    this.size = 28,
    this.semanticLabel,
    this.merge,
  });

  /// Its diameter.
  final double size;

  /// What a screen reader says; the localized "loading" when null.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopeSpinner> createState() => _SpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size));
  }
}

class _SpinnerState extends State<PolariscopeSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final band = math.max(4.0, s * 0.2);
    final mid = s / 2 - band / 2;
    return RawProgress(
      semanticLabel: widget.semanticLabel,
      builder: (context, _) => SizedBox.square(
        dimension: s,
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) {
            final a = -math.pi / 2 + _turn.value * 2 * math.pi;
            final at = Offset(
              s / 2 + mid * math.cos(a),
              s / 2 + mid * math.sin(a),
            );
            return Moulding(
              kind: PolariscopeSpinner,
              merge: widget.merge,
              mould: Mould(
                ground: groundOf(context),
                shape: MouldShape.ring,
                radius: s / 2,
                ringInner: s / 2 - band,
                loads: [PolariscopeLoad(at, 0.9, band * 0.9)],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A placeholder for content still loading: clear plastic of the content's
/// shape, still (it costs no frames).
///
/// {@category Feedback}
class PolariscopeSkeleton extends StatelessWidget {
  /// A bar [height] tall, [width] wide (the room's width when null).
  const PolariscopeSkeleton({
    super.key,
    this.width,
    this.height = 12,
    this.semanticLabel,
    this.merge,
  }) : circle = false;

  /// A disc [height] across: an avatar's place.
  const PolariscopeSkeleton.circle({
    super.key,
    this.height = 40,
    this.semanticLabel,
    this.merge,
  }) : width = height,
       circle = true;

  /// Its width; the room's when null.
  final double? width;

  /// Its height.
  final double height;

  /// Whether it is a disc.
  final bool circle;

  /// What a screen reader says; the localized "loading" when null.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    excludeSemantics: true,
    child: SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: Moulding(
        kind: PolariscopeSkeleton,
        merge: merge,
        mould: Mould(
          ground: groundOf(context),
          radius: circle ? height / 2 : math.min(height / 2, 8),
          residual: 0.6,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('height', height))
      ..add(FlagProperty('circle', value: circle, ifTrue: 'circle'));
  }
}

/// A measure within a known range (storage used, a battery): a strip of
/// plastic with the value printed along it, in the success ink where the
/// value is good, the warning ink where it is not, the danger ink where it
/// is bad ([low], [high] and [optimum] say which is which).
///
/// ```dart
/// const PolariscopeMeter(value: 0.72, high: 0.8, semanticLabel: 'Storage')
/// ```
///
/// {@category Feedback}
class PolariscopeMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const PolariscopeMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
    this.merge,
  }) : assert(min < max);

  /// The measure.
  final double value;

  /// The range's least.
  final double min;

  /// The range's most.
  final double max;

  /// Under this the value is low.
  final double? low;

  /// Over this the value is high.
  final double? high;

  /// The best value: it says whether low or high is good.
  final double? optimum;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader says for the value; a percentage when null.
  final String? semanticValue;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return RawMeter(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      semanticLabel: semanticLabel,
      semanticValue: semanticValue,
      builder: (context, details) {
        final ink = switch (details.zone) {
          RawMeterZone.optimum => c.success,
          RawMeterZone.suboptimal => c.warning,
          RawMeterZone.critical => c.danger,
        };
        return SizedBox(
          height: 12,
          width: double.infinity,
          child: Moulding(
            kind: PolariscopeMeter,
            merge: merge,
            mould: Mould(ground: groundOf(context), radius: 6, residual: 0.8),
            child: CustomPaint(
              painter: _Fill(
                fraction: details.fraction,
                color: ink,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

/// The printed length of a meter.
class _Fill extends CustomPainter {
  _Fill({required this.fraction, required this.color, required this.rtl});

  final double fraction;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final w = (size.width - 6) * fraction.clamp(0.0, 1.0);
    if (w <= 0) return;
    final a = rtl ? size.width - 3 - w : 3.0;
    canvas.drawRRect(
      RRect.fromLTRBR(a, y - 3, a + w, y + 3, const Radius.circular(3)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Fill old) =>
      old.fraction != fraction || old.color != color || old.rtl != rtl;
}

/// Pull [child]'s list down past its top to refresh it: a raised disc comes
/// down with the pull, its arrow turning, and holds a spinner while
/// [onRefresh] runs.
///
/// {@category Feedback}
class PolariscopeRefreshIndicator extends StatelessWidget {
  /// [child] refreshed by [onRefresh].
  const PolariscopeRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.merge,
  });

  /// Refreshes the list; the spinner shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// What a screen reader calls the refresh action.
  final String? refreshLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: refreshLabel,
      triggerDistance: 96,
      restExtent: 64,
      indicatorBuilder: (context, details) => SizedBox(
        height: details.extent,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox.square(
                dimension: 40,
                child: Moulding(
                  kind: PolariscopeRefreshIndicator,
                  merge: merge,
                  mould: Mould(ground: c.raised, radius: 20, plate: true),
                  child: Center(
                    child: switch (details.mode) {
                      RawRefreshIndicatorMode.refresh =>
                        const PolariscopeSpinner(size: 22),
                      RawRefreshIndicatorMode.done => PolariscopeIcon(
                        PolariscopeIcons.check,
                        size: 18,
                        color: c.success,
                        applyTextScaling: false,
                      ),
                      _ => Transform.rotate(
                        angle: details.progress.clamp(0.0, 1.0) * math.pi,
                        child: PolariscopeIcon(
                          PolariscopeIcons.arrowDown,
                          size: 18,
                          applyTextScaling: false,
                          color: details.mode == RawRefreshIndicatorMode.armed
                              ? c.key
                              : c.inkSoft,
                        ),
                      ),
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
