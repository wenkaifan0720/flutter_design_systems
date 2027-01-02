import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'sheet.dart';
import 'window.dart';

/// Opens a [MacOsXDialog] or a [MacOsXAlert] as a window of its own and
/// returns what it is closed with.
///
/// Use it for what concerns the whole app. What concerns one window belongs in a
/// sheet, see [showMacOsXSheet].
///
/// It appears in the middle of the screen at once. Return presses its
/// [MacOsXButton.isDefault] button and Escape closes it with null; a click
/// beside it does nothing. The user can drag it by its title bar.
///
/// ```dart
/// final quits = await showMacOsXDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => MacOsXAlert(
///     title: const Text('Do you want to quit?'),
///     actions: [
///       MacOsXButton(
///         isCancel: true,
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       MacOsXButton(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Quit'),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// {@category Windows}
Future<T?> showMacOsXDialog<T>({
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

  // How much of a dialog stays on the screen, to drag it back.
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
          // A little above the middle, as far below it as twice above.
          (size.height - childSize.height) / 3,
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

/// A form that the user fills in before going on, opened with
/// [showMacOsXDialog] or [showMacOsXSheet].
///
/// Its buttons stand at the end, the [MacOsXButton.isDefault] one last. For a
/// question use a [MacOsXAlert].
///
/// ```dart
/// MacOsXDialog(
///   title: const Text('New Account'),
///   width: 420,
///   actions: [
///     MacOsXButton(
///       isCancel: true,
///       onPressed: () => Navigator.pop(context),
///       child: const Text('Cancel'),
///     ),
///     MacOsXButton(
///       isDefault: true,
///       onPressed: save,
///       child: const Text('OK'),
///     ),
///   ],
///   child: const AccountForm(),
/// )
/// ```
///
/// {@category Windows}
class MacOsXDialog extends StatelessWidget {
  /// A dialog with [title] round [child].
  const MacOsXDialog({
    super.key,
    required this.title,
    this.actions = const [],
    this.width,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text]. In a sheet only a screen reader says it.
  final Widget title;

  /// The buttons below the content, usually [MacOsXButton]s.
  final List<Widget> actions;

  /// The width; null is as wide as the content.
  final double? width;

  /// Its style, over [MacOsXThemeData.windowStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the title.
  final MacOsXStyle? style;

  /// The content, which scrolls when it doesn't fit on the screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    return _Surface(
      title: title,
      width: width,
      style: style,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              // Room for the light round a field and the shadow of a button.
              clipBehavior: Clip.hardEdge,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: macOsXLabel(
                child,
                style: theme.textTheme.body,
                color: theme.colors.text,
                maxLines: null,
              ),
            ),
          ),
          if (actions.isEmpty)
            const SizedBox(height: 14)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 19),
              child: _Actions(actions),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

/// A question or a message with its buttons, opened with [showMacOsXSheet]
/// when it concerns one window, and with [showMacOsXDialog] when it concerns
/// the app.
///
/// ```dart
/// showMacOsXSheet<void>(
///   context: context,
///   isAlert: true,
///   builder: (context) => MacOsXAlert(
///     icon: const MacOsXIcon(MacOsXIcons.warning, size: 64),
///     title: const Text('The file could not be saved.'),
///     message: const Text('The disk is full.'),
///     actions: [
///       MacOsXButton(
///         isDefault: true,
///         onPressed: () => Navigator.pop(context),
///         child: const Text('OK'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Windows}
class MacOsXAlert extends StatelessWidget {
  /// An alert that says [title].
  const MacOsXAlert({
    super.key,
    this.icon,
    required this.title,
    this.message,
    required this.actions,
    this.width = 420,
    this.style,
  });

  /// A picture at its start, 64 pixels large.
  final Widget? icon;

  /// What it says in a few bold words, usually a [Text].
  final Widget title;

  /// What else there is to know, usually a [Text].
  final Widget? message;

  /// The buttons, usually [MacOsXButton]s, the
  /// [MacOsXButton.isDefault] one last.
  final List<Widget> actions;

  /// The width.
  final double width;

  /// Its style, over [MacOsXThemeData.windowStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the title.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final look = RawStyleOf([style, theme.windowStyle], const {});
    final words = theme.textTheme.body
        .copyWith(fontWeight: FontWeight.w700, height: 17 / 13)
        .merge(look.textStyle);
    final ink = look.foregroundColor ?? theme.colors.text;
    final wide = MediaQuery.sizeOf(context).width >= 400;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 7,
      children: [
        Semantics(
          header: true,
          child: macOsXLabel(title, style: words, color: ink, maxLines: null),
        ),
        if (message != null)
          macOsXLabel(
            message!,
            style: theme.textTheme.caption.copyWith(height: 14 / 11),
            color: ink,
            maxLines: null,
          ),
      ],
    );
    return _Surface(
      width: width,
      style: style,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.fromSTEB(
                wide ? 24 : 20,
                16,
                20,
                0,
              ),
              child: icon == null
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: text,
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: wide ? 18 : 12,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: SizedBox.square(
                            dimension: wide ? 64 : 48,
                            child: FittedBox(child: icon),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: text,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 9, 20, 19),
            child: _Actions(actions, least: 80),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(DoubleProperty('width', width, defaultValue: 420))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.actions, {this.least = 72});

  final List<Widget> actions;
  // How wide each of them is at least.
  final double least;

  @override
  Widget build(BuildContext context) => RawWrap(
    alignment: WrapAlignment.end,
    spacing: 12,
    runSpacing: 8,
    children: [
      for (final action in actions)
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: least),
          child: action,
        ),
    ],
  );
}

// A sheet in a [showMacOsXSheet], or else a window.
class _Surface extends StatelessWidget {
  const _Surface({
    this.title,
    this.width,
    required this.style,
    required this.child,
  });

  final Widget? title;
  final double? width;
  final MacOsXStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = MacOsXDefaults(isDialog: true, child: child);
    final Widget surface;
    if (MacOsXSheetSurface.isIn(context)) {
      surface = MacOsXSheetSurface(
        child: title == null
            ? content
            : Semantics(
                container: true,
                explicitChildNodes: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: SizedBox(
                        height: 0,
                        child: OverflowBox(
                          maxHeight: 40,
                          child: Opacity(
                            opacity: 0,
                            alwaysIncludeSemantics: true,
                            child: title,
                          ),
                        ),
                      ),
                    ),
                    Flexible(child: content),
                  ],
                ),
              ),
      );
    } else {
      surface = MacOsXFrame(
        title: title,
        isActive: ModalRoute.isCurrentOf(context) ?? true,
        layers: [style, MacOsXTheme.of(context).windowStyle],
        fills: false,
        onPlaceChanged: _Place.maybeOf(context)?.move,
        child: content,
      );
    }
    return width == null
        ? IntrinsicWidth(child: surface)
        : SizedBox(width: width, child: surface);
  }
}
