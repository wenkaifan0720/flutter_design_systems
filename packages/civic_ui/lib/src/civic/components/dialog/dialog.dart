import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/dialog_actions.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// Opens [builder]'s [CivicDialog] over the page, on a scrim of text colour, and
/// returns what it closes with: ui_core's [RawModalDialogRoute], Civic's
/// painting. The scrim comes up on a spring under a dialog that stands whole
/// from its first frame (under Reduce Motion, whichever platform asks for
/// it, the two fade in together, settled within 150 ms). The keyboard's
/// focus stays inside it until it closes, then goes back to what held it.
/// Escape, Android's back and a press on the scrim close it, unless
/// [barrierDismissible] is false: a dialog that must be answered, which only
/// its own buttons close and which a screen reader hears as an alert.
///
/// ```dart
/// final cancel = await showCivicDialog<bool>(
///   context: context,
///   builder: (context) => CivicDialog(
///     title: Text('Cancel your application?'),
///     content: const Text('You will lose the answers you have given.'),
///     actions: [
///       CivicButton(isDestructiveAction: true, onPressed: () => Navigator.of(context).pop(true), child: const Text('Cancel application')),
///       CivicButton.secondary(onPressed: () => Navigator.of(context).pop(false), child: const Text('Keep it')),
///     ],
///   ),
/// );
/// ```
Future<T?> showCivicDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  final t = CivicTheme.of(context);
  return Navigator.of(context, rootNavigator: useRootNavigator).push(
    RawModalDialogRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: civicSpringOf(context.civicTheme.motion.panel)
            .dampingRatio,
        stiffness: civicSpringOf(context.civicTheme.motion.panel).stiffness,
      ),
      isAlert: !barrierDismissible,
      barrierDismissible: barrierDismissible,
      // By night the scrim is black and deeper, so the page behind falls
      // back as far as it does by day.
      barrierColor: t.isDark
          ? const Color(0xFF000000).withValues(alpha: 0.85)
          : const Color(0xFF0C1116).withValues(alpha: 0.6),
      builder: (context, _) => CivicTheme(
        data: t,
        // One that must be answered: neither Escape nor back closes it.
        child: PopScope<T>(
          canPop: barrierDismissible,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// A question the page stops for: a card on the page's white (in dark mode the
/// raised surface), its corners rounded, floating on a hairline and a soft
/// shadow over the scrim, its [title] as a heading,
/// its [content] under it, its [actions] at the foot (the one that does
/// what the title asks first; full width below 600). What it holds takes
/// its surface for its page: in dark mode a calendar's days and a field's well sit
/// on the raised surface, not on the darker page under the scrim.
///
/// Reads [CivicStyle]'s fill, edge, foreground, padding, textStyle (the
/// question), corners (or shape) and shadows: its `style:`, then [CivicThemeData.dialogStyle]. The edge's
/// width is the look's.
///
/// [showCivicDialog] opens one; its example builds a dialog with its
/// actions.
class CivicDialog extends StatelessWidget {
  /// A dialog.
  const CivicDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// The question.
  final Widget title;

  /// What else to know.
  final Widget? content;

  /// Its buttons.
  final List<Widget> actions;

  /// Overrides for this dialog's look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CivicStyle? style;

  /// The widest a dialog stands.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < CivicLayout.medium;
    final body = content;
    final so = RawStyleOf([style, t.dialogStyle], const {});
    final words = text.body.copyWith(color: so.foregroundColor);
    // By night it stands on the raised band, and what it holds takes that
    // band for its page, as a popover's content does: a calendar's days and
    // a field's well sit on the dialog, not on the darker page under it.
    final face = so.backgroundColor ?? (t.isDark ? t.surface : t.background);
    return SafeArea(
      child: Center(
        child: Padding(
          // On a phone the dialog's edges stand on the page's margin, so
          // they meet the page's column instead of nearly missing it.
          padding: EdgeInsets.all(
            narrow ? CivicLayout.marginFor(size.width) : CivicSpacing.s32,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxWidth),
            // Its title names the route the dialog's route scopes.
            child: Semantics(
              namesRoute: true,
              explicitChildNodes: true,
              label: civicTextOf(title),
              child: civicSized(
                so,
                DecoratedBox(
                  // A card over the scrim, its corners a card's; by night it
                  // stands on the raised band, apart from the page under it.
                  decoration: civicFloating(
                    color: face,
                    hairline: so.sideColor ?? t.floatingEdge,
                    dark: t.isDark,
                    shape: civicShape(t, so, RawCorner.medium),
                    shadows: so.shadows,
                    side: so.side,
                  ),
                  child: CivicTheme(
                    data: t.copyWith(background: face),
                    child: SingleChildScrollView(
                      // The room under the last button matches the room the
                      // title's line leaves over its words.
                      padding:
                          so.padding(Directionality.of(context)) ??
                          (narrow
                              ? const EdgeInsets.fromLTRB(
                                  CivicSpacing.s20,
                                  CivicSpacing.s20,
                                  CivicSpacing.s20,
                                  CivicSpacing.s24,
                                )
                              : const EdgeInsets.fromLTRB(
                                  CivicSpacing.s32,
                                  CivicSpacing.s32,
                                  CivicSpacing.s32,
                                  CivicSpacing.s40,
                                )),
                      child: DefaultTextStyle(
                        style: words,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: civicText(
                                title,
                                text.headingM
                                    .copyWith(color: so.foregroundColor)
                                    .merge(so.textStyle),
                              ),
                            ),
                            if (body != null) ...[
                              const SizedBox(height: CivicSpacing.s16),
                              body,
                            ],
                            if (actions.isNotEmpty) ...[
                              const SizedBox(height: CivicSpacing.s32),
                              CivicDialogActions(actions: actions),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
