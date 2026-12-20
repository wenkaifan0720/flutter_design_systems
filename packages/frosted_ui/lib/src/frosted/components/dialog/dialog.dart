import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/act_row.dart';
import '../../parts/cap.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/field_text.dart';
import '../../parts/soft_routes.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../glass.dart';
import '../host.dart';
import '../pressable/pressable.dart';

/// A dialog: a short decision or an acknowledgement on the desktop sheet's
/// surface (its white falling to the canvas, corners of 20, its edge and rim,
/// the dialog's shadow), centred over the scrim at most 320 wide, 24 in at
/// every side. Its [title] (the h1) and [message] stand centred; under them
/// [cancelLabel] (a glass act) and [confirmLabel] (the ink act, or the danger fill
/// when the act is [isDestructiveAction]: Delete, Remove) share the row as the
/// sheet's foot sets them; words too long for half the width, or text set
/// large, stack them as wide acts instead, the confirm on top. Without a
/// cancel there is one wide act and nothing to decide. [actions] (the
/// page's own buttons, the dismissive one first and the confirming one
/// last) take the acts' place the same way: side by side while they fit,
/// else stacked with the last on top, as ui_core's `RawActionBar` lays
/// them out. This is the card;
/// [FrostedDialog.show] raises it over the whole app and completes with
/// whether it was confirmed (null when dismissed). A phone shows the same
/// card over the scrim.
///
/// ```dart
/// FrostedDialog(title: Text('Freeze this card?'), message: Text('Payments stop until you unfreeze it.'), confirmLabel: Text('Freeze'), cancelLabel: Text('Cancel'), onConfirm: freeze, onCancel: close)
/// ```
class FrostedDialog extends StatelessWidget {
  /// Creates a [FrostedDialog].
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

  /// The dialog's head.
  final Widget title;

  /// The text under the title.
  final Widget? message;

  /// A part of the page's own between the text and the acts.
  final Widget? content;

  /// The page's own acts, in place of [cancelLabel] and [confirmLabel];
  /// empty for none, when [content] carries its own keys.
  final List<Widget>? actions;

  /// The confirming act's word.
  final Widget? confirmLabel;

  /// The declining act's word; null leaves a single act.
  final Widget? cancelLabel;

  /// What the confirming act does.
  final VoidCallback? onConfirm;

  /// What the declining act does.
  final VoidCallback? onCancel;

  /// Whether confirming is a loss, set in the danger fill.
  final bool isDestructiveAction;

  /// This dialog's own style, over `FrostedThemeData.components.dialog`: its
  /// fill (a flat colour in place of the sheet's surface), the edge's colour or
  /// a whole side, its shape ([FrostedCorners.large] by default) and
  /// its padding.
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
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final FrostedStyle? style;

  /// Raises a dialog over the whole app (the app's root navigator,
  /// [FrostedHost.navigatorOf]). Completes with true when confirmed, false
  /// when declined, null when dismissed (the scrim, the system back).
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
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(FrostedChromeMetrics.dialogEdge),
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
    // By day the lit hairline round the glass, never a dark line (law 2).
    final (edge, edges) = s.edgeOf(
      frostedLitEdge(t, t.glass.sheetEdge),
      FrostedStrokes.regular,
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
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
            // By night its rim is lit from above, not a stroke (law 2).
            litFromAbove: t.isDark,
            sheen: t.glass.rim,
            shadows: s.lift(t.shadows.dialog),
            clipChild: true,
            padding:
                s.padding?.resolve(Directionality.of(context)) ??
                const EdgeInsets.all(FrostedChromeMetrics.dialogEdge),
            child: LayoutBuilder(
              builder: (context, box) {
                final body = [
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
                ];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: frostedText(
                        context,
                        title,
                        t.textTheme.headlineSmall.merge(s.textStyle),
                        textAlign: TextAlign.center,
                        cap: true,
                      ),
                    ),
                    // The words and the content scroll together under one bar when
                    // they outgrow the screen (long words, large text); the title
                    // and the acts stay.
                    if (body.isNotEmpty && box.hasBoundedHeight)
                      Flexible(child: _DialogBody(children: body))
                    else
                      ...body,
                    // No acts (a dialog whose content carries its own keys):
                    // the slab ends at its content, its edge there as at its
                    // sides.
                    if (actions?.isEmpty != true) ...[
                      const SizedBox(
                        height: FrostedChromeMetrics.dialogActsGap,
                      ),
                      switch ((actions, decline)) {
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
                    ],
                  ],
                );
              },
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

/// The confirming act of a loss: the button's shape in the danger fill, its
/// word in the text colour on it; [expand] sets it wide (48, the larger word).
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
        radius: BorderRadius.circular(height / 2),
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
      radius: height / 2,
      child: FrostedDim(off: onTap == null, child: face),
    );
    // A compact act stands in the whole target round its face, as a button
    // does (its pressable lays it out there).
    return act;
  }
}

// A dialog's words and content, scrolling under the one bar the app's scroll
// behaviour draws (Frosted's thin bar on a desktop) when they outgrow the
// screen.
class _DialogBody extends StatelessWidget {
  const _DialogBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}
