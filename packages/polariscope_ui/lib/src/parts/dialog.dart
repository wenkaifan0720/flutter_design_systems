import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';

/// A dialog: a plate set down over the page. Its title, its words and its
/// actions, the main one last.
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
  /// A dialog of the given parts.
  const PolariscopeDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.maxWidth = 400,
  });

  /// Its title, usually a [Text].
  final Widget? title;

  /// What it says.
  final Widget? content;

  /// Its buttons; they stack when a row would not fit.
  final List<Widget> actions;

  /// Its widest: 400, a message's measure. A dialog that shows a picture or
  /// a wide form takes more; the window still bounds it.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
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
        child: Padding(
          padding: const EdgeInsets.all(22),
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
              if (title != null && content != null) const SizedBox(height: 10),
              if (content != null)
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(color: c.inkSoft),
                      child: content!,
                    ),
                  ),
                ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 22),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: actions,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows [builder]'s dialog over the page: the page dims and the plate is
/// set down. A tap outside closes it unless [barrierDismissible] is false.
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
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      builder: (context, details) => PolariscopeTheme(
        data: theme,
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
  );
}
