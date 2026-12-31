import 'dart:math' as math;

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

/// A page that is loading. A screen reader reads it when it appears.
///
/// ```dart
/// MinimalScaffold(body: MinimalLoadingState(message: Text('Loading habits')))
/// ```
class MinimalLoadingState extends StatelessWidget {
  /// A page that is loading and says [message].
  const MinimalLoadingState({this.message, this.style, super.key});

  /// The text under the icon; [MinimalLocalizations.loading] when null.
  final Widget? message;

  /// Its style, over [MinimalComponentThemes.statusView]. `foregroundColor` and
  /// `textStyle` are the title's. A `backgroundColor`, a `side` or `shadows`
  /// draws a card behind it.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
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

/// A page that failed to load, with a button to try again. A screen reader
/// reads it when it appears.
///
/// ```dart
/// MinimalErrorState(title: Text('Could not sync'), message: Text('Check your connection and try again.'), onRetry: reload)
/// ```
class MinimalErrorState extends StatelessWidget {
  /// A page with the error [title].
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

  /// Called by the button to try again; null leaves the button out.
  final VoidCallback? onRetry;

  /// Its style, over [MinimalComponentThemes.statusView], with
  /// [WidgetState.error]. `foregroundColor` and `textStyle` are the title's. A
  /// `backgroundColor`, a `side` or `shadows` draws a card behind it.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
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

/// A page with nothing in it yet, with an optional button to add something.
///
/// ```dart
/// MinimalEmptyState(icon: Icon(LucideIcons.inbox), title: Text('No habits yet'), body: Text('Habits you add show up here.'), actionLabel: Text('New habit'), onAction: add)
/// ```
class MinimalEmptyState extends StatelessWidget {
  /// An empty page titled [title].
  const MinimalEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// What is missing, such as "No habits yet".
  final Widget title;

  /// More text under the title, such as how something gets here.
  final Widget? body;

  /// The label of the button; null leaves the button out.
  final Widget? actionLabel;

  /// Called by the button; null disables it.
  final VoidCallback? onAction;

  /// Its style, over [MinimalComponentThemes.statusView]. `foregroundColor` and
  /// `textStyle` are the title's. A `backgroundColor`, a `side` or `shadows`
  /// draws a card behind it.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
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

/// What a [MinimalStatusView] shows.
enum MinimalStatusKind {
  /// Something is loading.
  loading,

  /// Something failed.
  error,

  /// Something is done.
  success,

  /// There is nothing yet.
  empty,
}

/// A page that is loading, failed, is done or is empty: an icon, a title and an
/// optional button.
///
/// [MinimalLoadingState], [MinimalErrorState] and [MinimalEmptyState] show
/// three of them under other names.
///
/// ```dart
/// MinimalStatusView.success(title: Text('Invite sent'), message: Text('Ana will get an email in a minute.'), actionLabel: Text('Done'), onAction: close)
/// ```
class MinimalStatusView extends StatelessWidget {
  /// A page that is loading.
  const MinimalStatusView.loading({super.key, this.title, this.style})
    : status = MinimalStatusKind.loading,
      message = null,
      icon = null,
      actionLabel = null,
      onAction = null;

  /// A page that failed.
  const MinimalStatusView.error({
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : status = MinimalStatusKind.error,
       icon = null;

  /// A page that says that something is done.
  const MinimalStatusView.success({
    super.key,
    required Widget this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : status = MinimalStatusKind.success,
       icon = null;

  /// A page with nothing in it yet.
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

  /// The title; only [MinimalStatusView.loading] can leave it out, and then
  /// says [MinimalLocalizations.loading].
  final Widget? title;

  /// More text under the title.
  final Widget? message;

  /// The icon of [MinimalStatusView.empty]; an inbox when null.
  final Widget? icon;

  /// The label of the button. When null, an error says
  /// [MinimalLocalizations.tryAgain] and the others have no button.
  final Widget? actionLabel;

  /// Called by the button; null leaves the button out.
  final VoidCallback? onAction;

  /// Its style, over [MinimalComponentThemes.statusView], with
  /// [WidgetState.error] for an error. `foregroundColor` and `textStyle` are
  /// the title's. A `backgroundColor`, a `side` or `shadows` draws a card
  /// behind it.
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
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

/// An icon that turns, unless motion is reduced.
class _Spin extends StatelessWidget {
  const _Spin({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = context.minimalStill;
    return RawLoopBuilder(
      time: const Duration(seconds: 1),
      running: !still,
      builder: (context, turn, child) => Transform.rotate(
        angle: (still ? 0 : turn) * 2 * math.pi,
        child: child,
      ),
      child: child,
    );
  }
}
