import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../parts/corner.dart';
import '../parts/face.dart';
import '../parts/field_text.dart';
import '../parts/ink_on.dart';
import '../parts/styled.dart';
import '../parts/toaster.dart';
import '../parts/words.dart';
import '../theme.dart';
import 'pressable/pressable.dart';

/// Shows a short message over the page, as "Moved to Groceries", with at most one button.
///
/// It stays 4 seconds, or 10 with a button, and a new one replaces it. On a phone it is above the bar at the bottom,
/// and on a desktop in the bottom right corner.
///
/// ```dart
/// FrostedToast.show(context, Text('Moved to Groceries'), actionLabel: Text('Undo'), onAction: undo);
/// ```
abstract final class FrostedToast {
  /// The id of the toast, so that a new one replaces it.
  static const Object _id = #frostedToast;

  /// Shows [message], perhaps below a [title], with the icon and the colour of its [tone]. [icon] replaces the icon.
  ///
  /// With [actionLabel] and [onAction] it has a button, which also closes it. [duration] is how long it is shown; null:
  /// 4 seconds, or 10 with a button.
  ///
  /// The time stops while the pointer is over the toast or it has the focus. A swipe or Escape closes it, and F6 moves
  /// the focus to it. It stays clear of the bar at the bottom and the footer of the page.
  ///
  /// It returns the toast: `dismiss()` closes it, and `closed` completes when it is gone. It returns null when there is
  /// no [FrostedHost] above [context].
  static RawToastController? show(
    BuildContext context,
    Widget message, {
    Widget? title,
    FrostedTone tone = FrostedTone.success,
    Widget? icon,
    Widget? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final toaster = RawToaster.maybeOf(context);
    assert(toaster != null, 'FrostedToast.show needs a FrostedHost above it');
    return toaster?.show(
      RawToast(
        id: _id,
        // The toaster's live region reads the words; the slab shows the
        // widgets themselves.
        message: frostedPlainText(message) ?? '',
        title: frostedPlainText(title),
        actionLabel: actionLabel == null
            ? null
            : frostedPlainText(actionLabel) ?? '',
        onAction: actionLabel == null ? null : (onAction ?? () {}),
        duration:
            duration ??
            (actionLabel == null
                ? FrostedChromeMetrics.toastDwell
                : FrostedChromeMetrics.toastDwellAction),
        data: FrostedToastLook(
          tone: tone,
          icon: icon,
          message: message,
          title: title,
          actionLabel: actionLabel,
        ),
      ),
    );
  }
}

/// A toast as a widget: a dark bar with an icon in the colour of its [tone], a [title], a [message], and a button with
/// [actionLabel].
///
/// To show one over the page use [FrostedToast.show].
///
/// ```dart
/// FrostedSnackBar(Text('Moved to Groceries'), actionLabel: Text('Undo'), onAction: undo)
/// ```
class FrostedSnackBar extends StatelessWidget {
  /// A toast with a [message].
  const FrostedSnackBar(
    this.message, {
    super.key,
    this.title,
    this.tone = FrostedTone.success,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.style,
  });

  /// The message.
  final Widget message;

  /// The title above the message.
  final Widget? title;

  /// What it is about, which gives the icon and its colour.
  final FrostedTone tone;

  /// The icon; null uses that of the [tone].
  final Widget? icon;

  /// The label of the button, as "Undo"; null leaves the button out.
  final Widget? actionLabel;

  /// Called by the button.
  final VoidCallback? onAction;

  /// Its style, over [FrostedComponentThemes.snackBar].
  ///
  /// ```dart
  /// FrostedSnackBar(
  ///   Text('Saved'),
  ///   style: const FrostedStyle(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xFF1E2A3A)),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `foregroundColor` and `iconColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      style,
      t.components.snackBar,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = s.surface(
      FrostedCorners.medium,
      FrostedStyleLayers.stockMedium,
      t.corner(RawCorner.large, FrostedChromeMetrics.toastRadius),
    );
    final fill = s.fill;
    final side = s.side;
    const mark = FrostedChromeMetrics.toastMark;
    const act = FrostedChromeMetrics.toastAct;
    final glyph =
        icon ??
        FrostedGlyph(switch (tone) {
          FrostedTone.success => RawGlyph.success,
          FrostedTone.warning => RawGlyph.warning,
          FrostedTone.danger => RawGlyph.error,
          FrostedTone.info || FrostedTone.quiet => RawGlyph.info,
        });
    // In dark mode every tone wears success's recipe, its ink over its own
    // tint: a pale opaque warning or danger disc beside success's dark tint
    // read as two kinds of mark. In light mode the tones'
    // inks are too dark to stand on the slab as a glyph, so their discs
    // stay opaque.
    final success = tone == FrostedTone.success;
    final tinted = !success && t.isDark;
    final markFill = success
        ? t.toast.mark
        : tinted
        ? t.toneTextColor(tone).withValues(alpha: 0.2)
        : t.toneTextColor(tone);
    final head = title;
    return DefaultTextStyle(
      // What an app puts here reads Frosted's typeface.
      style: frostedMaterialBodyStyle(context.frostedTheme),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: FrostedChromeMetrics.toastWideWidth,
          ),
          child: ConstrainedBox(
            constraints: s.constraintsOr(FrostedChromeMetrics.toastHeight),
            child: FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(corner),
              shape: cut,
              color: fill,
              gradients: fill == null ? [t.toast.slab] : const <Gradient>[],
              edge: side?.color ?? s.edge,
              edges: EdgeInsets.all(side?.width ?? FrostedStrokes.regular),
              sheen: t.toast.sheen,
              shadows: s.lift(t.shadows.toast),
              padding:
                  (s.padding ??
                          EdgeInsetsDirectional.fromSTEB(
                            FrostedChromeMetrics.toastInsetStart,
                            FrostedChromeMetrics.toastInset,
                            // Words at the end need the room of the start.
                            actionLabel == null
                                ? FrostedChromeMetrics.toastInsetStart
                                : FrostedChromeMetrics.toastInset,
                            FrostedChromeMetrics.toastInset,
                          ))
                      .resolve(Directionality.of(context)),
              child: Row(
                // Its words' own width: no room between them and the action.
                mainAxisSize: MainAxisSize.min,
                spacing: FrostedChromeMetrics.toastGap,
                children: [
                  SizedBox.square(
                    dimension: mark,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: t.heldRoundEnds ?? const CircleBorder(),
                        color: markFill,
                      ),
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size:
                                s.iconSize ??
                                FrostedChromeMetrics.toastMarkGlyph,
                            // Success wears its own tint and ink; another tone's
                            // disc is opaque, and the success ink on it read
                            // 1.3:1 in dark mode (law 8).
                            color: success
                                ? t.toast.onMark
                                : tinted
                                ? t.toneTextColor(tone)
                                : frostedForegroundOn(t, markFill),
                          ),
                          child: glyph,
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: head == null
                        ? frostedText(
                            context,
                            message,
                            t.textTheme.link
                                .line(18)
                                .c(t.toast.text)
                                .merge(s.textStyle),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: FrostedSpacing.s2,
                            children: [
                              frostedText(
                                context,
                                head,
                                t.textTheme.link
                                    .line(18)
                                    .semibold
                                    .c(t.toast.text)
                                    .merge(s.textStyle),
                              ),
                              frostedText(
                                context,
                                message,
                                t.textTheme.link
                                    .line(18)
                                    .c(t.toast.text.withValues(alpha: .8))
                                    .merge(s.textStyle),
                              ),
                            ],
                          ),
                  ),
                  if (actionLabel != null)
                    // Its own button, beside the words rather than merged into
                    // the toast's node.
                    Semantics(
                      container: true,
                      child: FrostedPressable(
                        onPressed: onAction,
                        semanticLabel: frostedPlainText(actionLabel),
                        radius: t.roundEnd(act / 2),
                        child: Container(
                          height: act,
                          padding: const EdgeInsets.symmetric(
                            horizontal: FrostedChromeMetrics.toastActInset,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: t.toast.action,
                            borderRadius: BorderRadius.circular(
                              t.roundEnd(act / 2),
                            ),
                          ),
                          child: frostedText(
                            context,
                            actionLabel!,
                            t.textTheme.labelLarge.c(t.toast.text),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                ],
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
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        EnumProperty<FrostedTone>(
          'tone',
          tone,
          defaultValue: FrostedTone.success,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
