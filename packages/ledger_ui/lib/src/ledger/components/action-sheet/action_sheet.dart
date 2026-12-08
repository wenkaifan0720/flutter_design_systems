/// A short list of actions raised from the bottom of the screen, in Ledger's
/// hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../button/button.dart';
import '../pressable/pressable.dart';
import '../sheet.dart';
import '../../parts/end_glyph.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

/// One action of a [LedgerActionSheet]: its [label], the [value] it answers
/// with, an icon, and whether it cannot be taken back.
@immutable
class LedgerSheetAction<T> {
  /// An action labelled [label] answering [value].
  const LedgerSheetAction(
    this.label, {
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final String label;

  /// What choosing it answers.
  final T value;

  /// A glyph before its text.
  final Widget? icon;

  /// Whether it cannot be taken back: set in the vermilion.
  final bool isDestructiveAction;
}

/// The actions of an action sheet (what to do with a receipt: Replace the
/// photo, Download, Delete), drawn in place: [message] in the secondary text colour
/// over them, then each action a line 52 tall under a hairline, its glyph and
/// its text in the medium, the vermilion for one that cannot be taken
/// back, the darker paper under a pointer or a press. [onSelected] gets the
/// action's value. [LedgerActionSheet.show] raises them on a sheet with Cancel at
/// its foot.
///
/// ```dart
/// LedgerActionSheet<String>(actions: const [LedgerSheetAction('Download', value: 'download')], onSelected: (v) {})
/// ```
class LedgerActionSheet<T> extends StatelessWidget {
  /// The [actions], each answering [onSelected].
  const LedgerActionSheet({
    required this.actions,
    required this.onSelected,
    this.message,
    this.style,
    super.key,
  });

  /// The actions, in order; the one that cannot be taken back last.
  final List<LedgerSheetAction<T>> actions;

  /// Called with the action chosen.
  final ValueChanged<T> onSelected;

  /// The text over the actions.
  final Widget? message;

  /// Its look, over `components.menu`.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerSheetAction<T>>('actions', actions))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(ledgerSlotProperty('message', message, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message case final m?)
          Padding(
            padding: const EdgeInsets.only(bottom: LedgerSpacing.s12),
            child: ledgerText(
              m,
              style: LedgerStyleOf([
                style,
                t.components.menu,
              ], const {}).textStyleOver(t.bodySmall.colored(t.textSecondary)),
            ),
          ),
        for (final a in actions)
          LedgerPressable(
            onTap: () => onSelected(a.value),
            semanticLabel: a.label,
            child: Builder(
              builder: (context) {
                final hot = LedgerPressStates.isHot(context);
                final so = LedgerStyleOf(
                  [style, t.components.menu],
                  {
                    ...LedgerPressStates.of(context),
                    if (a.isDestructiveAction) WidgetState.error,
                  },
                );
                final ink =
                    so.foregroundColor ??
                    (a.isDestructiveAction ? t.danger : t.textPrimary);
                return Container(
                  constraints: so.sized(
                    BoxConstraints(
                      minHeight: t.density.height(_line, least: 24),
                    ),
                  ),
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(horizontal: LedgerSpacing.s8),
                  decoration: BoxDecoration(
                    color: hot ? t.selectedFill : null,
                    borderRadius: ledgerGivesCorners(so)
                        ? ledgerRadius(t, so, RawCorner.none)
                        : null,
                    border: Border(
                      top:
                          so.side ??
                          BorderSide(color: so.sideColor ?? t.hairline),
                    ),
                  ),
                  child: Row(
                    spacing: LedgerSpacing.s12,
                    children: [
                      if (a.icon case final icon?)
                        ledgerIcon(
                          context,
                          icon,
                          size: so.iconSize ?? LedgerIconSize.i18,
                          color: ink,
                        ),
                      Expanded(
                        child: Text(
                          a.label,
                          style: so.textStyleIn(t.rowTitle, ink),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  static const double _line = 52;

  /// Raises [actions] on a sheet titled [title] (on a phone off the bottom edge,
  /// at desktop width as a dialog) with Cancel at its foot. Completes with the
  /// value of the action chosen; null when it is cancelled or dismissed.
  ///
  /// ```dart
  /// final act = await LedgerActionSheet.show<String>(context, title: 'Receipt', actions: const [LedgerSheetAction('Delete', value: 'delete', isDestructiveAction: true)]);
  /// ```
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<LedgerSheetAction<T>> actions,
    String? message,
    String? cancelLabel,
  }) => LedgerSheet.show<T>(
    context,
    title: title,
    close: false,
    builder: (sheetContext) => [
      LedgerActionSheet<T>(
        actions: actions,
        message: message == null ? null : Text(message),
        onSelected: (v) => Navigator.of(sheetContext).pop(v),
      ),
    ],
    foot: (footContext) => [
      LedgerButton(
        Text(
          cancelLabel ??
              RawWidgetsLocalizations.of(footContext).cancelButtonLabel,
        ),
        onPressed: () => Navigator.of(footContext).pop(),
      ),
    ],
  );
}
