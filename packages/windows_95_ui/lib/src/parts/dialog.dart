import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'picture.dart';
import 'title_bar.dart';

/// Opens a [Win95Dialog] or a [Win95MessageBox] and returns what it is closed
/// with.
///
/// It appears in the middle of the screen at once. Escape and its close button
/// close it with null; a click beside it does nothing. Enter presses its default
/// button, and the user can drag it by its title bar.
///
/// ```dart
/// final saved = await showWin95Dialog<bool>(
///   context: context,
///   builder: (context) => Win95Dialog(
///     title: const Text('Options'),
///     actions: [
///       Win95Button(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('OK'),
///       ),
///       Win95Button(
///         onPressed: () => Navigator.pop(context),
///         child: const Text('Cancel'),
///       ),
///     ],
///     child: const Options(),
///   ),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showWin95Dialog<T>({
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

// Where a dialog stands: in the middle, until the user drags it.
class _Place extends StatefulWidget {
  const _Place({required this.child});

  final Widget child;

  static _PlaceState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<_PlaceState>();

  @override
  State<_Place> createState() => _PlaceState();
}

class _PlaceState extends State<_Place> {
  // Its corner, or null while it is in the middle.
  Offset? _at;

  void move(Rect place) => setState(() => _at = place.topLeft);

  @override
  // The window counts its place from the stack.
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      CustomSingleChildLayout(
        delegate: _PlaceDelegate(_at, MediaQuery.devicePixelRatioOf(context)),
        child: widget.child,
      ),
    ],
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
          (size.height - childSize.height) / 2,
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
/// [showWin95Dialog].
///
/// Its buttons stand at the end, usually OK, Cancel and Apply in this order, and
/// one of them is the [Win95Button.isDefault] one. For a short question, use a
/// [Win95MessageBox].
///
/// ```dart
/// Win95Dialog(
///   title: const Text('Options'),
///   actions: [
///     Win95Button(isDefault: true, onPressed: save, child: const Text('OK')),
///     Win95Button(onPressed: close, child: const Text('Cancel')),
///   ],
///   child: const Options(),
/// )
/// ```
///
/// {@category Windows}
class Win95Dialog extends StatelessWidget {
  /// A dialog with [title] round [child].
  const Win95Dialog({
    super.key,
    required this.title,
    this.icon,
    this.onHelp,
    this.actions = const [],
    this.width,
    this.height,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large. Most dialogs have none.
  final Widget? icon;

  /// Called when the button with the question mark is pressed; null for no such
  /// button.
  final VoidCallback? onHelp;

  /// The buttons below the content, usually [Win95Button]s.
  final List<Widget> actions;

  /// The width, in pixels as large as those of the letters (see [Win95Grid]);
  /// null is as wide as the content.
  final double? width;

  /// The height in the same pixels, which [child] fills; null is as high as the
  /// content, which scrolls when it doesn't fit on the screen.
  final double? height;

  /// Its style, over [Win95ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `textStyle`.
  final Win95Style? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final content = child is Text || child is RichText
        ? win95Label(
            context,
            child,
            style: theme.textTheme.body,
            color: theme.colors.text,
            maxLines: null,
            alignment: AlignmentDirectional.topStart,
          )
        : child;
    return _DialogFrame(
      title: title,
      icon: icon,
      onHelp: onHelp,
      style: style,
      width: width,
      height: height,
      child: win95Padding(
        context,
        Column(
          mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (height == null)
              Flexible(child: SingleChildScrollView(child: content))
            else
              Expanded(child: content),
            if (actions.isNotEmpty)
              win95Padding(
                context,
                _Actions(actions, alignment: WrapAlignment.end),
                top: 7,
              ),
          ],
        ),
        start: 6,
        top: 7,
        end: 6,
        bottom: 7,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onHelp', onHelp))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A short message or a question with its buttons in the middle, opened with
/// [showWin95Dialog].
///
/// ```dart
/// showWin95Dialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => Win95MessageBox(
///     title: const Text('Notes'),
///     message: const Text('Do you want to save the changes?'),
///     actions: [
///       Win95Button(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Win95AccessText('&Yes'),
///       ),
///       Win95Button(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Win95AccessText('&No'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Windows}
class Win95MessageBox extends StatelessWidget {
  /// A message with [actions].
  const Win95MessageBox({
    super.key,
    required this.title,
    this.icon,
    required this.message,
    required this.actions,
    this.style,
  });

  /// The title, usually the name of the app in a [Text].
  final Widget title;

  /// A picture before the message, 32 pixels large, usually a [Win95Picture].
  final Widget? icon;

  /// What it says, usually a [Text].
  final Widget message;

  /// The buttons, usually [Win95Button]s.
  final List<Widget> actions;

  /// Its style, over [Win95ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and, for the title,
  /// `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final grid = Win95Grid.of(context);
    final words = theme.textTheme.body;
    final picture = 32 * win95TimesOf(context, words);
    final look = Win95StyleOf([style, theme.windowStyle], const {});
    return _DialogFrame(
      title: title,
      style: style,
      child: win95Padding(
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
                    if (icon != null)
                      win95Padding(
                        context,
                        SizedBox.square(
                          dimension: grid.size(picture),
                          child: Win95PictureTimes(
                            times: picture ~/ 32,
                            child: icon!,
                          ),
                        ),
                        end: 16,
                      ),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: icon == null ? 0 : grid.size(picture),
                          maxWidth: grid.size(400),
                        ),
                        child: win95Label(
                          context,
                          message,
                          style: words,
                          color: look.foregroundColor ?? theme.colors.text,
                          maxLines: null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            win95Padding(
              context,
              // In the middle of the window, and the odd pixel after them.
              _Actions(actions, alignment: WrapAlignment.center),
              top: 17,
              end: 2,
            ),
          ],
        ),
        start: 11,
        top: 11,
        end: 10,
        bottom: 11,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.actions, {required this.alignment});

  final List<Widget> actions;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final gap = Win95Grid.of(context).size(6);
    return RawWrap(
      alignment: alignment,
      spacing: gap,
      runSpacing: gap,
      children: actions,
    );
  }
}

class _DialogFrame extends StatelessWidget {
  const _DialogFrame({
    required this.title,
    this.icon,
    this.onHelp,
    required this.style,
    this.width,
    this.height,
    required this.child,
  });

  final Widget title;
  final Widget? icon;
  final VoidCallback? onHelp;
  final Win95Style? style;
  final double? width;
  final double? height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final frame = Win95Defaults(
      isDialog: true,
      child: Win95Frame(
        title: title,
        icon: icon,
        buttons: [
          if (onHelp != null) Win95TitleButton.help(onPressed: onHelp),
          Win95TitleButton.close(onPressed: () => Navigator.maybePop(context)),
        ],
        isActive: ModalRoute.isCurrentOf(context) ?? true,
        border: 3,
        layers: [style, Win95Theme.of(context).windowStyle],
        namesRoute: true,
        onPlaceChanged: _Place.maybeOf(context)?.move,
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
