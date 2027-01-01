import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/even_acts.dart';
import '../../parts/narrow.dart';
import '../../parts/pixel_center.dart';
import '../../parts/presence.dart';
import '../../parts/styled.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../host.dart';
import '../sheet.dart';
import '../../parts/content.dart';

/// What a [LedgerDialog] asks, which sets its buttons.
enum LedgerDialogType {
  /// A question, with Cancel and Confirm.
  confirm,

  /// Whether to delete something, with Cancel and a red Delete.
  destructive,

  /// Something to read, with only "Got it".
  acknowledge,
}

/// A button of a [LedgerDialog] that has [LedgerDialog.actions].
///
/// ```dart
/// LedgerDialogAction('Save changes', value: 'save', isDefaultAction: true)
/// ```
@immutable
class LedgerDialogAction {
  /// A button labelled [label].
  const LedgerDialogAction(
    this.label, {
    this.onPressed,
    this.value,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final String label;

  /// Called when pressed. [LedgerDialog.showActions] closes the dialog first.
  final VoidCallback? onPressed;

  /// The result of [LedgerDialog.showActions] when this button is pressed.
  final Object? value;

  /// Whether it is the main button: it is green.
  final bool isDefaultAction;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;
}

/// A dialog with a question and its buttons.
///
/// [LedgerDialog.show] asks a question with two answers,
/// [LedgerDialog.showActions] one with [actions] of your own. For a longer task
/// or a choice from a list, use a [LedgerSheet].
///
/// ```dart
/// final ok = await LedgerDialog.show(context, title: 'Delete this entry?', body: 'It leaves your records for good.', type: LedgerDialogType.destructive, confirmLabel: 'Delete');
/// ```
///
/// ```dart
/// final choice = await LedgerDialog.showActions<String>(context, title: 'Unsaved changes', body: 'Save your changes before leaving?', actions: const [LedgerDialogAction('Cancel'), LedgerDialogAction('Discard', value: 'discard', isDestructiveAction: true), LedgerDialogAction('Save changes', value: 'save', isDefaultAction: true)]);
/// ```
class LedgerDialog extends StatelessWidget {
  /// A dialog with [title]. Give either [actions] or the labels and callbacks
  /// of the two buttons.
  const LedgerDialog({
    required this.title,
    this.body,
    this.children = const [],
    this.type = LedgerDialogType.confirm,
    this.confirmLabel,
    this.cancelLabel,
    this.onConfirmPressed,
    this.onCancelPressed,
    this.actions,
    this.style,
    super.key,
  }) : assert(
         actions == null ||
             (confirmLabel == null &&
                 cancelLabel == null &&
                 onConfirmPressed == null &&
                 onCancelPressed == null),
         'Give the acts as actions or as the two labels, not both.',
       );

  /// The title.
  final Widget title;

  /// Its style, over [LedgerComponentThemes.dialog].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  /// The text below the title.
  final Widget? body;

  /// What is below the text, such as a field.
  final List<Widget> children;

  /// What it asks, which sets its buttons; not used with [actions].
  final LedgerDialogType type;

  /// The label of the main button; null says "Confirm", "Delete" or "Got it" by
  /// [type].
  final Widget? confirmLabel;

  /// The label of the cancel button; null says "Cancel" in the app's language.
  final Widget? cancelLabel;

  /// Called by the main button; null disables it.
  final VoidCallback? onConfirmPressed;

  /// Called by the cancel button; null closes the dialog.
  final VoidCallback? onCancelPressed;

  /// Buttons in place of the two of [type], the main one last.
  final List<LedgerDialogAction>? actions;

  /// Shows a dialog over the page. The result is true for the main button,
  /// false for Cancel and null when it is dismissed.
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    String? body,
    List<Widget> children = const [],
    LedgerDialogType type = LedgerDialogType.confirm,
    String? confirmLabel,
    String? cancelLabel,
  }) {
    final t = context.ledgerTheme;
    final navigator = LedgerHost.navigatorOf(context);
    // As showDialog does: the caller's themes ride along.
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push(
      RawModalDialogRoute<bool>(
        // The scrim closes it, as it did; Escape and the back do too.
        barrierDismissible: true,
        barrierColor: t.overlay,
        semanticLabel: title,
        builder: (dialogContext, details) => themes.wrap(
          FadeTransition(
            opacity: details.animation.drive(ledgerPresence),
            child: RawAboveKeyboard(
              child: SafeArea(
                child: LedgerPixelCenter(
                  child: LedgerDialog(
                    title: Text(title),
                    body: body == null ? null : Text(body),
                    type: type,
                    confirmLabel: confirmLabel == null
                        ? null
                        : Text(confirmLabel),
                    cancelLabel: cancelLabel == null ? null : Text(cancelLabel),
                    onConfirmPressed: () =>
                        Navigator.of(dialogContext).pop(true),
                    onCancelPressed: () =>
                        Navigator.of(dialogContext).pop(false),
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Shows a dialog with [actions] over the page. The result is the
  /// [LedgerDialogAction.value] of the pressed one, or null when it is
  /// dismissed.
  static Future<T?> showActions<T>(
    BuildContext context, {
    required String title,
    required List<LedgerDialogAction> actions,
    String? body,
    List<Widget> children = const [],
  }) {
    final t = context.ledgerTheme;
    final navigator = LedgerHost.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push(
      RawModalDialogRoute<T>(
        barrierDismissible: true,
        barrierColor: t.overlay,
        semanticLabel: title,
        builder: (dialogContext, details) => themes.wrap(
          FadeTransition(
            opacity: details.animation.drive(ledgerPresence),
            child: RawAboveKeyboard(
              child: SafeArea(
                child: LedgerPixelCenter(
                  child: LedgerDialog(
                    title: Text(title),
                    body: body == null ? null : Text(body),
                    actions: [
                      for (final a in actions)
                        LedgerDialogAction(
                          a.label,
                          value: a.value,
                          isDefaultAction: a.isDefaultAction,
                          isDestructiveAction: a.isDestructiveAction,
                          onPressed: () {
                            Navigator.of(dialogContext).pop(a.value as T?);
                            a.onPressed?.call();
                          },
                        ),
                    ],
                    children: children,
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
      ..add(ledgerSlotProperty('title', title))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      )
      ..add(ledgerSlotProperty('body', body, defaultValue: null))
      ..add(EnumProperty<LedgerDialogType>('type', type))
      ..add(
        ledgerSlotProperty('confirmLabel', confirmLabel, defaultValue: null),
      )
      ..add(ledgerSlotProperty('cancelLabel', cancelLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onConfirmPressed',
          onConfirmPressed,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onCancelPressed',
          onCancelPressed,
        ),
      )
      ..add(
        IterableProperty<String>(
          'actions',
          actions?.map((a) => a.label),
          defaultValue: null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final destructive = type == LedgerDialogType.destructive;
    final acknowledge = type == LedgerDialogType.acknowledge;
    final shared = RawWidgetsLocalizations.of(context);
    // The shared words have no acknowledgement: Ledger's own says it.
    final yes =
        confirmLabel ??
        Text(
          acknowledge
              ? LedgerLocalizations.of(context).gotIt
              : (destructive
                    ? shared.deleteButtonTooltip
                    : shared.confirmButtonLabel),
        );
    // Both acts are LedgerButtons, so they share one height at every
    // density (a confirm drawn by hand at 48 stood beside a 40 Cancel at
    // compact).
    final cancel = cancelLabel ?? Text(shared.cancelButtonLabel);
    final onCancel = onCancelPressed ?? () => Navigator.of(context).maybePop();
    // Raised by [show], ui_core's route names it and scopes it; the safe act
    // (ui_core's rule: the act that is not destructive, else the confirm)
    // takes the focus as it opens. Standing in a page, it names itself and
    // takes no focus.
    final raised = ModalRoute.of(context) is RawModalDialogRoute;
    final safe = !raised
        ? null
        : acknowledge
        ? 1
        : RawAlertDialog.safeActionIndex([
            RawDialogAction(
              label: ledgerTextOf(cancel) ?? '',
              onPressed: onCancel,
            ),
            RawDialogAction(
              label: ledgerTextOf(yes) ?? '',
              onPressed: onConfirmPressed,
              isDefaultAction: true,
              isDestructiveAction: destructive,
            ),
          ]);
    final confirm = LedgerButton.filled(
      yes,
      onPressed: onConfirmPressed,
      expand: true,
      isDestructiveAction: destructive,
      autofocus: safe == 1,
    );
    final words = body;
    final so = LedgerStyleOf([style, t.components.dialog], const {});
    final given = actions;
    final Widget acts;
    if (given != null) {
      final first = !raised
          ? null
          : RawAlertDialog.safeActionIndex([
              for (final a in given)
                RawDialogAction(
                  label: a.label,
                  onPressed: a.onPressed,
                  isDefaultAction: a.isDefaultAction,
                  isDestructiveAction: a.isDestructiveAction,
                ),
            ]);
      // One seal on the slip: the default act, or failing one the loss.
      final seal = given.any((a) => a.isDefaultAction)
          ? (LedgerDialogAction a) => a.isDefaultAction
          : (LedgerDialogAction a) => a.isDestructiveAction;
      final buttons = [
        for (final (i, a) in given.indexed)
          seal(a)
              ? LedgerButton.filled(
                  Text(a.label),
                  onPressed: a.onPressed,
                  expand: true,
                  isDestructiveAction: a.isDestructiveAction,
                  autofocus: first == i,
                )
              : LedgerButton(
                  Text(a.label),
                  onPressed: a.onPressed,
                  expand: true,
                  isDestructiveAction: a.isDestructiveAction,
                  autofocus: first == i,
                ),
      ];
      acts = buttons.length == 1
          ? buttons.single
          : LedgerEvenActs(
              gap: LedgerChromeMetrics.buttonRowGap,
              children: buttons,
            );
    } else if (acknowledge) {
      acts = confirm;
    } else {
      acts = LedgerEvenActs(
        gap: LedgerChromeMetrics.buttonRowGap,
        children: [
          LedgerButton(
            cancel,
            expand: true,
            onPressed: onCancel,
            autofocus: safe == 0,
          ),
          confirm,
        ],
      );
    }
    return RawPageSemantics(
      label: raised ? null : ledgerTextOf(title),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _margin),
        child: ConstrainedBox(
          constraints: so.sized(const BoxConstraints(maxWidth: _width)),
          child: DecoratedBox(
            decoration: so.paper(
              RawBoxDecoration(
                color: t.surface,
                borderRadius: ledgerRadius(t, so, RawCorner.large),
                boxShadow: t.dialogShadow,
              ),
            ),
            child: SingleChildScrollView(
              padding:
                  so.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(_pad, _top, _pad, _pad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LedgerSheetHead(title: title),
                  const SizedBox(height: LedgerChromeMetrics.sheetBodyTop),
                  if (words != null)
                    ledgerText(
                      words,
                      style: so.textStyleIn(
                        t.body,
                        so.foregroundColor ?? t.textSecondary,
                      ),
                    ),
                  for (final child in children) ...[
                    const SizedBox(height: _partGap),
                    child,
                  ],
                  const SizedBox(height: _actsTop),
                  // The card is the acts' measure: one takes its width,
                  // more share it, at any window.
                  LedgerCardActsScope(child: acts),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The card 360 at most, 24 of
  // paper round its words (the head brings 14 of its own above), 16 between
  // the parts and 24 over the acts.
  static const double _width = 360;
  static const double _margin = 24;
  static const double _pad = 24;
  static const double _top = 10;
  static const double _partGap = 16;
  static const double _actsTop = 24;
}
