import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'field_room.dart';
import 'route_theme.dart';

/// A dialog with a [title], [content] and [actions].
///
/// Show it with [showPolariscopeDialog]. Long content scrolls, and buttons that
/// don't fit side by side stand below each other.
///
/// ```dart
/// showPolariscopeDialog<bool>(
///   context: context,
///   builder: (context) => PolariscopeDialog(
///     title: const Text('Discard changes?'),
///     content: const Text('Your edits will be lost.'),
///     actions: [
///       PolariscopeButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
///       PolariscopeButton.primary(
///         isDestructiveAction: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Discard'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PolariscopeDialog extends StatelessWidget {
  /// A dialog with [title], [content] and [actions].
  const PolariscopeDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.maxWidth = 400,
    this.style,
  });

  /// The title.
  final Widget? title;

  /// What it says.
  final Widget? content;

  /// The buttons, the main one last.
  final List<Widget> actions;

  /// The most width it takes. Give it more for a picture or a wide form.
  final double maxWidth;

  /// Its style, over [PolariscopeThemeData.dialogStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `padding`, and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).dialogStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Moulding(
        mould: Mould(
          ground: c.raised,
          radius: theme.shapes.dialog,
          plate: true,
        ),
        child: RawScrollingBody(
          padding:
              RawStyleOf([
                style,
                theme.dialogStyle,
              ], const {}).padding(Directionality.of(context)) ??
              const EdgeInsets.all(22),
          minChildHeight: polariscopeFieldRoom(context),
          top: Column(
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
              if (title != null && content != null) const SizedBox(height: 10),
            ],
          ),
          bottom: actions.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 10,
                      runSpacing: 10,
                      children: AppContent.all(actions),
                    ),
                  ),
                ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.inkSoft),
            child: content == null
                ? const SizedBox.shrink()
                : AppContent(child: content!),
          ),
        ),
      ),
    );
  }
}

/// Shows the dialog that [builder] builds.
///
/// Escape and back close it. A press outside closes it too, unless
/// [barrierDismissible] is false, which it is by default when [isAlert] is
/// true. Set [isAlert] for a question that needs an answer.
///
/// {@category Overlays}
Future<T?> showPolariscopeDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final theme = PolariscopeTheme.of(context);
  final reduce = rawReduceMotionOf(context);
  final dressed = polariscopeRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    PolariscopeModalRoute<T>(
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => dressed(
        RawAboveKeyboard(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: reduce
                    ? Builder(builder: builder)
                    // It rises into place rather than growing: text under a
                    // changing scale is drawn at a new size every frame.
                    : SlideTransition(
                        position: details.animation.drive(
                          Tween(begin: const Offset(0, 0.04), end: Offset.zero),
                        ),
                        child: Builder(builder: builder),
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
