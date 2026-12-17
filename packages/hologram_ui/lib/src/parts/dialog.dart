import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../app.dart';
import '../material/light.dart';
import '../material/surface.dart';
import '../theme/merge.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far the raised surface below it has materialised: a dialog's or a
/// sheet's route gives its animation here, and the surface's panel builds
/// by it.
///
/// Read it with [maybeOf]: null outside a materialising piece. An app's own
/// route publishes itself with one round what it shows, and a
/// [HologramDialog] in it builds with its animation:
///
/// ```dart
/// HologramMaterialize(animation: animation, child: HologramDialog(title: const Text('Saved')))
/// ```
///
/// A part chooses whether to build with it ([HologramMerge],
/// [HologramMergeScope], [HologramThemeData.merges]).
///
/// {@category Parts}
class HologramMaterialize extends InheritedWidget {
  /// [animation] for [child].
  const HologramMaterialize({
    super.key,
    required this.animation,
    required super.child,
  });

  /// How far it has built, 0 to 1.
  final Animation<double> animation;

  /// The animation above [context], or null.
  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<HologramMaterialize>()
      ?.animation;

  @override
  bool updateShouldNotify(HologramMaterialize old) =>
      old.animation != animation;
}

/// A dialog: a raised panel of light that builds up from its emitter line,
/// its title, words and actions solid above it.
///
/// ```dart
/// showHologramDialog<bool>(
///   context: context,
///   builder: (context) => HologramDialog(
///     title: const Text('Discard this entry?'),
///     content: const Text('1 h 20 m of Design review will be lost.'),
///     actions: [
///       HologramButton.text(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
///       HologramButton.primary(isDestructiveAction: true, onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Parts}
class HologramDialog extends StatelessWidget {
  /// A dialog of [title].
  const HologramDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The title.
  final Widget title;

  /// The words under it.
  final Widget? content;

  /// The actions, the main one last.
  final List<Widget> actions;

  /// Its style over the theme's: `sideColor`, `padding`, `maximumSize`,
  /// `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.dialogStyle], const {});
    final widest = look.maximumSize?.width;
    final words = content;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widest == null || widest.isInfinite ? 420 : widest,
      ),
      child: HologramSurface(
        kind: HologramSurfaceKind.float,
        color: look.sideColor,
        radius: hologramRadiusOf(look, theme.panelRadius + 4),
        build:
            HologramMerge.resolve(context, kind: HologramDialog) ==
                HologramMerge.merge
            ? HologramMaterialize.maybeOf(context)
            : null,
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.fromLTRB(24, 22, 24, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title and words scroll when the dialog has no room for them
              // (a phone on its side, large text); the actions stay.
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: DefaultTextStyle(
                          style: theme.textTheme.title
                              .copyWith(color: c.ink)
                              .merge(look.textStyle),
                          child: title,
                        ),
                      ),
                      if (words != null) ...[
                        const SizedBox(height: 10),
                        DefaultTextStyle(
                          style: theme.textTheme.body.copyWith(
                            color: c.inkMuted,
                          ),
                          child: words,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 22),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: actions,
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
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Shows [builder]'s dialog over the page: the page dims under the room's
/// dark, and the dialog builds up from its emitter line (a short crossfade
/// under Reduce Motion). [isAlert] says it is an alert to a screen reader.
///
/// {@category Parts}
Future<T?> showHologramDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = HologramTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: theme.motion.materialize,
      closeMotion: const RawMotion.timed(
        duration: Duration(milliseconds: 160),
        curve: Curves.easeInQuad,
      ),
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          HologramScrim(animation: animation, theme: theme),
      builder: (context, details) => HologramTheme(
        data: theme,
        child: HologramMaterialize(
          animation: details.animation,
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: HologramParallax(child: Builder(builder: builder)),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The dark a modal brings over the page: the room's own colour, so the
/// page's light dims under it rather than greying.
///
/// {@category Parts}
class HologramScrim extends StatelessWidget {
  /// A scrim by [animation] in [theme].
  const HologramScrim({
    super.key,
    required this.animation,
    required this.theme,
  });

  /// How far it has come in.
  final Animation<double> animation;

  /// The theme it takes the room from.
  final HologramThemeData theme;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
    child: ColoredBox(
      color: theme.colors.room.withValues(alpha: theme.isNight ? 0.72 : 0.6),
      child: const SizedBox.expand(),
    ),
  );
}
