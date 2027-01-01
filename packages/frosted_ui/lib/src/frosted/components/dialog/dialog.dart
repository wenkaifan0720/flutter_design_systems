import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/act_row.dart';
import '../../parts/cap.dart';
import '../../parts/corner.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/field_room.dart';
import '../../parts/field_text.dart';
import '../../parts/soft_routes.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../glass.dart';
import '../host.dart';
import '../pressable/pressable.dart';

/// A dialog in the middle of the window for a decision or a message, with a
/// [title], a [message], and the buttons [cancelLabel] and [confirmLabel], or
/// [actions] of your own.
///
/// The buttons are side by side, or below each other when they don't fit. With
/// [isDestructiveAction] the confirming one is red. Without a [cancelLabel]
/// there is only one.
///
/// [FrostedDialog.show] shows it over the whole app.
///
/// ```dart
/// FrostedDialog(title: Text('Freeze this card?'), message: Text('Payments stop until you unfreeze it.'), confirmLabel: Text('Freeze'), cancelLabel: Text('Cancel'), onConfirm: freeze, onCancel: close)
/// ```
class FrostedDialog extends StatelessWidget {
  /// A dialog with a [title].
  const FrostedDialog({
    required this.title,
    this.message,
    this.content,
    this.actions,
    this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.isDestructiveAction = false,
    this.style,
    super.key,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// What is between the text and the buttons.
  final Widget? content;

  /// The buttons, instead of [cancelLabel] and [confirmLabel], with the
  /// confirming one last. An empty list shows none.
  final List<Widget>? actions;

  /// The label of the confirming button.
  final Widget? confirmLabel;

  /// The label of the button that cancels; null leaves it out.
  final Widget? cancelLabel;

  /// Called by the confirming button.
  final VoidCallback? onConfirm;

  /// Called by the button that cancels.
  final VoidCallback? onCancel;

  /// Whether confirming loses something, which makes the button red.
  final bool isDestructiveAction;

  /// Its style, over [FrostedComponentThemes.dialog].
  ///
  /// ```dart
  /// FrostedDialog(
  ///   title: Text('Leave the group?'),
  ///   style: const FrostedStyle(
  ///     padding: WidgetStatePropertyAll(EdgeInsets.all(32)),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `foregroundColor`, `iconColor` and `iconSize`.
  final FrostedStyle? style;

  /// Shows a dialog over the whole app. It completes with true when confirmed,
  /// false when cancelled, and null when dismissed by a press outside or the
  /// back button.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    String? message,
    Widget? content,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructiveAction = false,
  }) {
    final t = context.frostedTheme;
    final navigator = FrostedHost.navigatorOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push(
      FrostedSoftDialogRoute<bool>(
        soften: frostedOpaqueAt(context) ? 0 : t.materials.soften,
        barrierDismissible: true,
        barrierLabel: words.scrimLabel,
        barrierColor: t.materials.scrim,
        semanticLabel: title,
        isAlert: true,
        builder: (dialogContext) => themes.wrap(
          RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: RawAboveKeyboard(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(
                    FrostedChromeMetrics.dialogEdge,
                  ),
                  child: FrostedDialog(
                    title: Text(title),
                    message: message == null ? null : Text(message),
                    content: content,
                    confirmLabel: confirmLabel == null
                        ? null
                        : Text(confirmLabel),
                    cancelLabel: cancelLabel == null ? null : Text(cancelLabel),
                    isDestructiveAction: isDestructiveAction,
                    onConfirm: () => Navigator.of(dialogContext).pop(true),
                    onCancel: () => Navigator.of(dialogContext).pop(false),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _confirmAct(Widget label, {required bool expand}) =>
      isDestructiveAction
      ? _DangerAct(label, onTap: onConfirm, expand: expand)
      : FrostedButton(expand: expand, onPressed: onConfirm, child: label);

  @override
  Widget build(BuildContext context) {
    final confirmLabel =
        this.confirmLabel ??
        Text(RawWidgetsLocalizations.of(context).okButtonLabel);
    final t = context.frostedTheme;
    final decline = cancelLabel;
    final s = FrostedStyleLayers(
      style,
      t.components.dialog,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = s.surface(
      FrostedCorners.large,
      FrostedStyleLayers.stockLarge,
      t.corner(RawCorner.extraLarge, FrostedChromeMetrics.sheetWideRadius),
    );
    final fill = s.fill;
    // In light mode the lit hairline round the glass, never a dark line (law
    // 2).
    final (edge, edges) = s.edgeOf(
      frostedLitEdge(t, t.glass.sheetEdge),
      FrostedStrokes.regular,
    );
    return RawPageSemantics(
      label: frostedPlainText(title),
      child: ConstrainedBox(
        // A style's size in place of the dialog's 340 at most.
        constraints:
            s.sizeConstraints ??
            const BoxConstraints(maxWidth: FrostedChromeMetrics.dialogWidth),
        child: DefaultTextStyle(
          // What an app puts here reads Frosted's typeface.
          style: frostedMaterialBodyStyle(context.frostedTheme),
          child: FrostedGlass(
            material: FrostedMaterial.slab,
            radius: BorderRadius.circular(corner),
            shape: cut,
            color: fill,
            edge: edge,
            edges: edges,
            ring: frostedSlabRing(t),
            // In dark mode its rim is lit from above, not a stroke (law 2).
            litFromAbove: t.isDark,
            sheen: t.glass.rim,
            shadows: s.lift(t.shadows.dialog),
            clipChild: true,
            padding:
                s.padding?.resolve(Directionality.of(context)) ??
                const EdgeInsets.all(FrostedChromeMetrics.dialogEdge),
            child: RawScrollingBody(
              minChildHeight: frostedFieldRoom(context),
              top: Semantics(
                header: true,
                child: frostedText(
                  context,
                  title,
                  t.textTheme.headlineSmall.merge(s.textStyle),
                  textAlign: TextAlign.center,
                  cap: true,
                ),
              ),
              bottom: !(actions?.isEmpty != true)
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(
                        top: FrostedChromeMetrics.dialogActsGap,
                      ),
                      child: switch ((actions, decline)) {
                        (final acts?, _) => FrostedActBar(acts),
                        (null, null) => _confirmAct(confirmLabel, expand: true),
                        (null, final decline?) => FrostedActBar([
                          FrostedButton.glass(
                            onPressed: onCancel,
                            child: decline,
                          ),
                          _confirmAct(confirmLabel, expand: false),
                        ]),
                      },
                    ),
              // The words and the content scroll together under one bar when
              // they outgrow the screen (long words, large text); the title
              // and the acts stay.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (message != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: FrostedChromeMetrics.dialogContentGap,
                      ),
                      child: frostedText(
                        context,
                        message!,
                        t.textTheme.bodyLarge
                            .c(t.colorScheme.textSecondary)
                            .merge(s.textStyle),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (content != null)
                    Padding(
                      padding: const EdgeInsets.only(top: FrostedSpacing.s16),
                      child: content,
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(IterableProperty<Widget>('actions', actions, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'confirmLabel',
          confirmLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'cancelLabel',
          cancelLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onConfirm', onConfirm))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// The red button of a dialog that loses something; with [expand] as wide as
/// the dialog.
class _DangerAct extends StatelessWidget implements FrostedSizedAct {
  const _DangerAct(this.label, {required this.onTap, required this.expand});

  @override
  FrostedActSize get actSize =>
      expand ? FrostedActSize.wide : FrostedActSize.regular;

  final Widget label;
  final VoidCallback? onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    // As a button: the density's height, and its row's size beside another.
    final wide = FrostedActRow.shown(context, actSize) == FrostedActSize.wide;
    final style = wide
        ? t.textTheme.labelLarge.at(FrostedChromeMetrics.buttonWideFontSize)
        : t.textTheme.labelLarge;
    // Grown with large text as a button is (else at 200% Delete stands
    // shorter than Keep beside it).
    final height = frostedGrownHeight(context, switch (t.controlHeights
        .atDensity(t.density)) {
      final steps => wide ? steps.large : steps.medium,
    }, style);
    final face = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(t.roundEnd(height / 2)),
        color: t.colorScheme.danger,
        sheen: t.colorScheme.buttonSheen,
        shadows: onTap == null
            ? const <BoxShadow>[]
            : [
                BoxShadow(
                  color: t.colorScheme.danger.withValues(alpha: 0.35),
                  offset: const Offset(0, 8),
                  blurRadius: 20,
                  spreadRadius: -8,
                ),
              ],
        padding: const EdgeInsets.symmetric(
          horizontal: FrostedChromeMetrics.buttonInset,
        ),
        child: Center(
          child: frostedText(
            context,
            label,
            style.c(t.colorScheme.onDanger),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            cap: true,
          ),
        ),
      ),
    );
    final act = FrostedPressable(
      onPressed: onTap,
      semanticLabel: frostedPlainText(label),
      radius: t.roundEnd(height / 2),
      child: FrostedDim(off: onTap == null, child: face),
    );
    // A compact act stands in the whole target round its face, as a button
    // does (its pressable lays it out there).
    return act;
  }
}
