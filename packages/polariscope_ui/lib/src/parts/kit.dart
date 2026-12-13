import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The keys of a one-piece part (a button group, a toggle group, a split
/// button) report their states as they build; the piece reads which key is
/// pressed and which has focus a frame later, since a key's states arrive
/// in its own builder.
mixin KeyStates<T extends StatefulWidget> on State<T> {
  final Map<int, Set<WidgetState>> _seen = <int, Set<WidgetState>>{};
  final Map<int, Set<WidgetState>> _shown = <int, Set<WidgetState>>{};
  bool _queued = false;

  /// The key with keyboard focus, as last shown.
  int? get focusedKey => _first(WidgetState.focused);

  /// The key held down, as last shown.
  int? get pressedKey => _first(WidgetState.pressed);

  /// The key that has its menu open (reported as selected), as last shown.
  int? get openKey => _first(WidgetState.selected);

  int? _first(WidgetState s) {
    for (final e in _shown.entries) {
      if (e.value.contains(s) && !e.value.contains(WidgetState.disabled)) {
        return e.key;
      }
    }
    return null;
  }

  /// Key [index] is in [states] this frame.
  void reportKey(int index, Set<WidgetState> states) {
    _seen[index] = {
      for (final s in states)
        if (s == WidgetState.focused ||
            s == WidgetState.pressed ||
            s == WidgetState.selected ||
            s == WidgetState.disabled)
          s,
    };
    if (_queued) return;
    _queued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted) return;
      if (!_same(_seen, _shown)) {
        setState(() {
          _shown
            ..clear()
            ..addAll({
              for (final e in _seen.entries) e.key: {...e.value},
            });
        });
      }
    });
  }

  /// Forgets keys past [count] (the part lost some).
  void trimKeys(int count) {
    _seen.removeWhere((k, _) => k >= count);
    _shown.removeWhere((k, _) => k >= count);
  }

  static bool _same(
    Map<int, Set<WidgetState>> a,
    Map<int, Set<WidgetState>> b,
  ) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      final o = b[e.key];
      if (o == null || o.length != e.value.length || !o.containsAll(e.value)) {
        return false;
      }
    }
    return true;
  }
}

/// A fieldset: a legend over several controls (checkboxes, radios), with
/// help or an error under them, on ui_core's decorator so a screen reader
/// hears the legend, help and error once for the group.
class Fieldset extends StatelessWidget {
  /// A fieldset round [child].
  const Fieldset({
    super.key,
    required this.child,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
  });

  /// The controls.
  final Widget child;

  /// The legend, above them.
  final String? legendText;

  /// A line of help under them.
  final String? helperText;

  /// What is wrong, under them; puts every control inside in error.
  final String? errorText;

  /// Whether a choice must be made.
  final bool required;

  /// Whether the controls take input.
  final bool enabled;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: legendText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    mergeSemantics: false,
    builder: (context, parts) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final label = parts.label;
      final message = parts.error ?? parts.helper;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.small.copyWith(
                  color: parts.enabled ? c.inkSoft : c.inkFaint,
                  fontVariations: const [FontVariation.weight(560)],
                ),
                child: label,
              ),
            ),
          parts.control,
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (parts.error != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: PolariscopeIcon(
                        PolariscopeIcons.error,
                        size: 16,
                        color: c.danger,
                      ),
                    ),
                    const Gap(6),
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.small.copyWith(
                        color: parts.error != null ? c.danger : c.inkSoft,
                      ),
                      child: message,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
    child: child,
  );
}

/// Reports [child]'s box in the coordinates of the plastic it rests on
/// while [active] (null once it is not), so a one-piece part (an accordion,
/// a table) can turn its analyser over the row that has focus.
class SurfaceRect extends SingleChildRenderObjectWidget {
  /// Reports [child]'s box to [onRect] while [active].
  const SurfaceRect({
    super.key,
    required this.active,
    required this.onRect,
    super.child,
  });

  /// Whether to report the box.
  final bool active;

  /// Gets the box, or null once [active] turns false.
  final ValueChanged<Rect?> onRect;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderSurfaceRect(active, onRect);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSurfaceRect renderObject,
  ) {
    renderObject
      ..active = active
      ..onRect = onRect;
  }
}

/// The render object of [SurfaceRect].
class RenderSurfaceRect extends RenderProxyBox {
  /// Reports its box while [active].
  RenderSurfaceRect(this._active, this.onRect);

  bool _active;

  /// Whether it reports its box.
  set active(bool value) {
    if (value == _active) return;
    _active = value;
    markNeedsPaint();
  }

  /// Gets the box.
  ValueChanged<Rect?> onRect;
  Rect? _sent;

  void _send(Rect? rect) {
    if (rect == _sent) return;
    _sent = rect;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _sent == rect) onRect(rect);
    });
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (!_active) {
      _send(null);
      return;
    }
    var node = parent;
    while (node != null && node is! RenderPolariscopeSurface) {
      node = node.parent;
    }
    if (node is! RenderPolariscopeSurface) return;
    _send(MatrixUtils.transformRect(getTransformTo(node), Offset.zero & size));
  }
}
