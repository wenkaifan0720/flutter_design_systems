import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';

/// Minimal's three render states for a page that waits, fails or has
/// nothing to show. They share one centred, announced layout: the bare
/// glyph in its colour, a 15 px title, a quiet line, and at most one action
/// as a small bordered button — a status report in type, not an
/// illustration, with nothing drawn around the glyph.

/// A centered loading indicator with a screen-reader announcement.
/// The icon stays still under reduced motion.
///
/// ```dart
/// MinimalScaffold(body: MinimalLoadingState(message: Text('Loading habits')))
/// ```
class MinimalLoadingState extends StatelessWidget {
  /// A page's loading state, saying [message].
  const MinimalLoadingState({this.message, this.style, super.key});

  /// The line under the spinner; null says the localized "Loading".
  final Widget? message;

  /// The view's style, over `components.statusView` (in the `error` state
  /// for an error): `iconColor` and `iconSize` set the glyph (24, in its
  /// status's colour, unless given), `foreground` and `textStyle` the title's
  /// colour and text style, `padding` the space round it all (24 unless given), and
  /// `fill`, `side` (or `edge`), `shape`, `borderRadius`, `corners`,
  /// `shadows` and `depth` draw a panel behind it (none unless given),
  /// held by `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => _CenteredState(
    styles: [style, context.minimalTheme.components.statusView],
    icon: const MinimalGlyph(RawGlyph.busy),
    spin: true,
    title: message ?? Text(MinimalLocalizations.of(context).loading),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The centred, screen-reader-announced error state with an optional retry
/// — the error render state for any page that can fail.
///
/// ```dart
/// MinimalErrorState(title: Text('Could not sync'), message: Text('Check your connection and try again.'), onRetry: reload)
/// ```
class MinimalErrorState extends StatelessWidget {
  /// A page's error state, saying [title].
  const MinimalErrorState({
    required this.title,
    this.message,
    this.onRetry,
    this.style,
    super.key,
  });

  /// What went wrong.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// Tries again: a Retry button; null hides it.
  final VoidCallback? onRetry;

  /// The view's style, over `components.statusView` (in the `error` state
  /// for an error): `iconColor` and `iconSize` set the glyph (24, in its
  /// status's colour, unless given), `foreground` and `textStyle` the title's
  /// colour and text style, `padding` the space round it all (24 unless given), and
  /// `fill`, `side` (or `edge`), `shape`, `borderRadius`, `corners`,
  /// `shadows` and `depth` draw a panel behind it (none unless given),
  /// held by `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => _CenteredState(
    styles: [style, context.minimalTheme.components.statusView],
    icon: const MinimalGlyph(RawGlyph.error),
    destructive: true,
    title: title,
    message: message,
    action: onRetry == null
        ? null
        : MinimalButton(
            icon: const Icon(LucideIcons.rotateCw),
            variant: MinimalButtonVariant.secondary,
            size: MinimalButtonSize.small,
            onPressed: onRetry,
            child: Text(MinimalLocalizations.of(context).tryAgain),
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The centred empty state with an optional call to action — the empty
/// render state for any page that lists things.
///
/// ```dart
/// MinimalEmptyState(icon: Icon(LucideIcons.inbox), title: Text('No habits yet'), body: Text('Habits you add show up here.'), actionLabel: Text('New habit'), onAction: add)
/// ```
class MinimalEmptyState extends StatelessWidget {
  /// A page's empty state, saying [title].
  const MinimalEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.style,
  });

  /// Its glyph.
  final Widget icon;

  /// What is empty.
  final Widget title;

  /// What fills it.
  final Widget? body;

  /// What its button says.
  final Widget? actionLabel;

  /// Its button's press; null hides the button.
  final VoidCallback? onAction;

  /// The view's style, over `components.statusView` (in the `error` state
  /// for an error): `iconColor` and `iconSize` set the glyph (24, in its
  /// status's colour, unless given), `foreground` and `textStyle` the title's
  /// colour and text style, `padding` the space round it all (24 unless given), and
  /// `fill`, `side` (or `edge`), `shape`, `borderRadius`, `corners`,
  /// `shadows` and `depth` draw a panel behind it (none unless given),
  /// held by `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) => _CenteredState(
    styles: [style, context.minimalTheme.components.statusView],
    icon: icon,
    title: title,
    message: body,
    action: actionLabel == null
        ? null
        : MinimalButton(
            variant: MinimalButtonVariant.secondary,
            size: MinimalButtonSize.small,
            onPressed: onAction,
            child: actionLabel!,
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// What a [MinimalStatusView] reports.
enum MinimalStatusKind {
  /// Waiting for something.
  loading,

  /// Something failed.
  error,

  /// Something finished.
  success,

  /// Nothing here yet.
  empty,
}

/// One of a page's render states by name — waiting, failed, done or
/// empty — in the shared centred, announced layout: the bare glyph in its
/// colour, a 15 px title, a quiet line and at most one action.
/// The named constructors are the four; [MinimalLoadingState],
/// [MinimalErrorState] and [MinimalEmptyState] are the same views by
/// their older names.
///
/// ```dart
/// MinimalStatusView.success(title: Text('Invite sent'), message: Text('Ana will get an email in a minute.'), actionLabel: Text('Done'), onAction: close)
/// ```
class MinimalStatusView extends StatelessWidget {
  /// The loading state.
  const MinimalStatusView.loading({super.key, this.title, this.style})
    : status = MinimalStatusKind.loading,
      message = null,
      icon = null,
      actionLabel = null,
      onAction = null;

  /// The error state.
  const MinimalStatusView.error({
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : status = MinimalStatusKind.error,
       icon = null;

  /// The done state.
  const MinimalStatusView.success({
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : status = MinimalStatusKind.success,
       icon = null;

  /// The empty state.
  const MinimalStatusView.empty({
    super.key,
    required Widget this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : status = MinimalStatusKind.empty;

  /// Which of the four it is.
  final MinimalStatusKind status;

  /// The title; a loading view's null says the localized "Loading".
  final Widget? title;

  /// A line under its title.
  final Widget? message;

  /// An empty view's glyph; null takes an inbox.
  final Widget? icon;

  /// The one action's words; an error's null with [onAction] says "Try
  /// again".
  final Widget? actionLabel;

  /// Its button's press; null hides the button.
  final VoidCallback? onAction;

  /// The view's style, over `components.statusView` (in the `error` state
  /// for an error): `iconColor` and `iconSize` set the glyph (24, in its
  /// status's colour, unless given), `foreground` and `textStyle` the title's
  /// colour and text style, `padding` the space round it all (24 unless given), and
  /// `fill`, `side` (or `edge`), `shape`, `borderRadius`, `corners`,
  /// `shadows` and `depth` draw a panel behind it (none unless given),
  /// held by `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final l = MinimalLocalizations.of(context);
    final act = onAction;
    final words =
        actionLabel ??
        (status == MinimalStatusKind.error ? Text(l.tryAgain) : null);
    return _CenteredState(
      styles: [style, context.minimalTheme.components.statusView],
      icon: switch (status) {
        MinimalStatusKind.loading => const MinimalGlyph(RawGlyph.busy),
        MinimalStatusKind.error => const MinimalGlyph(RawGlyph.error),
        MinimalStatusKind.success => const MinimalGlyph(RawGlyph.success),
        MinimalStatusKind.empty => icon ?? const Icon(LucideIcons.inbox),
      },
      spin: status == MinimalStatusKind.loading,
      destructive: status == MinimalStatusKind.error,
      success: status == MinimalStatusKind.success,
      title: title ?? Text(l.loading),
      message: message,
      action: act == null || words == null
          ? null
          : MinimalButton(
              icon: status == MinimalStatusKind.error
                  ? const Icon(LucideIcons.rotateCw)
                  : null,
              variant: MinimalButtonVariant.secondary,
              size: MinimalButtonSize.small,
              onPressed: act,
              child: words,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MinimalStatusKind>('status', status))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction));
  }
}

class _CenteredState extends StatelessWidget {
  const _CenteredState({
    required this.styles,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.destructive = false,
    this.success = false,
    this.spin = false,
  });

  final List<MinimalStyle?> styles;
  final Widget icon;
  final bool spin;
  final Widget title;
  final Widget? message;
  final Widget? action;
  final bool destructive;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(styles, {if (destructive) WidgetState.error});
    final glyph = minimalGlyph(
      icon,
      size: so.iconSize ?? MinimalIconSize.i24,
      color:
          so.iconColor ??
          (destructive
              ? t.destructiveText
              : success
              ? t.successText
              : t.mutedForeground),
    );
    final layered = so.textStyle;
    final titleType = (layered == null ? t.h3 : t.h3.merge(layered)).copyWith(
      color: so.foregroundColor,
    );
    final rim = so.borderSide(null, t.hairline);
    final lift = so.lift(t, null);
    final panel =
        so.backgroundColor != null || rim != BorderSide.none || lift != null;
    Widget body = Padding(
      padding: so.paddingIn(context) ?? MinimalInsets.all24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (spin) _Spin(child: glyph) else glyph,
          const SizedBox.square(dimension: MinimalSpacing.s12),
          minimalText(title, textAlign: TextAlign.center, style: titleType),
          if (message != null) ...<Widget>[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: MinimalChromeMetrics.stateMeasure,
              ),
              child: minimalText(
                message!,
                textAlign: TextAlign.center,
                style: t.bodySmall.c(t.mutedForeground),
              ),
            ),
          ],
          if (action != null) ...<Widget>[
            const SizedBox.square(dimension: MinimalSpacing.s16),
            action!,
          ],
        ],
      ),
    );
    if (panel) {
      body = DecoratedBox(
        decoration: minimalFrame(
          so.outline(t, RawCorner.large),
          fill: so.backgroundColor,
          side: rim,
          shadows: lift,
        ),
        child: body,
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      child: Center(child: so.sized(body)),
    );
  }
}

/// A loading icon that rotates once per second and respects reduced motion.
class _Spin extends StatefulWidget {
  const _Spin({required this.child});

  final Widget child;

  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  // Run from build: iOS's Reduce Motion arrives as a build, not as a
  // change of dependencies.
  void _run() {
    if (context.minimalStill) {
      if (_turn.isAnimating || _turn.value != 0) {
        _turn
          ..stop()
          ..value = 0;
      }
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
    _run();
    return RotationTransition(turns: _turn, child: widget.child);
  }
}
