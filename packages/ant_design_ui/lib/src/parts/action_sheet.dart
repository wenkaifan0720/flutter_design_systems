import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'route_theme.dart';

/// An action of an [AntActionSheet].
///
/// {@category Overlays}
@immutable
class AntAction {
  /// An action with [label].
  const AntAction(
    this.label, {
    required this.onPressed,
    this.description,
    this.danger = false,
    this.chosen = false,
  });

  /// The label.
  final String label;

  /// Called when the action is pressed, after the sheet has closed; null
  /// disables it.
  final VoidCallback? onPressed;

  /// A second line below the label.
  final String? description;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool danger;

  /// Whether it is the current choice. It is then bold.
  final bool chosen;
}

/// A sheet at the bottom of a phone with actions for one thing and a Cancel
/// button. [showAntActionSheet] opens one.
///
/// At a button, an [AntDropdown] is better: it opens a menu, and on a phone
/// this sheet.
///
/// {@category Overlays}
class AntActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const AntActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.extra,
    this.cancelLabel,
    this.style,
  });

  /// The actions.
  final List<AntAction> actions;

  /// Called when Cancel is pressed.
  final VoidCallback onCancel;

  /// What the actions are for, shown above them.
  final Widget? extra;

  /// The label of the Cancel button; "Cancel" in the app's language when null.
  final Widget? cancelLabel;

  /// Its style, over [AntThemeData.actionSheetStyle]. `foregroundColor` and
  /// `textStyle` are for the actions.
  ///
  /// Uses only these, `backgroundColor`, the border, `borderRadius`, `shadows`
  /// and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).actionSheetStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final corner = Radius.circular(part.corners.lg);
    final face = AntFace(
      fill: c.container,
      // All round in the middle of a window.
      corners: BorderRadius.vertical(
        top: corner,
        bottom: RawBottomSheetRoute.isDialogOf(context) ? corner : Radius.zero,
      ),
    );
    final about = extra;
    return part.surface(
      face,
      child: RawClipRRect(
        borderRadius: part.cornersOf(face),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (about != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 18,
                ),
                child: Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.type.base.copyWith(
                      color: c.textTertiary,
                      height: antOwnLine,
                    ),
                    textAlign: TextAlign.center,
                    child: about,
                  ),
                ),
              ),
              AntHairline(color: c.border),
            ],
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, action) in actions.indexed) ...[
                      if (i > 0) AntHairline(color: c.border),
                      _Row(
                        label: Text(action.label),
                        description: action.description,
                        danger: action.danger,
                        strong: action.chosen,
                        onPressed: action.onPressed,
                        layers: layers,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AntHairline(color: c.border),
            ColoredBox(color: c.fillTertiary, child: const SizedBox(height: 8)),
            _Row(
              label:
                  cancelLabel ??
                  Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
              onPressed: onCancel,
              layers: layers,
            ),
            const SafeArea(top: false, child: SizedBox.shrink()),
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
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    this.description,
    this.danger = false,
    this.strong = false,
    required this.onPressed,
    required this.layers,
  });

  final Widget label;
  final String? description;
  final bool danger, strong;
  final VoidCallback? onPressed;
  final List<AntStyle?> layers;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    selected: strong,
    semanticSelected: strong ? true : null,
    mouseCursor: AntPart.cursor(layers, enabled: onPressed != null),
    builder: (context, states, _) {
      final part = AntPart(context, [antInnerStyle(layers)], states);
      final c = part.colors;
      final own = RawStyleOf(layers, states).backgroundColor;
      final more = description;
      return AntSurface(
        face: AntFace(
          fill: own ?? (part.isPressed ? c.border : c.container),
          veil: own != null && part.isPressed ? antVeil : null,
          radius: 0,
          focus: part.isFocused && !part.isDisabled,
          focusGap: -3,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Opacity(
            opacity: part.isDisabled ? antOffShare : 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DefaultTextStyle(
                  style: part.text(
                    part.type.heading4.copyWith(
                      fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                      height: antOwnLine,
                    ),
                    part.ink(danger ? c.error.base : c.text),
                  ),
                  textAlign: TextAlign.center,
                  child: label,
                ),
                if (more != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      more,
                      textAlign: TextAlign.center,
                      style: part.type.base.copyWith(
                        fontSize: part.type.base.fontSize! * 14 / 15,
                        color: c.textTertiary,
                        height: antOwnLine,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Opens an [AntActionSheet] with [actions] at the bottom of the screen. In a
/// window of [dialogFrom] or wider it is a dialog in the middle; null keeps it
/// at the bottom.
///
/// ```dart
/// showAntActionSheet(
///   context: context,
///   extra: const Text('Proof the studio map'),
///   actions: [
///     AntAction('Duplicate', onPressed: duplicate),
///     AntAction('Delete', danger: true, onPressed: delete),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showAntActionSheet({
  required BuildContext context,
  required List<AntAction> actions,
  Widget? extra,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
  AntStyle? style,
}) async {
  final theme = AntTheme.of(context);
  final dressed = antRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<AntAction>(
        RawBottomSheetRoute<AntAction>(
          motion: antPopupMotion,
          barrierBuilder: antPhoneMask(
            theme.colors.mask,
            motion: antPopupMotion,
          ),
          barrierColor: theme.colors.mask,
          semanticLabel: semanticLabel,
          coversNavigationBar: true,
          useSafeArea: true,
          dialogFrom: dialogFrom,
          builder: (context, details) => dressed(
            Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: AntActionSheet(
                  extra: extra,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  style: style,
                  actions: [
                    for (final action in actions)
                      AntAction(
                        action.label,
                        description: action.description,
                        danger: action.danger,
                        chosen: action.chosen,
                        onPressed: action.onPressed == null
                            ? null
                            : () => Navigator.of(context).pop(action),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed?.call();
}
