import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/outline.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'list_tile.dart';
import 'opening.dart';
import 'route_theme.dart';

/// An action of a [OneActionSheet].
///
/// {@category Overlays}
@immutable
class OneSheetAction {
  /// An action called [label].
  const OneSheetAction(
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
/// it with [showOneActionSheet]. On a wide window, use a [OneMenu].
///
/// {@category Overlays}
class OneActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const OneActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions.
  final List<OneSheetAction> actions;

  /// Called when the cancel button is pressed.
  final VoidCallback onCancel;

  /// What the actions are for.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// The label of the cancel button; null is "Cancel" in the app's language.
  final Widget? cancelLabel;

  /// Its style, over [OneThemeData.sheetStyle]: the background, the text and
  /// the corners.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).sheetStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final feel = part.feel.asStyle();
    final room = part.padding(const EdgeInsets.symmetric(horizontal: 24));
    return SafeArea(
      top: false,
      // Round a dialog the route leaves the room.
      minimum: RawBottomSheetRoute.isDialogOf(context)
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(10, 0, 10, 22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: OneGround(
          kind: OneGroundKind.sheet,
          child: part.surface(
            OneFace(fill: c.sheet),
            child: OneCut(
              face: part.face(OneFace(fill: c.sheet)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title case final words?)
                    Padding(
                      padding: room + const EdgeInsets.only(top: 24),
                      child: Semantics(
                        header: true,
                        child: oneWords(
                          words,
                          style: part.text(type.title, part.ink(c.ink)),
                        ),
                      ),
                    ),
                  if (message case final words?)
                    Padding(
                      padding:
                          room +
                          EdgeInsets.only(top: title == null ? 23 : 11.5),
                      child: oneWords(
                        words,
                        style: type.reading.copyWith(
                          fontSize: 14.6,
                          height: 22.7 / 14.6,
                          color: c.ink,
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final action in actions)
                            // From side to side of the sheet, which cuts it.
                            OneRowPlace(
                              corners: OneRoundedCorners.none,
                              child: OneListTile(
                                leading: action.icon,
                                title: Text(action.label),
                                onTap: action.onPressed,
                                style: OneStyle(
                                  // At the title's edge.
                                  padding: const WidgetStatePropertyAll(
                                    EdgeInsets.symmetric(horizontal: 24),
                                  ),
                                  foregroundColor: action.isDestructiveAction
                                      ? WidgetStatePropertyAll(c.danger)
                                      : null,
                                  iconColor: action.isDestructiveAction
                                      ? WidgetStatePropertyAll(c.danger)
                                      : null,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 15),
                    child: oneFoot([
                      OneButton.text(
                        onPressed: onCancel,
                        style: feel,
                        child:
                            cancelLabel ??
                            Text(
                              RawWidgetsLocalizations.of(context)
                                  .cancelButtonLabel,
                            ),
                      ),
                    ]),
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
      ..add(IntProperty('actions', actions.length))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Opens a [OneActionSheet] with [actions] at the bottom of the window, or in
/// the middle of one that is [dialogFrom] wide. The chosen action is called
/// after it has closed.
///
/// ```dart
/// showOneActionSheet(
///   context: context,
///   title: const Text('Proof the studio map'),
///   actions: [
///     OneSheetAction('Duplicate', onPressed: duplicate),
///     OneSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showOneActionSheet({
  required BuildContext context,
  required List<OneSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
  OneStyle? style,
}) async {
  final theme = OneTheme.of(context);
  final dressed = oneRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<OneSheetAction>(
        OneBottomRoute<OneSheetAction>(
          useSafeArea: true,
          // Its card is at most 480 wide, with 10 at each side.
          constraints: const BoxConstraints(maxWidth: 500),
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => dressed(
            OneActionSheet(
              title: title,
              message: message,
              cancelLabel: cancelLabel,
              onCancel: details.close,
              style: style,
              actions: [
                for (final action in actions)
                  OneSheetAction(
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
