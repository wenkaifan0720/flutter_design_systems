import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/fading.dart';
import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'route_theme.dart';

// The grip at a bottom sheet's top: it grows a little while it is held.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<OneStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = OnePart(context, layers, states);
      final c = part.colors;
      return SizedBox(
        height: 20,
        child: Center(
          child: OneSprung(
            value: states.contains(WidgetState.dragged) || part.isPressed
                ? 1.15
                : 1,
            motion: OneMotion.grow,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: OneSurface(
              states: states,
              feel: part.feel,
              face: OneFace(
                fill: c.grip,
                radius: 2,
                line: part.isFocused ? 1 : 0,
              ),
              child: const SizedBox(width: 36, height: 4),
            ),
          ),
        ),
      );
    },
  );
}

// A sheet's title, with what stands at its end.
Widget? _head(
  OnePart part,
  Widget? title,
  VoidCallback? onClose,
  Widget? trailing,
) {
  if (title == null && onClose == null && trailing == null) return null;
  return Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 14, 10),
    child: Row(
      children: [
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Semantics(
                    header: true,
                    child: DefaultTextStyle(
                      style: part.text(
                        part.theme.textTheme.title,
                        part.ink(part.colors.ink),
                      ),
                      child: title,
                    ),
                  ),
                ),
        ),
        ?trailing,
        if (onClose != null)
          Builder(
            builder: (context) => OneIconButton.plain(
              icon: const OneIcon(OneIcons.close),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .closeButtonLabel,
              onPressed: onClose,
            ),
          ),
      ],
    ),
  );
}

Widget _body(
  BuildContext context,
  OnePart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required Widget? trailing,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
}) {
  final foot = oneFoot(actions, gap: 16);
  return RawScrollingBody(
    minChildHeight: oneFieldRoom(context),
    childMayScroll: true,
    controller: controller,
    expand: expand,
    padding: EdgeInsets.only(top: padding.top, bottom: padding.bottom),
    top: _head(part, title, onClose, trailing),
    bottom: foot == null
        ? null
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: foot,
          ),
    child: Padding(
      padding: EdgeInsets.only(left: padding.left, right: padding.right),
      child: DefaultTextStyle(style: part.theme.textTheme.body, child: child),
    ),
  );
}

// How far what a sheet holds stands from its sides: at the title's edge, or
// where rows with a face of their own stand.
double _sides(Widget? title) => title == null ? 10 : 24;

/// A sheet at the bottom of the window, with a title and buttons. Open it with [showOneBottomSheet].
///
/// {@category Overlays}
class OneSheet extends StatelessWidget {
  /// A sheet with [child].
  const OneSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.trailing,
    this.scrollController,
    this.style,
    required this.child,
  });

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, the main one last.
  final List<Widget> actions;

  /// Called by the close button; null shows none.
  final VoidCallback? onClose;

  /// What is at the end of the title, such as a button that saves, or a menu.
  final Widget? trailing;

  /// The scroll controller of [child], so that a drag moves the sheet when the content is at its top.
  final ScrollController? scrollController;

  /// Its style, over [OneThemeData.sheetStyle]: the background, the text of the title, the corners and the space
  /// inside.
  final OneStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).sheetStyle];
    final part = OnePart(context, layers, const {});
    final sides = _sides(title);
    final padding = part.padding(EdgeInsets.fromLTRB(sides, 0, sides, 15));
    return OneGround(
      kind: OneGroundKind.sheet,
      child: OneSurface(
        states: part.states,
        feel: part.feel,
        face: part.face(OneFace(fill: part.colors.sheet)),
        child: SafeArea(
          top: false,
          bottom: false,
          minimum: EdgeInsets.only(bottom: padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (RawBottomSheetRoute.isDialogOf(context))
                const SizedBox(height: 16)
              else
                _Grip(layers: layers),
              Flexible(
                child: _body(
                  context,
                  part,
                  title: title,
                  onClose: onClose,
                  trailing: trailing,
                  actions: actions,
                  controller: scrollController,
                  padding: padding.copyWith(bottom: 0),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Opens a [OneSheet] that [builder] builds, and returns what it was closed with. It can be dragged between
/// [snapSizes], and down to close it.
///
/// In a window that is [dialogFrom] wide it is a dialog in the middle, with a close button; null keeps it at the
/// bottom.
///
/// [trailing] is at the end of the title, such as a button that saves, or a menu.
///
/// ```dart
/// showOneBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showOneBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  Widget? trailing,
  bool barrierDismissible = true,
  bool? showCloseButton,
  List<double>? snapSizes,
  double maxWidth = 560,
  double? dialogFrom = 600,
  OneStyle? style,
}) {
  final theme = OneTheme.of(context);
  final dressed = oneRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    OneBottomRoute<T>(
      snapSizes: snapSizes,
      useSafeArea: true,
      dialogFrom: dialogFrom,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SafeArea(
              top: false,
              // A low window has no room to spare; round a dialog the route
              // leaves it.
              minimum: details.isDialog
                  ? EdgeInsets.zero
                  : EdgeInsets.fromLTRB(
                      10,
                      0,
                      10,
                      MediaQuery.sizeOf(context).height < 480 ? 10 : 22,
                    ),
              child: OneSheet(
                title: title,
                actions: actions,
                onClose: showCloseButton ?? details.isDialog
                    ? details.close
                    : null,
                trailing: trailing,
                scrollController: details.scrollController,
                style: style,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A sheet at the side of the window, for details or for the navigation of an app on a phone. Open it with
/// [showOneSideSheet].
///
/// {@category Overlays}
class OneSideSheet extends StatelessWidget {
  /// A sheet at [edge] with [child].
  const OneSideSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
    required this.child,
  });

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, the main one last.
  final List<Widget> actions;

  /// Called by the close button; null shows none.
  final VoidCallback? onClose;

  /// The side it is at.
  final RawSheetEdge edge;

  /// Its style, over [OneThemeData.sheetStyle]: the background, the text of the title, the corners and the space
  /// inside.
  final OneStyle? style;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).sheetStyle,
    ], const {});
    final sides = _sides(title);
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    // It stands clear of the window's edges.
    return Padding(
      padding: EdgeInsets.fromLTRB(atLeft ? 10 : 0, 10, atLeft ? 0 : 10, 10),
      child: OneGround(
        kind: OneGroundKind.sheet,
        child: OneSurface(
          states: part.states,
          feel: part.feel,
          face: part.face(OneFace(fill: part.colors.side, lift: OneLift.high)),
          child: SafeArea(
            child: _body(
              context,
              part,
              title: title,
              onClose: onClose,
              trailing: null,
              actions: actions,
              padding: part.padding(EdgeInsets.fromLTRB(sides, 12, sides, 12)),
              expand: true,
              child: child,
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
      ..add(EnumProperty<RawSheetEdge>('edge', edge))
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Opens a [OneSideSheet] that [builder] builds, and returns what it was closed with. It is [width] wide, or 56 less
/// than the window. It can be dragged back out to close it. The page behind it is only dimmed with a [barrierColor].
///
/// ```dart
/// showOneSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showOneSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 321,
  Color? barrierColor,
  bool barrierDismissible = true,
  bool showCloseButton = false,
  OneStyle? style,
}) {
  final theme = OneTheme.of(context);
  final dressed = oneRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    _SideRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor ?? theme.colors.page.withValues(alpha: 0),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: OneSideSheet(
            title: title,
            actions: actions,
            edge: edge,
            onClose: showCloseButton ? sheet.close : null,
            style: style,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

class _SideRoute<T> extends RawSideSheetRoute<T> with OneRouteFade<T> {
  _SideRoute({
    required super.builder,
    super.edge,
    super.width,
    super.barrierDismissible,
    super.barrierColor,
    super.semanticLabel,
  });

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => OneOverBar(
    child: super.buildPage(context, animation, secondaryAnimation),
  );
}
