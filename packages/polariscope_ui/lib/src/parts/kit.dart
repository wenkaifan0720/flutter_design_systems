import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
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

  /// The key a mouse rests on, as last shown.
  int? get hoveredKey => _first(WidgetState.hovered);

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
            s == WidgetState.hovered ||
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

/// The face of a small round key inside a field's pane (clear, show, step).
/// It keeps to the 22-px height of the pane's text line and overhangs it
/// into the pane's padding, so the field does not grow when it appears.
class FieldKey extends StatelessWidget {
  /// A key showing [icon] in [states]; [selected] inks it fully.
  const FieldKey({
    super.key,
    required this.icon,
    required this.states,
    this.selected = false,
  });

  /// What it shows.
  final Widget icon;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it stands for a state that is on.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final off = disabledIn(states);
    const d = 30.0;
    return SizedBox(
      width: d,
      height: 22,
      child: OverflowBox(
        maxHeight: d,
        minHeight: d,
        child: Moulding(
          // No annealed outline when off: a key that is clear at rest
          // stays clear when it cannot be pressed; its glyph fades.
          mould: Mould(
            ground: groundOf(context),
            radius: d / 2,
            residual: 0,
            // Clear at rest: drawn under a load or the focus tint.
            clear: true,
          ),
          pressed: pressedIn(states),
          focused: focusedIn(states),
          enabled: !off,
          core: 8,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                color: off
                    ? c.annealedInk
                    : selected
                    ? c.ink
                    : c.inkSoft,
                size: 18,
                // A mark in a key of fixed size, as an icon button's.
                applyTextScaling: false,
              ),
              child: icon,
            ),
          ),
        ),
      ),
    );
  }
}

/// A bare line of text entry for a part that draws its own window round it
/// (a number field, a tag input): the pane's type, cursor and hint.
class PaneText extends StatelessWidget {
  /// Entry into [controller], focused through [focusNode].
  const PaneText({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.onEditingComplete,
    this.onSubmitted,
    this.textAlign = TextAlign.start,
    this.semanticLabel,
  });

  /// The text.
  final TextEditingController controller;

  /// Its focus.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it takes text.
  final bool enabled;

  /// The keyboard it asks for.
  final TextInputType keyboardType;

  /// What it lets in.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the entry is done.
  final VoidCallback? onEditingComplete;

  /// Called with the text when it is submitted.
  final ValueChanged<String>? onSubmitted;

  /// How the text lines up.
  final TextAlign textAlign;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    Widget field = RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      enabled: enabled,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      textAlign: textAlign,
      style: theme.textTheme.body.copyWith(
        color: enabled ? c.ink : c.annealedInk,
      ),
      cursorColor: c.ink,
      cursorErrorColor: c.danger,
      selectionColor: c.ink.withValues(alpha: 0.22),
      builder: (context, f) => ReliefEditable(
        child: RawTextFieldHint(
          field: f,
          hint: ReliefText(
            f.hintText ?? '',
            style: TextStyle(color: c.inkSoft),
          ),
        ),
      ),
    );
    if (semanticLabel != null) {
      field = Semantics(label: semanticLabel, child: field);
    }
    return field;
  }
}

/// [child] at no less than [minWidth]: where its box is narrower (a phone,
/// large text) it scrolls sideways, with a thumb under it so what is out of
/// sight is known to be there, rather than squeeze its words a letter to a
/// line. [overhang] keeps room round it for a moulded edge.
class AtLeastWide extends StatefulWidget {
  /// [child], scrolled sideways when its box is under [minWidth].
  const AtLeastWide({
    super.key,
    required this.minWidth,
    required this.child,
    this.overhang = 0,
  });

  /// The least width [child] keeps.
  final double minWidth;

  /// The room kept round [child] while it scrolls.
  final double overhang;

  /// What scrolls.
  final Widget child;

  @override
  State<AtLeastWide> createState() => _AtLeastWideState();
}

class _AtLeastWideState extends State<AtLeastWide> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth >= widget.minWidth) return widget.child;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: EdgeInsets.all(widget.overhang),
              child: SizedBox(width: widget.minWidth, child: widget.child),
            ),
          ),
          const Gap(4),
          _SideThumb(
            controller: _scroll,
            fraction: box.maxWidth / (widget.minWidth + 2 * widget.overhang),
          ),
        ],
      );
    },
  );
}

/// A sideways thumb under a part wider than its box: a small key that
/// drags the part along, as a scroll area's thumb does.
class _SideThumb extends StatelessWidget {
  const _SideThumb({required this.controller, required this.fraction});

  final ScrollController controller;

  /// How much of the part shows.
  final double fraction;

  static const _thick = 12.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: _thick,
      child: LayoutBuilder(
        builder: (context, box) {
          final length = math.max(36.0, box.maxWidth * fraction);
          final travel = box.maxWidth - length;
          return ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final max =
                  controller.hasClients &&
                      controller.position.hasContentDimensions
                  ? controller.position.maxScrollExtent
                  : 0.0;
              final t = max == 0
                  ? 0.0
                  : (controller.offset / max).clamp(0.0, 1.0);
              final rtl = Directionality.of(context) == TextDirection.rtl;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (d) {
                  if (max == 0 || travel <= 0) return;
                  final by = d.delta.dx / travel * max;
                  controller.jumpTo(
                    (controller.offset + (rtl ? -by : by)).clamp(0.0, max),
                  );
                },
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: travel * t,
                      top: 0,
                      bottom: 0,
                      width: length,
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: Moulding(
                          mould: Mould(
                            ground: groundOf(context),
                            radius: _thick / 2,
                          ),
                          core: 6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

/// [face] relieved to the tinted face while its item holds the focus of a
/// one-piece part whose focus tint covers one item's box (a group's key, an
/// accordion's heading): its words keep a halo of the plastic they sit on.
Widget focusedItemFace(BuildContext context, bool focused, Widget face) =>
    focused
    ? Relief(
        ground: Moulding.focusedItemGround(context, groundOf(context)),
        child: face,
      )
    : face;

/// Builds [builder] with whether a pointer is down anywhere on it, from the
/// pointer itself: a part under a scroll view or a drag shows its press on
/// the down, before the scroll or drag claims the pointer past the slop.
class PointerHeld extends StatefulWidget {
  /// Tracks the pointers down on what [builder] builds.
  const PointerHeld({super.key, required this.builder, this.enabled = true});

  /// Builds the part, held or not.
  final Widget Function(BuildContext context, bool held) builder;

  /// Whether a pointer counts.
  final bool enabled;

  @override
  State<PointerHeld> createState() => _PointerHeldState();
}

class _PointerHeldState extends State<PointerHeld> {
  final Set<int> _down = {};

  void _set(int pointer, bool down) {
    final was = _down.isNotEmpty;
    down ? _down.add(pointer) : _down.remove(pointer);
    if (was != _down.isNotEmpty) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled ? (e) => _set(e.pointer, true) : null,
    onPointerUp: (e) => _set(e.pointer, false),
    onPointerCancel: (e) => _set(e.pointer, false),
    child: widget.builder(context, widget.enabled && _down.isNotEmpty),
  );
}
