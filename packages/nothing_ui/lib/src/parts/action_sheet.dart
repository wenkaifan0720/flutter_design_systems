import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';

/// An action of a [NothingActionSheet].
///
/// {@category Overlays}
@immutable
class NothingSheetAction {
  /// An action called [label].
  const NothingSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final String label;

  /// Called after the sheet has closed; null disables it.
  final VoidCallback? onPressed;

  /// The icon before its label.
  final Widget? icon;

  /// Whether it deletes something: its label is red.
  final bool isDestructiveAction;
}

/// A short list of actions at the bottom of a phone, with a cancel button. Open
/// it with [showNothingActionSheet]. On a wide window, use a [NothingMenu].
///
/// {@category Overlays}
class NothingActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const NothingActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions.
  final List<NothingSheetAction> actions;

  /// Called when the cancel button is pressed.
  final VoidCallback onCancel;

  /// What the actions are for.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// The label of the cancel button; null is "Cancel" in the app's language.
  final Widget? cancelLabel;

  /// Its style, over [NothingThemeData.sheetStyle]: the background, the text
  /// and the corners.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).sheetStyle];
    final part = NothingPart(context, layers, const {});
    final c = part.colors;
    final type = part.type;
    Widget piece(List<Widget> rows) => part.surface(
      NothingFace(fill: c.panel, radius: part.corners.sheet),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: piece([
                if (title != null || message != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    child: Column(
                      children: [
                        if (title case final words?)
                          Semantics(
                            header: true,
                            child: nothingWords(
                              words,
                              style: type.body,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (message case final words?)
                          nothingWords(
                            words,
                            style: type.secondary,
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final action in actions)
                          _Row(
                            label: Text(action.label),
                            icon: action.icon,
                            isDestructiveAction: action.isDestructiveAction,
                            onPressed: action.onPressed,
                            layers: layers,
                          ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            piece([
              _Row(
                label:
                    cancelLabel ??
                    Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
                strong: true,
                onPressed: onCancel,
                layers: layers,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onPressed,
    required this.layers,
    this.icon,
    this.strong = false,
    this.isDestructiveAction = false,
  });

  final Widget label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final List<NothingStyle?> layers;
  final bool strong;
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) {
      final part = NothingPart(context, [
        for (final layer in layers) nothingItemStyle(layer),
      ], states);
      final type = part.type;
      final ink = part.ink(
        isDestructiveAction ? part.dangerText : part.colors.ink,
      );
      return NothingPressable(
        child: Padding(
          // Its pill stays within the round corners of the piece.
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: part.surface(
            NothingFace(
              fill: part.rowMark,
              radius: math.max(0, part.corners.sheet - 6),
              focusGap: -2,
            ),
            rim: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: nothingWords(
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon case final glyph?) ...[
                        glyph,
                        const SizedBox(width: 12),
                      ],
                      Flexible(child: label),
                    ],
                  ),
                  style: part.text(
                    strong
                        ? type.body.copyWith(
                            fontWeight: FontWeight.w500,
                            fontVariations: const [FontVariation.weight(500)],
                          )
                        : type.body,
                    ink,
                  ),
                  iconSize: 22,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Opens a [NothingActionSheet] with [actions] at the bottom of the window. The
/// chosen action is called after it has closed.
///
/// ```dart
/// showNothingActionSheet(
///   context: context,
///   title: const Text('Proof the studio map'),
///   actions: [
///     NothingSheetAction('Duplicate', onPressed: duplicate),
///     NothingSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showNothingActionSheet({
  required BuildContext context,
  required List<NothingSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  NothingStyle? style,
}) async {
  final theme = NothingOverPage.themeOf(context);
  final dressed = nothingRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<NothingSheetAction>(
        RawBottomSheetRoute<NothingSheetAction>(
          // Over the navigation bar, as on every phone.
          coversNavigationBar: true,
          motion: nothingSheetMotion,
          closeMotion: nothingSheetMotion,
          useSafeArea: true,
          // Its card is at most 480 wide, with 12 at each side.
          constraints: const BoxConstraints(maxWidth: 504),
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => dressed(
            NothingActionSheet(
              title: title,
              message: message,
              cancelLabel: cancelLabel,
              onCancel: details.close,
              style: style,
              actions: [
                for (final action in actions)
                  NothingSheetAction(
                    action.label,
                    icon: action.icon,
                    isDestructiveAction: action.isDestructiveAction,
                    onPressed: action.onPressed == null
                        ? null
                        : () => Navigator.of(context).pop(action),
                  ),
              ],
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}
