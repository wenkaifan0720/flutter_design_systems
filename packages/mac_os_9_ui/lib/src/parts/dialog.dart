import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'actions.dart';
import 'common.dart';
import 'defaults.dart';
import 'frame.dart';

/// Opens a [MacOs9Dialog] or a [MacOs9Alert] and returns what it is closed with.
///
/// It appears at once, and a click beside it does nothing. Return presses its
/// default button and Escape the one that cancels, or closes it with null when
/// there is none. The user can drag it by its title.
///
/// ```dart
/// final saved = await showMacOs9Dialog<bool>(
///   context: context,
///   builder: (context) => MacOs9Dialog(
///     title: const Text('Options'),
///     actions: [
///       MacOs9Button(
///         isCancel: true,
///         onPressed: () => Navigator.pop(context),
///         child: const Text('Cancel'),
///       ),
///       MacOs9Button(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('OK'),
///       ),
///     ],
///     child: const Options(),
///   ),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showMacOs9Dialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isAlert = false,
  String? semanticLabel,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    RawModalDialogRoute<T>(
      motion: RawMotion.none,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: false,
      barrierColor: const Color(0x00000000),
      builder: (context, _) => themes.wrap(
        RawAboveKeyboard(
          child: SafeArea(
            child: _Place(child: Builder(builder: builder)),
          ),
        ),
      ),
    ),
  );
}

// Where a dialog stands: near the top of the screen, until the user drags it.
class _Place extends StatefulWidget {
  const _Place({required this.child});

  final Widget child;

  static _PlaceState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<_PlaceState>();

  @override
  State<_Place> createState() => _PlaceState();
}

class _PlaceState extends State<_Place> {
  // Its corner, or null until it is dragged.
  Offset? _at;

  Rect placeOf(RenderBox dialog) =>
      dialog.localToGlobal(Offset.zero, ancestor: context.findRenderObject()) &
      dialog.size;

  void move(Rect place) => setState(() => _at = place.topLeft);

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
    delegate: _PlaceDelegate(_at, MediaQuery.devicePixelRatioOf(context)),
    child: widget.child,
  );
}

class _PlaceDelegate extends SingleChildLayoutDelegate {
  const _PlaceDelegate(this.at, this.devicePixelRatio);

  final Offset? at;
  final double devicePixelRatio;

  // How much of a dialog stays in the window, to drag it back.
  static const double _kept = 40;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.deflate(const EdgeInsets.all(8)).loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    double whole(double v) =>
        (v * devicePixelRatio).floorToDouble() / devicePixelRatio;
    final at =
        this.at ??
        Offset(
          (size.width - childSize.width) / 2,
          // A fifth of the room above it, the rest below.
          (size.height - childSize.height) / 5,
        );
    return Offset(
      whole(
        at.dx.clamp(
          math.min(0, _kept - childSize.width),
          math.max(0, size.width - _kept),
        ),
      ),
      whole(at.dy.clamp(0, math.max(0, size.height - _kept))),
    );
  }

  @override
  bool shouldRelayout(_PlaceDelegate oldDelegate) =>
      at != oldDelegate.at || devicePixelRatio != oldDelegate.devicePixelRatio;
}

/// A window with a form that the user closes before going on, opened with
/// [showMacOs9Dialog].
///
/// Its buttons stand at the end, the default one last, such as Cancel and then OK.
/// For a short question, use a [MacOs9Alert].
///
/// ```dart
/// MacOs9Dialog(
///   title: const Text('Options'),
///   actions: [
///     MacOs9Button(
///       isCancel: true,
///       onPressed: close,
///       child: const Text('Cancel'),
///     ),
///     MacOs9Button(isDefault: true, onPressed: save, child: const Text('OK')),
///   ],
///   child: const Options(),
/// )
/// ```
///
/// {@category Windows}
class MacOs9Dialog extends StatelessWidget {
  /// A dialog with [title] round [child].
  const MacOs9Dialog({
    super.key,
    required this.title,
    this.actions = const [],
    this.leadingActions = const [],
    this.width,
    this.height,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// The buttons below the content, usually [MacOs9Button]s, the default one last.
  final List<Widget> actions;

  /// Buttons at the other side for something else than to close the dialog, such
  /// as a [MacOs9HelpButton].
  final List<Widget> leadingActions;

  /// The width, in pixels as large as those of the letters (see [MacOs9Grid]);
  /// null is as wide as the content.
  final int? width;

  /// The height in such pixels, which [child] fills; null is as high as the
  /// content, which scrolls when it doesn't fit on the screen.
  final int? height;

  /// Its style, over [MacOs9ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `foregroundColor` and
  /// `textStyle`.
  final MacOs9Style? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final content = child is Text || child is RichText
        ? macOs9Label(
            child,
            style: theme.textTheme.body,
            color: theme.colors.text,
            maxLines: null,
          )
        : child;
    return _DialogFrame(
      kind: MacOs9FrameKind.dialog,
      title: title,
      style: style,
      width: width,
      height: height,
      child: macOs9Padding(
        context,
        Column(
          mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (height == null)
              Flexible(child: SingleChildScrollView(child: content))
            else
              Expanded(child: content),
            if (actions.isNotEmpty || leadingActions.isNotEmpty)
              macOs9Padding(
                context,
                MacOs9Actions(actions, leading: leadingActions, gap: 12),
                top: 15,
              ),
          ],
        ),
        start: 10,
        top: 10,
        end: 11,
        bottom: 8,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('width', width, defaultValue: null))
      ..add(IntProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

/// A short message or a question in a red frame, opened with
/// [showMacOs9Dialog].
///
/// ```dart
/// showMacOs9Dialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => MacOs9Alert(
///     message: const Text('Delete the three notes?'),
///     actions: [
///       MacOs9Button(
///         isCancel: true,
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       MacOs9Button(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Delete'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Windows}
class MacOs9Alert extends StatelessWidget {
  /// A message with [actions].
  const MacOs9Alert({
    super.key,
    this.title,
    this.icon,
    required this.message,
    this.detail,
    required this.actions,
    this.style,
  });

  /// The title, usually a [Text]; most alerts have none.
  final Widget? title;

  /// A picture before the message, 32 pixels large.
  final Widget? icon;

  /// What it says, usually a [Text].
  final Widget message;

  /// More about it in small letters, usually a [Text].
  final Widget? detail;

  /// The buttons, usually [MacOs9Button]s, the default one last.
  final List<Widget> actions;

  /// Its style, over [MacOs9ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and, for the title,
  /// `textStyle`.
  final MacOs9Style? style;

  // The width, with its shadow.
  static const int _width = 375;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final words = theme.textTheme.body;
    final look = MacOs9StyleOf([style, theme.windowStyle], const {});
    final ink = look.foregroundColor ?? theme.colors.text;
    final picture = 32 * macOs9TimesOf(context, words);
    return _DialogFrame(
      kind: MacOs9FrameKind.alert,
      title: title,
      style: style,
      width: _width,
      child: macOs9Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (icon case final icon?)
                      macOs9Padding(
                        context,
                        SizedBox.square(
                          dimension: grid.size(picture),
                          child: icon,
                        ),
                        top: 1,
                        end: 23,
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          macOs9Label(
                            message,
                            style: words,
                            color: ink,
                            maxLines: null,
                          ),
                          if (detail case final detail?)
                            macOs9Padding(
                              context,
                              macOs9Label(
                                detail,
                                style: theme.textTheme.caption,
                                color: ink,
                                maxLines: null,
                              ),
                              top: 8,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            macOs9Padding(context, MacOs9Actions(actions, gap: 13), top: 13),
          ],
        ),
        start: 20,
        top: 7,
        end: 10,
        bottom: 10,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _DialogFrame extends StatelessWidget {
  const _DialogFrame({
    required this.kind,
    required this.title,
    required this.style,
    this.width,
    this.height,
    required this.child,
  });

  final MacOs9FrameKind kind;
  final Widget? title;
  final MacOs9Style? style;
  final int? width;
  final int? height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final place = _Place.maybeOf(context);
    final frame = MacOs9Defaults(
      isDialog: true,
      child: MacOs9Frame(
        kind: kind,
        title: title,
        isActive: ModalRoute.isCurrentOf(context) ?? true,
        layers: [style, MacOs9Theme.of(context).windowStyle],
        namesRoute: true,
        placeOf: () => place!.placeOf(context.findRenderObject()! as RenderBox),
        onPlaceChanged: place?.move,
        child: child,
      ),
    );
    if (width != null || height != null) {
      return SizedBox(
        width: width == null ? null : grid.size(width!),
        height: height == null ? null : grid.size(height!),
        child: width == null ? IntrinsicWidth(child: frame) : frame,
      );
    }
    return IntrinsicWidth(child: frame);
  }
}
