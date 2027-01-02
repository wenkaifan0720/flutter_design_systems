import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'frame.dart';
import 'outlines.dart';
import 'window_scope.dart';

/// A window with a title bar, filling the space it gets.
///
/// Put several in a [Stack], each in a [Positioned] with the place your app keeps
/// for it. While the user drags one or changes its size, only an outline moves;
/// your app gets the new place when they let go.
///
/// For a question or a form that the user has to close first, use a
/// [MacOs9Dialog].
///
/// ```dart
/// MacOs9Window(
///   title: const Text('Notes'),
///   info: const Text('3 notes'),
///   onClose: close,
///   place: place,
///   onPlaceChanged: (now) => setState(() => place = now),
///   child: const NoteList(),
/// )
/// ```
///
/// {@category Windows}
class MacOs9Window extends StatefulWidget {
  /// A window with [title] round [child].
  const MacOs9Window({
    super.key,
    required this.title,
    this.icon,
    this.info,
    this.isActive,
    this.onActivate,
    this.onClose,
    this.onZoom,
    this.zoomLabel = 'Zoom',
    this.isCollapsed = false,
    this.onCollapsedChanged,
    this.place,
    this.onPlaceChanged,
    this.isResizable = true,
    this.minSize = const Size(200, 140),
    this.opensFrom,
    this.style,
    required this.child,
  }) : assert(
         onPlaceChanged == null || place != null,
         'A window that can be moved needs its place.',
       );

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// A line below the title that says something about the content, such as how
  /// many things there are, usually a [Text].
  final Widget? info;

  /// Whether the user works in it. A window at the back is grey, and its controls
  /// look switched off. Null asks the route: it isn't active under a dialog.
  final bool? isActive;

  /// Called when the user presses the window while it is at the back, to bring it
  /// to the front. That press does nothing else. Null leaves the window as it is.
  final VoidCallback? onActivate;

  /// Called when the box at the start of the title is pressed; null for no such
  /// box.
  final VoidCallback? onClose;

  /// Called when the user presses the box that gives the window its other size,
  /// the one that fits its content or the one it had; null for no such box.
  final VoidCallback? onZoom;

  /// The name of that box for a screen reader.
  final String zoomLabel;

  /// Whether only its title shows.
  final bool isCollapsed;

  /// Called when the user presses the box at the end of the title, or the title
  /// twice, to hide the content or to bring it back; null for no such box.
  final ValueChanged<bool>? onCollapsedChanged;

  /// Where it is, the same as in the [Positioned] round it, with the whole height
  /// also while only the title shows.
  final Rect? place;

  /// Called with the new place when the user has dragged it by its title, or by
  /// the box in its lower corner to change its size; null when it stays where it
  /// is.
  final ValueChanged<Rect>? onPlaceChanged;

  /// Whether the user can change its size, and not only move it.
  final bool isResizable;

  /// How small the user can make it.
  final Size minSize;

  /// The place of what it opens from, such as a folder, on the screen. Outlines
  /// grow from there to the window before it appears. Null shows it at once, as
  /// the setting for less motion does.
  final Rect? opensFrom;

  /// Its style, over [MacOs9ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor` and, for the title, `foregroundColor` and
  /// `textStyle`.
  final MacOs9Style? style;

  /// The content.
  final Widget child;

  /// Whether the window round [context] is the one the user works in; true without
  /// a window. A control of your own can look switched off in the others, as
  /// those of the package do.
  static bool isActiveOf(BuildContext context) =>
      MacOs9WindowScope.isActiveOf(context);

  @override
  State<MacOs9Window> createState() => _MacOs9WindowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'isActive',
          value: isActive,
          ifTrue: 'active',
          ifFalse: 'inactive',
        ),
      )
      ..add(
        FlagProperty('isCollapsed', value: isCollapsed, ifTrue: 'collapsed'),
      )
      ..add(DiagnosticsProperty<Rect>('place', place, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Rect>>.has(
          'onPlaceChanged',
          onPlaceChanged,
        ),
      )
      ..add(
        FlagProperty(
          'isResizable',
          value: isResizable,
          ifFalse: 'not resizable',
        ),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'minSize',
          minSize,
          defaultValue: const Size(200, 140),
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

class _MacOs9WindowState extends State<MacOs9Window>
    with SingleTickerProviderStateMixin {
  // Six outlines, one every frame, and as long again until the window is there.
  static const int _outlines = 6;
  static const Duration _opening = Duration(milliseconds: 117);

  AnimationController? _opens;
  final OverlayPortalController _portal = OverlayPortalController(
    debugLabel: 'MacOs9Window opening',
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opens != null || widget.opensFrom == null) return;
    final opens = _opens = AnimationController(vsync: this, duration: _opening);
    if (RawMotionPolicy.of(context).reduceMotion) {
      opens.value = 1;
      return;
    }
    opens.forward().whenCompleteOrCancel(() {
      if (mounted) setState(_portal.hide);
    });
    _portal.show();
  }

  @override
  void dispose() {
    _opens?.dispose();
    super.dispose();
  }

  Widget _buildOutlines(BuildContext context) {
    final grid = MacOs9Grid.of(this.context);
    return AnimatedBuilder(
      animation: _opens!,
      builder: (context, _) {
        final window = this.context.findRenderObject();
        final overlay = Overlay.of(this.context).context.findRenderObject();
        // Nothing has a place yet when the app opens with the window.
        if (window is! RenderBox ||
            overlay is! RenderBox ||
            !window.hasSize ||
            !overlay.hasSize) {
          return const Positioned.fill(child: SizedBox());
        }
        final from = widget.opensFrom!.shift(
          -overlay.localToGlobal(Offset.zero),
        );
        final to =
            window.localToGlobal(Offset.zero, ancestor: overlay) & window.size;
        final shown = (_opens!.value * (_outlines + 1)).floor() + 1;
        return MacOs9Outlines.bands([
          for (var i = 1; i <= _outlines && i <= shown; i++)
            // Each is 1.4 times as large as the one before.
            Rect.lerp(from, to, _share(i))!,
        ], grid: grid);
      },
    );
  }

  static double _share(int outline) {
    var share = 1.0;
    for (var i = outline; i < _outlines; i++) {
      share /= 1.4;
    }
    return share;
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final active = widget.isActive ?? ModalRoute.isCurrentOf(context) ?? true;
    final isBack = !active && widget.onActivate != null;
    Widget window = MacOs9Frame(
      title: widget.title,
      icon: widget.icon,
      isActive: active,
      onClose: widget.onClose,
      onZoom: widget.onZoom,
      zoomLabel: widget.zoomLabel,
      isCollapsed: widget.isCollapsed,
      onCollapsedChanged: widget.onCollapsedChanged,
      placeOf: () => widget.place!,
      onPlaceChanged: widget.onPlaceChanged,
      minSize: widget.isResizable ? widget.minSize : null,
      layers: [widget.style, theme.windowStyle],
      child: MacOs9Defaults(
        child: switch (widget.info) {
          final info? => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Info(isActive: active, child: info),
              Expanded(
                child: MacOs9WindowScope(
                  isActive: active,
                  hasGrowBox:
                      widget.onPlaceChanged != null && widget.isResizable,
                  hasInfo: true,
                  child: widget.child,
                ),
              ),
            ],
          ),
          null => widget.child,
        },
      ),
    );
    // A press on it never reaches a window behind it.
    window = MetaData(behavior: HitTestBehavior.opaque, child: window);
    if (widget.onActivate != null) {
      window = Listener(
        onPointerDown: isBack ? (_) => widget.onActivate!() : null,
        child: AbsorbPointer(absorbing: isBack, child: window),
      );
    }
    final opens = _opens;
    if (opens == null) return window;
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _buildOutlines,
      child: Visibility(
        visible: opens.isCompleted,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: window,
      ),
    );
  }
}

// The line below the title, over a line of its own.
class _Info extends StatelessWidget {
  const _Info({required this.isActive, required this.child});

  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, isActive ? c.face : c.page)
          ..rect(0, h - 1, w, 1, isActive ? s[0] : s[5]);
        if (!isActive) return;
        canvas
          ..rect(0, 0, w - 1, 1, s[15])
          ..rect(0, 0, 1, h - 2, s[15])
          ..rect(w - 1, 1, 1, h - 2, s[10])
          ..rect(1, h - 2, w - 1, 1, s[10]);
      },
      child: macOs9Padding(
        context,
        macOs9Label(
          child,
          style: theme.textTheme.caption,
          color: isActive ? c.text : c.disabledText,
          textAlign: TextAlign.center,
          alignment: Alignment.topCenter,
        ),
        start: 8,
        top: 4,
        end: 8,
        bottom: 4,
      ),
    );
  }
}
