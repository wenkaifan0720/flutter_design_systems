import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/item.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/stress.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'charts.dart' show polariscopeSeriesInk;
import 'common.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// What a tag, a badge, a banner or a status means, which gives it its colour.
///
/// {@category Feedback}
enum PolariscopeTone {
  /// Nothing special: grey.
  neutral,

  /// For information.
  info,

  /// Good or done.
  success,

  /// Something to watch.
  warning,

  /// An error, or something that destroys.
  danger,
}

/// The colour of [tone] in [c].
Color _toneInk(PolariscopeColors c, PolariscopeTone tone) => switch (tone) {
  PolariscopeTone.neutral => c.inkSoft,
  PolariscopeTone.info => c.info,
  PolariscopeTone.success => c.success,
  PolariscopeTone.warning => c.warning,
  PolariscopeTone.danger => c.danger,
};

/// A text colour that can be read on [ink].
Color _onInk(PolariscopeColors c, Color ink) =>
    ink.computeLuminance() > 0.4 ? const Color(0xFF0B0F17) : c.onDanger;

PolariscopeIconData _toneIcon(PolariscopeTone tone) => switch (tone) {
  PolariscopeTone.neutral || PolariscopeTone.info => PolariscopeIcons.info,
  PolariscopeTone.success => PolariscopeIcons.success,
  PolariscopeTone.warning => PolariscopeIcons.warning,
  PolariscopeTone.danger => PolariscopeIcons.error,
};

/// A number or a dot, at the corner of [child] or alone, such as the count of
/// unread messages.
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
  /// A badge with [label], or a dot when it is null.
  const PolariscopeBadge({
    super.key,
    this.label,
    this.child,
    this.tone = PolariscopeTone.danger,
    this.semanticLabel,
    this.style,
  });

  /// The text, such as a count; null shows a dot.
  final String? label;

  /// What it is on; null shows the badge alone.
  final Widget? child;

  /// What it means, which gives it its colour.
  final PolariscopeTone tone;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.badgeStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` replaces the colour of the [tone].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).badgeStyle],
    _build,
    ground: DressedGround.face,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.badgeStyle], const {});
    final ink =
        look.backgroundColor ??
        (tone == PolariscopeTone.neutral ? c.key : _toneInk(c, tone));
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
                  borderRadius: BorderRadius.circular(roundEnd(theme, 10)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      words,
                      maxLines: 1,
                      style: theme.textTheme.caption.copyWith(
                        color: look.foregroundColor ?? _onInk(c, ink),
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
        AppContent(child: marked),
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

/// A small label, such as a status or a category.
///
/// ```dart
/// const PolariscopeTag(label: 'Due today', tone: PolariscopeTone.warning)
/// ```
///
/// {@category Feedback}
class PolariscopeTag extends StatelessWidget {
  /// A tag with [label].
  const PolariscopeTag({
    super.key,
    required this.label,
    this.tone = PolariscopeTone.neutral,
    this.icon,
    this.onDeleted,
    this.style,
  });

  /// The label.
  final String label;

  /// Its colour.
  final PolariscopeTone tone;

  /// An icon in place of the dot of the [tone].
  final Widget? icon;

  /// Called when its remove button is pressed; null shows none.
  final VoidCallback? onDeleted;

  /// Its style, over [PolariscopeThemeData.tagStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, PolariscopeTheme.of(context).tagStyle], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final ink = _toneInk(c, tone);
    final delete = onDeleted;
    final mark = icon;
    return Moulding(
      kind: PolariscopeTag,
      mould: Mould(
        ground: groundOf(context),
        radius: cornerOf(theme, 9),
        residual: 0.8,
      ),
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

/// A message on a page, with an icon for its [tone].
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
  /// A banner with [message].
  const PolariscopeBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = PolariscopeTone.info,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The message, usually a [Text].
  final Widget message;

  /// The title.
  final Widget? title;

  /// What it means, which gives it its colour.
  final PolariscopeTone tone;

  /// The icon; the tone's when null.
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Called when its close button is pressed; null shows none.
  final VoidCallback? onDismiss;

  /// Its style, over [PolariscopeThemeData.bannerStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).bannerStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppContent.all(actions),
                      ),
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

/// A page or a card without content, such as an empty list or an error: it says
/// why, and what the user can do.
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
  /// A status view with [title].
  const PolariscopeStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in short, usually a [Text].
  final Widget title;

  /// More about it, and what to do.
  final Widget? message;

  /// The icon; that of the [tone] when null.
  final Widget? icon;

  /// What the status means, which gives the icon its colour; null uses the soft
  /// text colour.
  final PolariscopeTone? tone;

  /// The buttons, in order.
  final List<Widget> actions;

  /// Whether it is smaller, such as for a card.
  final bool compact;

  /// Its style, over [PolariscopeThemeData.statusViewStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).statusViewStyle,
  ], _build);

  Widget _build(BuildContext context) {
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
                children: AppContent.all(actions),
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

/// A round loading indicator, for work that takes an unknown time.
///
/// {@category Feedback}
class PolariscopeSpinner extends StatelessWidget {
  /// A spinner [size] across.
  const PolariscopeSpinner({
    super.key,
    this.size = 28,
    this.semanticLabel,
    this.style,
  });

  /// Its width and height.
  final double size;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.spinnerStyle].
  ///
  /// Uses [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).spinnerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final s = size;
    final band = math.max(4.0, s * 0.2);
    final mid = s / 2 - band / 2;
    return RawProgress(
      semanticLabel: semanticLabel,
      builder: (context, _) => SizedBox.square(
        dimension: s,
        child: RawLoopBuilder(
          time: const Duration(milliseconds: 1100),
          running: !rawReduceMotionOf(context),
          across: s,
          builder: (context, turn, _) {
            final a = -math.pi / 2 + turn * 2 * math.pi;
            final at = Offset(
              s / 2 + mid * math.cos(a),
              s / 2 + mid * math.sin(a),
            );
            return Moulding(
              kind: PolariscopeSpinner,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size));
  }
}

/// A placeholder for content that is loading.
///
/// {@category Feedback}
class PolariscopeSkeleton extends StatelessWidget {
  /// A placeholder of [width] by [height].
  const PolariscopeSkeleton({
    super.key,
    this.width,
    this.height = 12,
    this.semanticLabel,
    this.style,
  }) : circle = false;

  /// A round placeholder, [height] across, such as for an avatar.
  const PolariscopeSkeleton.circle({
    super.key,
    this.height = 40,
    this.semanticLabel,
    this.style,
  }) : width = height,
       circle = true;

  /// The width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// The height.
  final double height;

  /// Whether it is round.
  final bool circle;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.skeletonStyle].
  ///
  /// Uses [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).skeletonStyle,
  ], _build);

  Widget _build(BuildContext context) => Semantics(
    label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    excludeSemantics: true,
    child: LimitedBox(
      maxWidth: width ?? 160,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: Moulding(
          kind: PolariscopeSkeleton,
          mould: Mould(
            ground: groundOf(context),
            radius: circle
                ? height / 2
                : math.min(
                    height / 2,
                    cornerOf(PolariscopeTheme.of(context), 8),
                  ),
            residual: 0.6,
          ),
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

/// A bar for a value in a known range, such as the used storage.
///
/// With [low], [high] and [optimum] its colour says whether the value is good.
/// For the progress of a task, use a [PolariscopeProgressBar].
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
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       assert(min < max);

  /// A meter of several [parts], each in its own colour, with a line for each
  /// below.
  ///
  /// The pointer, a tap or the arrow keys pick a part.
  ///
  /// ```dart
  /// PolariscopeMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], semanticLabel: 'Storage', total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const PolariscopeMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The parts; null for a meter with one [value].
  final List<RawMeterPart>? parts;

  /// The value of the whole. When it is null or less than the sum of the
  /// [parts], the sum is the whole.
  final double? total;

  /// The label for what is left of [total], such as "Free"; null for none.
  final String? freeLabel;

  /// Writes one of the values in [parts], such as with a unit; as a plain
  /// number when null.
  final String Function(double value)? formatValue;

  /// Whether the names and values of [parts] are listed below the bar.
  final bool legend;

  /// Called with the index of the picked part, which is the length of [parts]
  /// for what is left, and with null when none is picked.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Below this the value is low; null for no such limit.
  final double? low;

  /// Above this the value is high; null for no such limit.
  final double? high;

  /// The best value. It decides whether low or high is good.
  final double? optimum;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader; a percentage when null.
  final String? semanticValue;

  /// Its style, over [PolariscopeThemeData.meterStyle].
  ///
  /// Uses [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// It doesn't change the colours of the [parts].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).meterStyle,
  ], _build);

  Widget _build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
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
      ..add(DoubleProperty('max', max))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'));
  }
}

// A meter of several parts: the strip with each part printed on it, and a line
// for each.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final PolariscopeMeter meter;

  static const double _strip = 18, _inset = 4;

  Color _inkOf(PolariscopeColors c, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? polariscopeSeriesInk(c, i);

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: RawMotion.timed(
        duration: theme.motion.release,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the strip itself.
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                height: _strip,
                child: LayoutBuilder(
                  builder: (context, box) =>
                      _printed(context, details, box.maxWidth),
                ),
              ),
            ),
          ),
          if (meter.legend) ...[const Gap(4), _legend(context, details)],
        ],
      ),
    );
  }

  Widget _printed(
    BuildContext context,
    RawPartsMeterDetails details,
    double width,
  ) {
    final c = PolariscopeTheme.of(context).colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final room = width - 2 * _inset;
    final runs = <(double, double)>[];
    var from = 0.0;
    for (final part in details.parts) {
      final end = part.share <= 0
          ? from
          : math.min(
              room,
              math.max(from + 6, (part.start + part.share) * room),
            );
      runs.add((from, end));
      from = end;
    }
    final active = details.active;
    final (a, b) = switch (active) {
      null => (0.0, 0.0),
      final i when i < runs.length => runs[i],
      _ => (from, room),
    };
    final along = _inset + (a + b) / 2;
    return Moulding(
      kind: PolariscopeMeter,
      mould: Mould(
        ground: groundOf(context),
        radius: _strip / 2,
        residual: 0.8,
        // The part picked is where the strip is pressed.
        loads: [
          if (active != null)
            PolariscopeLoad(
              Offset(rtl ? width - along : along, _strip / 2),
              0.85,
              9,
            ),
        ],
      ),
      focused: focusedIn(details.states),
      child: Stack(
        children: [
          for (final (i, (start, end)) in runs.indexed)
            if (end > start)
              PositionedDirectional(
                start: _inset + start,
                width: math.max(2, end - start - 2),
                top: _inset,
                bottom: _inset,
                child: AnimatedOpacity(
                  opacity: active == null || active == i ? 1 : 0.4,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _inkOf(c, details, i),
                      borderRadius: BorderRadiusDirectional.horizontal(
                        start: Radius.circular(
                          i == 0 ? _strip / 2 - _inset : 2,
                        ),
                        end: Radius.circular(
                          end >= room - 1 ? _strip / 2 - _inset : 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, RawPartsMeterDetails details) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final all = [...details.parts, ?details.free];
    final dot = scaler.scale(10);
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: MouldedItem(
          states: {
            if (picked && focusedIn(details.states)) WidgetState.focused,
          },
          hovered: picked,
          radius: cornerOf(theme, 10),
          inset: 0,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                36,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: dot,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: free ? null : _inkOf(c, details, i),
                        // What is free is left clear, as on the strip.
                        border: free ? Border.all(color: c.inkFaint) : null,
                      ),
                    ),
                  ),
                  const Gap(10),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        ReliefText(all[i].label, style: theme.textTheme.body),
                        ReliefText(
                          all[i].valueText,
                          style: theme.textTheme.body.copyWith(
                            color: c.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // The rows' plates reach past the strip at both sides, so that their
        // marks and values stand in line with its ends.
        const gap = 4.0, past = 10.0;
        final wide = box.maxWidth + 2 * past;
        final two = wide >= scaler.scale(202) * 2 + gap;
        final across = two ? (wide - gap) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: row(i)),
            ],
          ),
        );
      },
    );
  }
}

/// The filled part of a meter.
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

/// A list that is loaded again when the user pulls it down at its top.
///
/// {@category Feedback}
class PolariscopeRefreshIndicator extends StatelessWidget {
  /// A list that calls [onRefresh].
  const PolariscopeRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Loads the list again. The indicator is shown until the `Future` completes.
  final Future<void> Function() onRefresh;

  /// The list.
  final Widget child;

  /// The name of the action for a screen reader.
  final String? refreshLabel;

  /// Its style, over [PolariscopeThemeData.refreshStyle].
  ///
  /// Uses `backgroundColor`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).refreshStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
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
      child: AppContent(child: child),
    );
  }
}
