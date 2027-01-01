import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'route_theme.dart';

// A sheet comes up in a quarter of a second and leaves a little faster, on
// Spectrum's curves. From where a finger lets it go a spring takes it on.
const RawMotion _motion = RawMotion.timed(
  duration: Duration(milliseconds: 250),
  curve: spectrumEaseOut,
  exact: true,
);
const RawMotion _closeMotion = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  curve: FlippedCurve(spectrumEaseIn),
  exact: true,
);

// The grip at a bottom sheet's top: darker while a finger or a pointer holds
// it.
class _Grip extends StatelessWidget {
  const _Grip({required this.layers});

  final List<SpectrumStyle?> layers;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) {
      final part = SpectrumPart(context, layers, states);
      final c = part.colors;
      final held = states.contains(WidgetState.dragged) || part.isPressed;
      return SizedBox(
        height: 24,
        child: Center(
          child: SpectrumSurface(
            face: SpectrumFace(
              fill: c.gray[held || part.isHovered ? 500 : 400],
              radius: 2,
              focus: part.isFocused,
            ),
            child: const SizedBox(width: 36, height: 4),
          ),
        ),
      );
    },
  );
}

// Whether a sheet stands clear of the window's foot, with all its corners round:
// in the middle, or over the foot of a wide window.
bool _floats(BuildContext context) =>
    RawBottomSheetRoute.isDialogOf(context) ||
    MediaQuery.sizeOf(context).width >= 900;

// A sheet's title and its button to close at the end: a sheet at the foot has
// its title in the middle, one at the side at the start, as a dialog.
Widget? _head(
  SpectrumPart part,
  Widget? title,
  VoidCallback? onClose, {
  required bool centered,
}) {
  if (title == null && onClose == null) return null;
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        // The title keeps the middle of the sheet.
        if (centered && onClose != null) SizedBox(width: part.height + 8),
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.text(
                      part.type.title.l,
                      part.ink(part.colors.heading),
                    ),
                    textAlign: centered ? TextAlign.center : null,
                    child: title,
                  ),
                ),
        ),
        if (onClose != null) ...[
          const SizedBox(width: 8),
          SpectrumCloseButton(onPressed: onClose),
        ],
      ],
    ),
  );
}

Widget _body(
  BuildContext context,
  SpectrumPart part, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> actions,
  required EdgeInsets padding,
  ScrollController? controller,
  bool expand = false,
  bool centered = false,
}) => RawScrollingBody(
  // Room for a field and its name while the keyboard is up.
  minChildHeight: MediaQuery.textScalerOf(context).scale(40) + 40,
  childMayScroll: true,
  controller: controller,
  expand: expand,
  padding: padding,
  top: _head(part, title, onClose, centered: centered),
  bottom: actions.isEmpty
      ? null
      : Padding(
          padding: const EdgeInsets.only(top: 20),
          child: RawWrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: actions,
          ),
        ),
  child: DefaultTextStyle(style: part.type.body.s, child: child),
);

/// The content of a sheet at the bottom of the window, with a title and
/// buttons. [showSpectrumBottomSheet] shows one already.
///
/// {@category Overlays}
class SpectrumSheet extends StatelessWidget {
  /// A sheet with [child].
  const SpectrumSheet({
    super.key,
    this.title,
    this.actions = const [],
    this.onClose,
    this.scrollController,
    this.style,
    required this.child,
  });

  /// The title.
  final Widget? title;

  /// The buttons at the bottom, with the main one last.
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The controller for scrolling [child]. With that of the route, a drag at
  /// the top of the content moves the sheet.
  final ScrollController? scrollController;

  /// Its style, over [SpectrumThemeData.sheetStyle]. `foregroundColor` and
  /// `textStyle` change only the title.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).sheetStyle];
    final part = SpectrumPart(context, layers, const {});
    final floats = _floats(context);
    final padding = part.padding(
      EdgeInsets.fromLTRB(
        floats ? 32 : 16,
        floats ? 32 : 0,
        floats ? 32 : 16,
        floats ? 32 : 24,
      ),
    );
    final round = Radius.circular(part.corners.panel);
    final sheet = SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: part.colors.isDark ? part.colors.layer2 : part.colors.base,
          elevation: SpectrumElevation.elevated,
          corners: BorderRadius.vertical(
            top: round,
            bottom: floats ? round : Radius.zero,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: padding.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!floats) _Grip(layers: layers),
            Flexible(
              child: _body(
                context,
                part,
                title: title,
                onClose: onClose,
                actions: actions,
                controller: scrollController,
                // A tray's title is in its middle, a modal's at its start.
                centered: !RawBottomSheetRoute.isDialogOf(context),
                padding: padding.copyWith(bottom: 0),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      // Round a dialog the route leaves the room.
      padding: EdgeInsets.only(
        bottom: floats && !RawBottomSheetRoute.isDialogOf(context) ? 32 : 0,
      ),
      child: sheet,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a sheet at the bottom of the window with a title, a content and
/// buttons, and returns what it is closed with; null when the user closes it
/// another way.
///
/// The user can drag it between the heights in [snapSizes], and down to close
/// it.
///
/// In a window of [dialogFrom] or wider it is a dialog in the middle; null
/// keeps it at the bottom.
///
/// ```dart
/// showSpectrumBottomSheet<void>(
///   context: context,
///   title: const Text('Switch task'),
///   builder: (context) => const Tasks(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showSpectrumBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  List<double>? snapSizes,
  double maxWidth = 560,
  double? dialogFrom = 600,
  SpectrumStyle? style,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    spectrumSheetRoute<T>(
      context: context,
      builder: builder,
      title: title,
      actions: actions,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      showCloseButton: showCloseButton,
      snapSizes: snapSizes,
      maxWidth: maxWidth,
      dialogFrom: dialogFrom,
      style: style,
    ),
  );
}

/// The route of [showSpectrumBottomSheet]. Not exported.
Route<T> spectrumSheetRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  List<double>? snapSizes,
  double maxWidth = 560,
  double? dialogFrom = 600,
  SpectrumStyle? style,
}) {
  final theme = SpectrumTheme.of(context);
  final dressed = spectrumRouteTheme(context);
  return RawBottomSheetRoute<T>(
    motion: _motion,
    closeMotion: _closeMotion,
    coversNavigationBar: true,
    useSafeArea: true,
    constraints: BoxConstraints(maxWidth: maxWidth),
    dialogFrom: dialogFrom,
    snapSizes: snapSizes,
    barrierDismissible: barrierDismissible,
    barrierColor: theme.colors.scrim,
    semanticLabel: semanticLabel,
    builder: (context, details) => dressed(
      // Shorter than one of [snapSizes], it stays as high as its content.
      Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: SpectrumSheet(
          title: title,
          actions: actions,
          onClose: showCloseButton ? details.close : null,
          scrollController: details.scrollController,
          style: style,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// The content of a sheet at the side of the window, with a title and buttons.
/// [showSpectrumSideSheet] shows one already.
///
/// {@category Overlays}
class SpectrumSideSheet extends StatelessWidget {
  /// A sheet with [child].
  const SpectrumSideSheet({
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

  /// The buttons at the bottom, with the main one last.
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The side of the window.
  final RawSheetEdge edge;

  /// Its style, over [SpectrumThemeData.sheetStyle]. `foregroundColor` and
  /// `textStyle` change only the title.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).sheetStyle,
    ], const {});
    final atLeft =
        (edge == RawSheetEdge.start) == (part.direction == TextDirection.ltr);
    return SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: part.colors.isDark ? part.colors.layer2 : part.colors.base,
          elevation: SpectrumElevation.elevated,
          corners: BorderRadius.horizontal(
            left: atLeft ? Radius.zero : Radius.circular(part.corners.panel),
            right: atLeft ? Radius.circular(part.corners.panel) : Radius.zero,
          ),
        ),
      ),
      child: SafeArea(
        child: _body(
          context,
          part,
          title: title,
          onClose: onClose,
          actions: actions,
          padding: part.padding(const EdgeInsets.all(24)),
          expand: true,
          child: child,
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Opens a sheet at the side of the window and returns what it is closed with;
/// null when the user closes it another way.
///
/// Use it for details beside a page. It is [width] wide, but always leaves 56
/// of the window free. A drag to the side closes it.
///
/// ```dart
/// showSpectrumSideSheet<void>(
///   context: context,
///   title: const Text('Members'),
///   builder: (context) => const Members(),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showSpectrumSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> actions = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 416,
  bool barrierDismissible = true,
  bool showCloseButton = true,
  SpectrumStyle? style,
}) {
  final theme = SpectrumTheme.of(context);
  final dressed = spectrumRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: _motion,
      closeMotion: _closeMotion,
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        RawAboveKeyboard(
          child: SpectrumSideSheet(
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
