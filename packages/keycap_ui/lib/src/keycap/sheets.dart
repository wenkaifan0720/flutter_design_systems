/// A sheet at the side of the screen, and a sheet with a few actions.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'overlays.dart';
import 'parts/field_room.dart';
import 'route_theme.dart';
import 'select.dart';
import 'theme.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart' show RawSheetEdge;

/// A sheet at the side of the screen, with a [title], a close button, a [child] and buttons in [footer]. Show it with
/// [showKeycapSideSheet]. It is for a wide window; on a phone, use a [KeycapSheet].
///
/// ```dart
/// showKeycapSideSheet(context: context, title: const Text('Filters'), builder: (context) => filters)
/// ```
class KeycapSideSheet extends StatelessWidget {
  /// A side sheet with [child].
  const KeycapSideSheet({
    super.key,
    required this.child,
    this.title,
    this.semanticLabel,
    this.onClose,
    this.footer = const [],
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// The content. It scrolls when it is too long.
  final Widget child;

  /// The title, usually a [Text].
  final Widget? title;

  /// The name for a screen reader; null uses the text of [title].
  final String? semanticLabel;

  /// Called by the close button; null shows no close button.
  final VoidCallback? onClose;

  /// The buttons at the bottom, side by side.
  final List<Widget> footer;

  /// The edge it slides in from; the end by default, which is the left in a right-to-left language.
  final RawSheetEdge edge;

  /// The style; it overrides [KeycapThemeData.dialogStyle]. Uses only `backgroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final media = MediaQuery.of(context);
    final r = Radius.circular(theme.radius(RawCorner.medium));
    final atLeft =
        (edge == RawSheetEdge.start) ==
        (Directionality.of(context) == TextDirection.ltr);
    // Rounded on the side that faces the page.
    final radius = atLeft
        ? BorderRadius.horizontal(right: r)
        : BorderRadius.horizontal(left: r);
    return RawPageSemantics(
      label: semanticLabel ?? keycapTextOf(title),
      child: keycapSized(
        layered,
        KeycapPanel(
          color: layered.backgroundColor,
          radius: radius,
          child: Padding(
            padding: EdgeInsets.only(
              top: media.padding.top,
              bottom: media.padding.bottom,
            ),
            child: RawScrollingBody(
              minChildHeight: keycapFieldRoom(context),
              expand: true,
              top: Padding(
                // The close key ends on the content's edge.
                padding: const EdgeInsetsDirectional.fromSTEB(
                  KeycapSpacing.large,
                  KeycapSpacing.regular,
                  KeycapSpacing.large,
                  0,
                ),
                // At least the close key's finger floor high; taller when
                // large text takes the title to two lines.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: RawTapTargets.of(context).touch.height,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: title == null
                            ? const SizedBox()
                            : Semantics(
                                header: true,
                                child: keycapText(
                                  title!,
                                  maxLines: 2,
                                  style: theme.textTheme.heading
                                      .merge(layered.textStyle)
                                      .copyWith(
                                        color:
                                            layered.textStyle?.color ??
                                            theme.colors.text,
                                      ),
                                ),
                              ),
                      ),
                      if (onClose != null)
                        KeycapIconButton(
                          icon: keycapGlyph(context, RawGlyph.close),
                          semanticLabel: words.closeButtonLabel,
                          onPressed: onClose,
                          style: const KeycapStyle(
                            minimumSize: WidgetStatePropertyAll(
                              Size.square(40),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              bottom: footer.isEmpty
                  ? null
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(
                        KeycapSpacing.large,
                        0,
                        KeycapSpacing.large,
                        KeycapSpacing.large,
                      ),
                      child: Row(
                        children: [
                          for (final (i, a) in footer.indexed) ...[
                            if (i > 0)
                              const SizedBox(width: KeycapSpacing.small),
                            Expanded(child: a),
                          ],
                        ],
                      ),
                    ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(KeycapSpacing.large),
                child: child,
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
    properties.add(
      DiagnosticsProperty<Widget>('title', title, defaultValue: null),
    );
  }
}

/// Shows a [KeycapSideSheet] over the page, and completes with the value it is closed with. A swipe to its edge, a
/// press outside and Escape close it.
///
/// ```dart
/// showKeycapSideSheet(context: context, title: const Text('Filters'), builder: (context) => filters)
/// ```
Future<T?> showKeycapSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
}) {
  final theme = KeycapTheme.of(context);
  final dressed = keycapRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.sheetSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.sheetSpring.stiffness,
      ),
      edge: edge,
      width: width,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel ?? keycapTextOf(title),
      builder: (context, sheet) => dressed(
        KeycapSideSheet(
          title: title,
          semanticLabel: semanticLabel,
          footer: footer,
          edge: edge,
          onClose: sheet.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// An action of [showKeycapActionSheet].
@immutable
class KeycapSheetAction {
  /// An action with [label].
  const KeycapSheetAction(
    this.label, {
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.semanticLabel,
  });

  /// The label.
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Called when it is pressed; [showKeycapActionSheet] closes the sheet first.
  final VoidCallback onPressed;

  /// Whether it destroys something. Its button is then red.
  final bool isDestructiveAction;

  /// An icon before the label.
  final Widget? icon;
}

/// A few actions for one thing, at the bottom of a phone or in the middle of a wide window. Open it with
/// [showKeycapActionSheet].
///
/// ```dart
/// KeycapActionSheet(actions: [KeycapSheetAction(const Text('Duplicate'), onPressed: duplicate)], onCancel: () => Navigator.pop(context))
/// ```
class KeycapActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const KeycapActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions, in order.
  final List<KeycapSheetAction> actions;

  /// Called when the button to cancel is pressed.
  final VoidCallback onCancel;

  /// The title, such as what the actions are for.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// The label of that button; null says "Cancel" in the user's language.
  final Widget? cancelLabel;

  /// The style; it overrides [KeycapThemeData.dialogStyle]. Uses only `backgroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dialogStyle], const {});
    final media = MediaQuery.of(context);
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: keycapConstraints(layered, maxWidth: KeycapSheet.maxWidth),
      child: Semantics(
        explicitChildNodes: true,
        child: KeycapPanel(
          color: layered.backgroundColor,
          radius: keycapSheetRadius(context),
          extendBelow:
              keycapSheetScroll(context) != null &&
                  !RawBottomSheetRoute.isDialogOf(context)
              ? 48
              : 0,
          child: RawScrollingBody(
            controller: keycapSheetScroll(context),
            // An action at least.
            minChildHeight: keycapFieldRoom(context),
            padding:
                layered
                    .padding(Directionality.of(context))
                    ?.add(EdgeInsets.only(bottom: media.padding.bottom)) ??
                EdgeInsets.fromLTRB(
                  KeycapSpacing.regular,
                  KeycapSpacing.regular,
                  KeycapSpacing.regular,
                  KeycapSpacing.regular + media.padding.bottom,
                ),
            top: title == null && message == null
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null)
                        Semantics(
                          header: true,
                          child: keycapText(
                            title!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.label
                                .merge(layered.textStyle)
                                .copyWith(
                                  color:
                                      layered.textStyle?.color ?? c.textMuted,
                                ),
                          ),
                        ),
                      if (message != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: KeycapSpacing.tight,
                          ),
                          child: keycapText(
                            message!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.secondary,
                          ),
                        ),
                      const SizedBox(height: KeycapSpacing.small),
                    ],
                  ),
            bottom: Padding(
              padding: const EdgeInsets.only(top: KeycapSpacing.regular),
              child: KeycapButton(
                onPressed: onCancel,
                child: cancelLabel ?? Text(words.cancelButtonLabel),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final a in actions)
                  RawButton(
                    onPressed: a.onPressed,
                    semanticLabel: a.semanticLabel ?? keycapTextOf(a.label),
                    excludeSemantics:
                        (a.semanticLabel ?? keycapTextOf(a.label)) != null,
                    builder: (context, states, _) => KeycapMenuRow(
                      label: a.label,
                      height: theme.controlHeight,
                      isDestructiveAction: a.isDestructiveAction,
                      leading: a.icon,
                      highlighted:
                          states.contains(WidgetState.focused) ||
                          states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Shows a [KeycapActionSheet] with [actions] at the bottom of the screen. The chosen action runs after the sheet has
/// closed.
///
/// In a window of [dialogFrom] or wider it is in the middle, like a dialog; null keeps it at the bottom.
///
/// ```dart
/// showKeycapActionSheet(context: context, title: const Text('Garden plan'), actions: [KeycapSheetAction(const Text('Delete'), isDestructiveAction: true, onPressed: delete)])
/// ```
Future<void> showKeycapActionSheet({
  required BuildContext context,
  required List<KeycapSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
}) => showKeycapSheet<void>(
  context: context,
  dialogFrom: dialogFrom,
  semanticLabel: semanticLabel ?? keycapTextOf(title),
  builder: (sheetContext) => KeycapActionSheet(
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    onCancel: () => Navigator.of(sheetContext).pop(),
    actions: [
      for (final a in actions)
        KeycapSheetAction(
          a.label,
          isDestructiveAction: a.isDestructiveAction,
          icon: a.icon,
          semanticLabel: a.semanticLabel,
          onPressed: () {
            Navigator.of(sheetContext).pop();
            a.onPressed();
          },
        ),
    ],
  ),
);
