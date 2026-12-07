import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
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

/// What a [LedgerDialog] asks of the person.
enum LedgerDialogType {
  /// A question with two answers: the green action confirms, Cancel declines.
  confirm,

  /// A question whose yes cannot be taken back: the vermilion action confirms.
  destructive,

  /// Nothing to decide: one action that says it was read.
  acknowledge,
}

/// One action of a [LedgerDialog] that takes its [LedgerDialog.actions]: a
/// [label] and what a press does. A slip carries one seal: the
/// [isDefaultAction], filled in the green (the vermilion when it
/// [isDestructiveAction] too), or with no default action a destructive one,
/// filled in the vermilion. Beside the seal a destructive action is ringed in the
/// vermilion, its text in the overspent text colour, and any other action ringed in the text colour.
///
/// ```dart
/// LedgerDialogAction('Save changes', value: 'save', isDefaultAction: true)
/// ```
@immutable
class LedgerDialogAction {
  /// An action worded [label].
  const LedgerDialogAction(
    this.label, {
    this.onPressed,
    this.value,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  /// The action's text.
  final String label;

  /// What a press does; null draws it out of use in a dialog standing in a
  /// page. [LedgerDialog.showActions] closes the dialog first, then runs it.
  final VoidCallback? onPressed;

  /// What [LedgerDialog.showActions] completes with when this action closes it.
  final Object? value;

  /// Whether it is the action the dialog is for (Save, Send), in the green.
  final bool isDefaultAction;

  /// Whether it cannot be taken back (Discard, Delete), in the vermilion;
  /// the dialog opens with the focus on an action that is not.
  final bool isDestructiveAction;
}

/// A decision put on a slip of paper, centred over the scrim: the [title] in
/// the serif over the dark rule, the [body] under it (and any [children] after
/// the body: a field, a note), then the actions, sharing the width evenly or,
/// when one's text would not fit its share, stacked across it, the last
/// (the confirm) on top. [type] picks two of them: a [LedgerDialogType.confirm] has Cancel and
/// the green [confirmLabel], a [LedgerDialogType.destructive] the vermilion one
/// (only for what cannot be undone), an [LedgerDialogType.acknowledge] a lone
/// "Got it". A question with more answers (Cancel, Discard, Save changes)
/// gives them as [actions] instead, raised with [showActions]. Its card is
/// 360 at most, the raised paper on the dialog's
/// shadow, and it scrolls once its text outgrow the screen. Raise it with
/// [show], which completes with true for the confirm, false for Cancel and
/// null when the scrim, Escape or the system back dismisses it: ui_core's
/// [RawModalDialogRoute] fades it in on its spring (a short fade under Reduce
/// Motion), keeps Tab inside it, opens with the focus on the safe action
/// (Cancel beside a destructive confirm, the confirm otherwise) and gives
/// the focus back to what opened it. A phone's choice among options is a
/// [LedgerSheet]; a dialog is for one question.
///
/// ```dart
/// final ok = await LedgerDialog.show(context, title: 'Delete this entry?', body: 'It leaves your records for good.', type: LedgerDialogType.destructive, confirmLabel: 'Delete');
/// ```
///
/// ```dart
/// final choice = await LedgerDialog.showActions<String>(context, title: 'Unsaved changes', body: 'Save your changes before leaving?', actions: const [LedgerDialogAction('Cancel'), LedgerDialogAction('Discard', value: 'discard', isDestructiveAction: true), LedgerDialogAction('Save changes', value: 'save', isDefaultAction: true)]);
/// ```
class LedgerDialog extends StatelessWidget {
  /// A dialog titled [title], its actions picked by [type].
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

  /// The decision, in the serif.
  final Widget title;

  /// The card's look, over `components.dialog` (which also dresses every dialog
  /// `LedgerDialog.show` raises).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final LedgerStyle? style;

  /// The question's text.
  final Widget? body;

  /// Parts after the body.
  final List<Widget> children;

  /// What it asks: its two actions and the confirm's colour. Unused with
  /// [actions].
  final LedgerDialogType type;

  /// The confirming action's text; null is "Confirm" ("Got it" to
  /// acknowledge, "Delete" to destroy).
  final Widget? confirmLabel;

  /// The text of the action that dismisses it; null is the shared text's
  /// Cancel ([RawWidgetsLocalizations.cancelButtonLabel]).
  final Widget? cancelLabel;

  /// What the confirming action does; null disables it.
  final VoidCallback? onConfirmPressed;

  /// What Cancel does; null leaves it to the route's pop.
  final VoidCallback? onCancelPressed;

  /// Its actions, in reading order with the confirm last, in place of the two
  /// that [type] picks: they share the width evenly, or stack across it, the
  /// last on top, when one's text would not fit its share.
  final List<LedgerDialogAction>? actions;

  /// Raises a [LedgerDialog] over the whole app (the app's root navigator,
  /// [LedgerHost.navigatorOf]) on ui_core's [RawModalDialogRoute]. Completes
  /// with true when the confirming action is pressed, false for Cancel and null
  /// when it is dismissed.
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
                  onConfirmPressed: () => Navigator.of(dialogContext).pop(true),
                  onCancelPressed: () => Navigator.of(dialogContext).pop(false),
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Raises a [LedgerDialog] with [actions] as [show] raises one. A press
  /// closes it with that action's [LedgerDialogAction.value], then runs its
  /// [LedgerDialogAction.onPressed]; it completes with null when the scrim,
  /// Escape or the system back dismisses it.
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
    return Semantics(
      scopesRoute: !raised,
      namesRoute: !raised,
      explicitChildNodes: true,
      label: raised ? null : ledgerTextOf(title),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _margin),
        child: ConstrainedBox(
          constraints: so.sized(const BoxConstraints(maxWidth: _width)),
          child: Material(
            type: MaterialType.transparency,
            child: DecoratedBox(
              decoration: so.paper(
                BoxDecoration(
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
