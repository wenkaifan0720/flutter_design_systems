import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../parts/face.dart';
import '../parts/field_text.dart';
import '../parts/ink_on.dart';
import '../parts/styled.dart';
import '../parts/toaster.dart';
import '../parts/words.dart';
import '../theme.dart';
import 'pressable/pressable.dart';

/// A short confirmation over the page (Moved to Groceries, Card number copied):
/// the text colour slab rising 12 over the tab bar on a root, 16 over the bottom edge
/// elsewhere, 16 in from either side; at desktop width 380 wide at the window's
/// bottom right, 32 in. It stays 4 seconds, 10 with its one inline action
/// (Undo), and a new toast replaces the one still showing.
///
/// ```dart
/// FrostedToast.show(context, Text('Moved to Groceries'), actionLabel: Text('Undo'), onAction: undo);
/// ```
abstract final class FrostedToast {
  /// The one toast's id: a new toast replaces the one still showing.
  static const Object _id = #frostedToast;

  /// Shows [message] for 4 seconds, replacing any toast still showing,
  /// over a [title] when given, its mark in the [tone]'s text colour wearing [icon]
  /// (the tone's glyph by default: the check for success). [actionLabel] plus
  /// [onAction] add ONE inline action; the slab then stays 10 seconds and a
  /// tap on the action dismisses it. The host's toaster (ui_core's
  /// [RawToaster]) holds it: its time stops while a pointer rests on it
  /// or focus is in it, a swipe or Escape dismisses it, and F6 reaches it.
  /// It stands 12 over the tab bar or a route's footer, which keep it clear
  /// ([RawToasterKeepClear]), and follows them as they move.
  static void show(
    BuildContext context,
    Widget message, {
    Widget? title,
    FrostedTone tone = FrostedTone.success,
    Widget? icon,
    Widget? actionLabel,
    VoidCallback? onAction,
  }) {
    final toaster = RawToaster.maybeOf(context);
    assert(toaster != null, 'FrostedToast.show needs a FrostedHost above it');
    if (toaster == null) return;
    toaster.show(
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
        duration: actionLabel == null
            ? FrostedChromeMetrics.toastDwell
            : FrostedChromeMetrics.toastDwellAction,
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

/// The toast's surface, drawn in place (a still of a toast on a showcase or a
/// walkthrough frame): the text colour slab with a light along its top and its shadow,
/// the round mark in the money-in green wearing the [icon], the [message] in
/// the toast's type, and the one action's word ([actionLabel]) on its own faint
/// pill at the end. A [title] stands over the message in the semibold; a [tone]
/// other than success takes its glyph and its text colour for the mark (info, a
/// warning, danger). A page confirms through [FrostedToast.show], never by
/// standing this in its body.
///
/// ```dart
/// FrostedSnackBar(Text('Moved to Groceries'), actionLabel: Text('Undo'), onAction: undo)
/// ```
class FrostedSnackBar extends StatelessWidget {
  /// Creates a [FrostedSnackBar].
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

  /// The confirmation.
  final Widget message;

  /// A line over the message.
  final Widget? title;

  /// What kind of news it is; success, by default.
  final FrostedTone tone;

  /// The mark's glyph; null for the [tone]'s own.
  final Widget? icon;

  /// The one inline action's word ("Undo"); none when null.
  final Widget? actionLabel;

  /// What the action does.
  final VoidCallback? onAction;

  /// This snack bar's own style, over
  /// `FrostedThemeData.components.snackBar`: its fill (a flat colour in
  /// place of the dark slab), the edge's colour or a whole side, its shape
  /// ([FrostedCorners.medium] by default) and its padding.
  ///
  /// ```dart
  /// FrostedSnackBar(
  ///   Text('Saved'),
  ///   style: const FrostedStyle(
  ///     fill: WidgetStatePropertyAll(Color(0xFF1E2A3A)),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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
    // By night every tone wears success's recipe, its ink over its own
    // tint: a pale opaque warning or danger disc beside success's dark tint
    // read as two kinds of mark. By day the tones'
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
    // On the desktop a snack bar is the look's 380 wide wherever it stands,
    // at the line's start: placed in a page it ran the page's whole width.
    final wide = FrostedBreakpoints.isWide(context);
    final Widget bar = Material(
      type: MaterialType.transparency,
      // What an app puts here reads Frosted's typeface.
      textStyle: frostedMaterialBodyStyle(context.frostedTheme),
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
                      const EdgeInsetsDirectional.fromSTEB(
                        FrostedChromeMetrics.toastInsetStart,
                        FrostedChromeMetrics.toastInset,
                        FrostedChromeMetrics.toastInset,
                        FrostedChromeMetrics.toastInset,
                      ))
                  .resolve(Directionality.of(context)),
          child: Row(
            spacing: FrostedChromeMetrics.toastGap,
            children: [
              SizedBox.square(
                dimension: mark,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: markFill,
                  ),
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: s.iconSize ?? FrostedChromeMetrics.toastMarkGlyph,
                        // Success wears its own tint and ink; another tone's
                        // disc is opaque, and the success ink on it read
                        // 1.3:1 by night (law 8).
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
              Expanded(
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
                    radius: act / 2,
                    child: Container(
                      height: act,
                      padding: const EdgeInsets.symmetric(
                        horizontal: FrostedChromeMetrics.toastActInset,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.toast.action,
                        borderRadius: BorderRadius.circular(act / 2),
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
    );
    if (!wide) return bar;
    // 380, or the room when there is less.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: FrostedChromeMetrics.toastWideWidth,
        ),
        child: SizedBox(width: double.infinity, child: bar),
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
