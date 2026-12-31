/// Banners, placeholders for content that loads, and pages that are empty, have
/// failed or are done.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../parts/corners.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/filled_card_tokens.g.dart';
import '../motion.dart';
import '../shape.dart';
import '../spacing.dart';
import '../strings.dart';
import '../theme.dart';
import 'buttons.dart';
import 'loading.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../glyphs.dart';

// ---------------------------------------------------------------------------
// Banner
// ---------------------------------------------------------------------------

/// What a banner or a tag means, which gives it its colour.
enum ExpressiveTone {
  /// Nothing special: grey.
  neutral,

  /// New or current: the theme's main colour.
  primary,

  /// Something went wrong.
  error,

  /// Something went well.
  success,

  /// Something needs attention.
  warning,
}

/// A button of an [ExpressiveBanner].
@immutable
class ExpressiveBannerAction {
  /// A button with [label].
  const ExpressiveBannerAction(this.label, {required this.onPressed});

  /// The label.
  final Widget label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;
}

/// A message that stays on the page until the user has dealt with it, such as
/// "You are offline".
///
/// ```dart
/// ExpressiveBanner(icon: const Icon(ExpressiveSymbols.wifi), title: const Text('You are offline'), message: const Text('Changes will sync when you reconnect.'), actions: [ExpressiveBannerAction(const Text('Retry'), onPressed: retry)])
/// ```
class ExpressiveBanner extends StatelessWidget {
  /// A banner with [message].
  const ExpressiveBanner({
    required this.message,
    this.title,
    this.icon,
    this.actions = const <ExpressiveBannerAction>[],
    this.tone = ExpressiveTone.neutral,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.bannerTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The message.
  final Widget message;

  /// The title above the message; null for none.
  final Widget? title;

  /// An icon at the start; null for none.
  final Widget? icon;

  /// The buttons below the text.
  final List<ExpressiveBannerAction> actions;

  /// What it means, which gives it its colour.
  final ExpressiveTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final (container, content) = switch (tone) {
      ExpressiveTone.neutral => (
        c.role(ExpressiveFilledCardTokens.containerColor),
        c.onSurface,
      ),
      ExpressiveTone.primary => (c.secondaryContainer, c.onSecondaryContainer),
      ExpressiveTone.error => (c.errorContainer, c.onErrorContainer),
      ExpressiveTone.success => (
        t.status.success.container,
        t.status.success.onContainer,
      ),
      ExpressiveTone.warning => (
        t.status.warning.container,
        t.status.warning.onContainer,
      ),
    };
    final glyph = icon;
    final heading = title;
    final states = <WidgetState>{
      if (tone == ExpressiveTone.error) WidgetState.error,
    };
    final resolved = t.bannerTheme.layeredUnder(style);
    final ink = resolved.foregroundColor?.resolve(states) ?? content;
    final textStyle = resolved.textStyle?.resolve(states);
    final frame = t.shapes.of(ExpressiveFilledCardTokens.containerShape);
    final gap = t.density
        .padding(const EdgeInsets.all(ExpressiveSpacing.s8))
        .bottom;
    final actionShape = ExpressiveCornerBorder.all(
      ExpressiveCornerSize.dp(
        (frame.bottomEnd.dp - gap).clamp(0.0, double.infinity),
      ),
    );
    final pull = actions.isEmpty || resolved.padding?.resolve(states) != null
        ? 0.0
        : (ExpressiveSpacing.s16 - gap).clamp(0.0, ExpressiveSpacing.s16);
    final actionStyle = ExpressiveComponentThemeData(
      shape: WidgetStatePropertyAll(actionShape),
      minimumSize: WidgetStatePropertyAll(
        Size(
          t.density.width(ExpressiveButtonBehavior.minWidth, minimum: 0),
          ExpressiveHostBehavior.minimumInteractiveComponentSize,
        ),
      ),
    ).layeredUnder(t.buttonTheme.layeredUnder(t.textButtonTheme));
    return Semantics(
      container: true,
      child: ExpressiveSurface(
        style: style,
        componentStyle: t.bannerTheme,
        states: states,
        color: container,
        contentColor: ink,
        shape: frame,
        // The actions stand [gap] from the card's end, concentric with its
        // corner, and the words 16dp from it: the end padding is the
        // actions', and the words take the rest. A screen reader's box and
        // the touch target are the whole button, inside the card.
        padding: EdgeInsetsDirectional.fromSTEB(
          ExpressiveSpacing.s16,
          ExpressiveSpacing.s16,
          ExpressiveSpacing.s16 - pull,
          ExpressiveSpacing.s8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: EdgeInsetsDirectional.only(end: pull),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (glyph != null) ...<Widget>[
                    expressiveIconChild(
                      glyph,
                      size:
                          resolved.iconSize?.resolve(states) ??
                          ExpressiveSpacing.s24,
                      color: ink,
                    ),
                    const SizedBox(width: ExpressiveSpacing.s16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (heading != null) ...<Widget>[
                          expressiveTextChild(
                            heading,
                            style: t.type.titleMedium
                                .merge(textStyle)
                                .copyWith(color: ink),
                          ),
                          const SizedBox(height: ExpressiveSpacing.s4),
                        ],
                        expressiveTextChild(
                          message,
                          style: t.type.bodyMedium
                              .merge(textStyle)
                              .copyWith(
                                color:
                                    resolved.foregroundColor?.resolve(states) ??
                                    (tone == ExpressiveTone.neutral
                                        ? c.onSurfaceVariant
                                        : content),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (actions.isEmpty)
              const SizedBox(height: ExpressiveSpacing.s8)
            else
              Padding(
                padding: const EdgeInsets.only(top: ExpressiveSpacing.s8),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: ExpressiveSpacing.s8,
                  children: <Widget>[
                    // A toned banner's actions are written in its content
                    // colour: `primary` keeps no contrast with the tone's
                    // container.
                    for (final action in actions)
                      ExpressiveTextButton(
                        style: actionStyle,
                        onPressed: action.onPressed,
                        child: tone == ExpressiveTone.neutral
                            ? action.label
                            : DefaultTextStyle.merge(
                                style: TextStyle(color: ink),
                                child: action.label,
                              ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        IterableProperty<ExpressiveBannerAction>(
          'actions',
          actions,
          defaultValue: const <ExpressiveBannerAction>[],
        ),
      )
      ..add(
        EnumProperty<ExpressiveTone>(
          'tone',
          tone,
          defaultValue: ExpressiveTone.neutral,
        ),
      );
  }
}

// ---------------------------------------------------------------------------
// Skeleton
// ---------------------------------------------------------------------------

/// A placeholder for content that is loading: a block, a circle or lines of
/// text.
///
/// A screen reader doesn't read it, so say elsewhere that the page is loading.
///
/// ```dart
/// ExpressiveSkeleton.text(lines: 2)
/// ```
class ExpressiveSkeleton extends StatelessWidget {
  /// A block of [width] by [height].
  const ExpressiveSkeleton({
    this.width,
    required this.height,
    this.corner = ExpressiveCorner.large,
    this.style,
    super.key,
  }) : lines = 0,
       circle = false,
       textStyle = null;

  /// A circle with a width of [size].
  const ExpressiveSkeleton.circle({required double size, this.style, super.key})
    : width = size,
      height = size,
      corner = ExpressiveCorner.full,
      lines = 0,
      circle = true,
      textStyle = null;

  /// A number of [lines] of text.
  const ExpressiveSkeleton.text({
    this.lines = 3,
    this.textStyle,
    this.style,
    super.key,
  }) : assert(lines > 0),
       width = null,
       height = null,
       corner = ExpressiveCorner.full,
       circle = false;

  /// The width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// The height.
  final double? height;

  /// The corners of a block.
  final ExpressiveCorner corner;

  /// How many lines there are; 0 for a block or a circle.
  final int lines;

  /// Whether it is a circle.
  final bool circle;

  /// The style of the text it stands for, which sets the height of a line.
  final TextStyle? textStyle;

  /// Its style, over [ExpressiveThemeData.skeletonTheme].
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final visual = t.skeletonTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final shape = expressiveOutline(
      t,
      visual,
      states,
      circle ? const CircleBorder() : t.shapes.corner(corner),
    );
    Widget bone(double? w, double h) => SizedBox(
      width:
          w?.clamp(
            visual.minimumSize?.resolve(states)?.width ?? 0,
            double.infinity,
          ) ??
          double.infinity,
      height: h.clamp(
        visual.minimumSize?.resolve(states)?.height ?? 0,
        double.infinity,
      ),
      child: ExpressiveSurface(
        componentStyle: visual,
        shape: shape,
        color: t.colors.secondaryContainer,
        child: const SizedBox.expand(),
      ),
    );
    final Widget body;
    if (lines == 0) {
      body = bone(width, height!);
    } else {
      final text = (textStyle ?? t.type.bodyMedium).merge(
        visual.textStyle?.resolve(states),
      );
      final scaler = MediaQuery.textScalerOf(context);
      final size = scaler.scale(text.fontSize ?? ExpressiveSpacing.s14);
      final line = size * (text.height ?? 1);
      // Each bar sits in its line's box, the leading split above and below.
      final leading = (line - size) / 2;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < lines; i++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: leading),
              child: i == lines - 1 && lines > 1
                  ? FractionallySizedBox(
                      widthFactor: _lastLine,
                      child: bone(null, size),
                    )
                  : bone(null, size),
            ),
        ],
      );
    }
    return ExcludeSemantics(
      child: _Pulse(
        child: LimitedBox(maxWidth: width ?? 160, child: body),
      ),
    );
  }

  /// How long the last line is, as a part of the width.
  static const _lastLine = 0.6;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveCorner>(
          'corner',
          corner,
          defaultValue: ExpressiveCorner.large,
        ),
      )
      ..add(IntProperty('lines', lines, defaultValue: 3))
      ..add(DiagnosticsProperty<bool>('circle', circle))
      ..add(
        DiagnosticsProperty<TextStyle?>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Fades the placeholder out and in while it is shown.
class _Pulse extends StatelessWidget {
  const _Pulse({required this.child});

  final Widget child;

  /// The least opacity.
  static const double _dim = 0.5;

  /// The way from full to [_dim] on [spring], and the time it takes.
  static (Simulation, double) _swing(SpringDescription spring) {
    final way = rawSpringSimulation(spring, from: 1, to: _dim, velocity: 0);
    var seconds = 0.0;
    while (!way.isDone(seconds) && seconds < 10) {
      seconds += 0.001;
    }
    return (way, seconds);
  }

  @override
  Widget build(BuildContext context) {
    final motion = ExpressiveMotion.of(context);
    final still = motion.reduceMotion;
    final (way, seconds) = _swing(motion.slowEffects);
    return RawLoopBuilder(
      time: Duration(microseconds: (seconds * 2e6).round()),
      running: !still,
      builder: (context, turn, child) => Opacity(
        opacity: switch (turn) {
          _ when still => 1,
          < 0.5 => way.x(turn * 2 * seconds),
          _ => 1 + _dim - way.x((turn * 2 - 1) * seconds),
        },
        child: child,
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Screen states
// ---------------------------------------------------------------------------

/// An icon, a title, a text and a button in the middle of a page.
class _CentredState extends StatelessWidget {
  const _CentredState({
    this.lead,
    required this.title,
    this.message,
    this.action,
    this.announce = false,
    this.style,
    this.states = const <WidgetState>{},
  });

  /// What is above the title; null for nothing.
  final Widget? lead;
  final Widget title;
  final Widget? message;
  final Widget? action;
  final bool announce;
  final ExpressiveComponentThemeData? style;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final text = message;
    final button = action;
    final visual = t.statusViewTheme.layeredUnder(style);
    final ink = visual.foregroundColor?.resolve(states);
    final typography = visual.textStyle?.resolve(states);
    return Semantics(
      container: true,
      liveRegion: announce,
      child: Center(
        child: ExpressiveSurface(
          componentStyle: visual,
          states: states,
          clipBehavior: visual.outlineIn(t, states) == null
              ? Clip.none
              : Clip.antiAlias,
          shape: t.shapes.none,
          color: expressiveTransparent,
          padding: const EdgeInsets.all(ExpressiveSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (lead case final lead?) ...<Widget>[
                lead,
                const SizedBox(height: ExpressiveSpacing.s16),
              ],
              _BalancedText(
                title,
                style: t.type.titleLarge
                    .merge(typography)
                    .copyWith(color: ink ?? t.colors.onSurface),
              ),
              if (text != null) ...<Widget>[
                const SizedBox(height: ExpressiveSpacing.s8),
                _BalancedText(
                  text,
                  style: t.type.bodyMedium
                      .merge(typography)
                      .copyWith(color: ink ?? t.colors.onSurfaceVariant),
                ),
              ],
              if (button != null) ...<Widget>[
                const SizedBox(height: ExpressiveSpacing.s24),
                button,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A text in the middle whose lines are about the same length.
class _BalancedText extends StatelessWidget {
  const _BalancedText(this.text, {required this.style});

  final Widget text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final plain = expressiveTextChild(
      text,
      textAlign: TextAlign.center,
      style: style,
    );
    final words = text;
    if (words is! Text) return plain;
    return LayoutBuilder(
      builder: (context, constraints) =>
          _balanced(context, constraints, words, plain),
    );
  }

  Widget _balanced(
    BuildContext context,
    BoxConstraints constraints,
    Text words,
    Widget plain,
  ) {
    final full = constraints.maxWidth;
    if (!full.isFinite) return plain;
    final painter = TextPainter(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style
            .merge(style)
            .merge(words.style),
        children: [words.textSpan ?? TextSpan(text: words.data)],
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    int lines(double width) {
      painter.layout(maxWidth: width);
      return painter.computeLineMetrics().length;
    }

    final count = lines(full);
    if (count < 2) {
      painter.dispose();
      return plain;
    }
    // Bisect for the narrowest width that still sets [count] lines.
    var narrow = painter.minIntrinsicWidth.clamp(0.0, full).toDouble();
    var wide = full;
    while (wide - narrow > 1) {
      final mid = (narrow + wide) / 2;
      if (lines(mid) > count) {
        narrow = mid;
      } else {
        wide = mid;
      }
    }
    painter.dispose();
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: wide.ceilToDouble()),
      child: plain,
    );
  }
}

/// A page that is loading. A screen reader reads it when it appears.
///
/// ```dart
/// ExpressiveScaffold(body: ExpressiveLoadingState(message: Text('Loading plants')))
/// ```
class ExpressiveLoadingState extends StatelessWidget {
  /// A page that is loading.
  const ExpressiveLoadingState({this.message, this.style, super.key});

  /// Its style, over [ExpressiveThemeData.statusViewTheme].
  final ExpressiveComponentThemeData? style;

  /// The text; "Loading" in the app's language when null.
  final Widget? message;

  @override
  Widget build(BuildContext context) {
    final visual = context.expressiveTheme.statusViewTheme.layeredUnder(style);
    return _CentredState(
      style: style,
      lead: ExpressiveLoadingIndicator(
        contained: true,
        style: ExpressiveComponentThemeData(
          foregroundColor: visual.foregroundColor,
          iconSize: visual.iconSize,
        ),
      ),
      title: message ?? Text(ExpressiveLocalizations.of(context).loading),
      announce: true,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>('message', message, defaultValue: null),
      );
  }
}

/// A page that failed to load, with a button to try again. A screen reader
/// reads it when it appears.
///
/// ```dart
/// ExpressiveErrorState(title: const Text('Could not load'), message: const Text('Check your connection'), onRetry: reload)
/// ```
class ExpressiveErrorState extends StatelessWidget {
  /// A page with the error [title].
  const ExpressiveErrorState({
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.icon = const ExpressiveGlyph(RawGlyph.error),
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.statusViewTheme].
  final ExpressiveComponentThemeData? style;

  /// What went wrong.
  final Widget title;

  /// Why it went wrong, or what to do about it; null for none.
  final Widget? message;

  /// Called by the button to try again; null shows no button.
  final VoidCallback? onRetry;

  /// The label of the button; "Try again" in the app's language when null.
  final Widget? retryLabel;

  /// The icon; null for none.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final retry = onRetry;
    final glyph = icon;
    return _CentredState(
      style: style,
      states: const <WidgetState>{WidgetState.error},
      lead: glyph == null
          ? null
          : SizedBox(
              width: ExpressiveSpacing.s72,
              height: ExpressiveSpacing.s72,
              child: ExpressiveSurface(
                color: t.colors.errorContainer,
                shape: t.shapes.full,
                child: Center(
                  child: expressiveIconChild(
                    glyph,
                    size:
                        t.statusViewTheme.layeredUnder(style).iconSize?.resolve(
                          const <WidgetState>{WidgetState.error},
                        ) ??
                        ExpressiveSpacing.s32,
                    color:
                        t.statusViewTheme
                            .layeredUnder(style)
                            .foregroundColor
                            ?.resolve(const <WidgetState>{WidgetState.error}) ??
                        t.colors.onErrorContainer,
                  ),
                ),
              ),
            ),
      title: title,
      message: message,
      announce: true,
      action: retry == null
          ? null
          : LayoutBuilder(
              builder: (context, constraints) => Center(
                child: ExpressiveFilledButton.tonal(
                  icon:
                      constraints.maxWidth >=
                          ExpressiveSpacing.s72 + ExpressiveSpacing.s48
                      ? const Icon(ExpressiveSymbols.refresh)
                      : null,
                  onPressed: retry,
                  child:
                      retryLabel ??
                      Text(ExpressiveLocalizations.of(context).tryAgain),
                ),
              ),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<Widget>(
          'retryLabel',
          retryLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'icon',
          icon,
          defaultValue: const ExpressiveGlyph(RawGlyph.error),
        ),
      );
  }
}

/// A page with nothing in it yet, with an optional button to add something.
///
/// ```dart
/// ExpressiveEmptyState(icon: const Icon(ExpressiveSymbols.inbox), title: const Text('Nothing here yet'), actionLabel: const Text('Add one'), onAction: add)
/// ```
class ExpressiveEmptyState extends StatelessWidget {
  /// An empty page with [title].
  const ExpressiveEmptyState({
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.statusViewTheme].
  final ExpressiveComponentThemeData? style;

  /// The icon.
  final Widget icon;

  /// What is missing, such as "No habits yet".
  final Widget title;

  /// What to do about it; null for none.
  final Widget? body;

  /// The label of the button; null shows no button.
  final Widget? actionLabel;

  /// Called by the button; null disables it.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final label = actionLabel;
    return _CentredState(
      style: style,
      lead: SizedBox(
        width: ExpressiveSpacing.s72,
        height: ExpressiveSpacing.s72,
        child: ExpressiveSurface(
          color: t.colors.surfaceContainerHighest,
          shape: t.shapes.full,
          child: Center(
            child: expressiveIconChild(
              icon,
              size:
                  t.statusViewTheme
                      .layeredUnder(style)
                      .iconSize
                      ?.resolve(const <WidgetState>{}) ??
                  ExpressiveSpacing.s32,
              color:
                  t.statusViewTheme
                      .layeredUnder(style)
                      .foregroundColor
                      ?.resolve(const <WidgetState>{}) ??
                  t.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
      title: title,
      message: body,
      action: label == null
          ? null
          : ExpressiveFilledButton.tonal(onPressed: onAction, child: label),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction));
  }
}

/// A page that says that something is done, such as a payment. A screen reader
/// reads it when it appears.
///
/// ```dart
/// ExpressiveSuccessState(title: const Text('Table booked'), message: const Text('We sent the details to your inbox.'), actionLabel: const Text('Done'), onAction: close)
/// ```
class ExpressiveSuccessState extends StatelessWidget {
  /// A page with [title].
  const ExpressiveSuccessState({
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = const ExpressiveGlyph(RawGlyph.check),
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.statusViewTheme].
  final ExpressiveComponentThemeData? style;

  /// What is done.
  final Widget title;

  /// What happens next; null for none.
  final Widget? message;

  /// The label of the button; null shows no button.
  final Widget? actionLabel;

  /// Called by the button; null disables it.
  final VoidCallback? onAction;

  /// The icon.
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final label = actionLabel;
    return _CentredState(
      style: style,
      lead: SizedBox(
        width: ExpressiveSpacing.s72,
        height: ExpressiveSpacing.s72,
        child: ExpressiveSurface(
          color: t.colors.primaryContainer,
          shape: t.shapes.full,
          child: Center(
            child: expressiveIconChild(
              icon,
              size:
                  t.statusViewTheme
                      .layeredUnder(style)
                      .iconSize
                      ?.resolve(const <WidgetState>{}) ??
                  ExpressiveSpacing.s32,
              color:
                  t.statusViewTheme
                      .layeredUnder(style)
                      .foregroundColor
                      ?.resolve(const <WidgetState>{}) ??
                  t.colors.onPrimaryContainer,
            ),
          ),
        ),
      ),
      title: title,
      message: message,
      announce: true,
      action: label == null
          ? null
          : ExpressiveFilledButton.tonal(onPressed: onAction, child: label),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<Widget>(
          'icon',
          icon,
          defaultValue: const ExpressiveGlyph(RawGlyph.check),
        ),
      );
  }
}

/// What an [ExpressiveStatusView] shows.
enum ExpressiveStatus {
  /// It is loading.
  loading,

  /// It has failed.
  error,

  /// It is done.
  success,
}

/// A page that is loading, has failed or is done, in one widget.
///
/// It is the same as an [ExpressiveLoadingState], an [ExpressiveErrorState] or
/// an [ExpressiveSuccessState]. For an empty page use an
/// [ExpressiveEmptyState].
///
/// ```dart
/// ExpressiveStatusView.error(title: const Text('Could not load'), message: const Text('Check your connection'), onRetry: reload)
/// ```
class ExpressiveStatusView extends StatelessWidget {
  /// A page that is loading.
  const ExpressiveStatusView.loading({this.message, this.style, super.key})
    : status = ExpressiveStatus.loading,
      title = null,
      onRetry = null,
      retryLabel = null,
      actionLabel = null,
      onAction = null,
      icon = null;

  /// A page that has failed, with a button to try again when there is an
  /// [onRetry].
  const ExpressiveStatusView.error({
    required Widget this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.icon = const ExpressiveGlyph(RawGlyph.error),
    this.style,
    super.key,
  }) : status = ExpressiveStatus.error,
       actionLabel = null,
       onAction = null;

  /// A page that says that something is done, with a button when there is an
  /// [actionLabel].
  const ExpressiveStatusView.success({
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    Widget this.icon = const ExpressiveGlyph(RawGlyph.check),
    this.style,
    super.key,
  }) : status = ExpressiveStatus.success,
       onRetry = null,
       retryLabel = null;

  /// What it shows.
  final ExpressiveStatus status;

  /// The title; null while it is loading.
  final Widget? title;

  /// The text below the title, or what is loading.
  final Widget? message;

  /// Called by the button to try again; null shows no button.
  final VoidCallback? onRetry;

  /// The label of that button; "Try again" in the app's language when null.
  final Widget? retryLabel;

  /// The label of the button when something is done; null shows no button.
  final Widget? actionLabel;

  /// Called by that button; null disables it.
  final VoidCallback? onAction;

  /// The icon.
  final Widget? icon;

  /// Its style, over [ExpressiveThemeData.statusViewTheme].
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) => switch (status) {
    ExpressiveStatus.loading => ExpressiveLoadingState(
      message: message,
      style: style,
    ),
    ExpressiveStatus.error => ExpressiveErrorState(
      title: title!,
      message: message,
      onRetry: onRetry,
      retryLabel: retryLabel,
      icon: icon,
      style: style,
    ),
    ExpressiveStatus.success => ExpressiveSuccessState(
      title: title!,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      icon: icon!,
      style: style,
    ),
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ExpressiveStatus>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<Widget>(
          'retryLabel',
          retryLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<Widget>(
          'icon',
          icon,
          defaultValue: const ExpressiveGlyph(RawGlyph.error),
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
