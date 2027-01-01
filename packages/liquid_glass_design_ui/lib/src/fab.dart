import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'button.dart';
import 'glass.dart';
import 'group.dart';
import 'laws.dart';
import 'motion.dart' show GlassSteady;
import 'run.dart';
import 'sizes.dart';

/// One action of a [GlassFab].
@immutable
class GlassFabAction {
  /// An action with an [icon], said as [label].
  const GlassFabAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  /// What lies on its drop.
  final Widget icon;

  /// What a screen reader says for it.
  final String label;

  /// What it does; the actions go back into the button after it.
  final VoidCallback onPressed;
}

/// A round button that parts into its [actions], each a drop of glass of its own, and takes them back, as glass in a bar does.
///
/// A tap, Enter or Space opens and closes it; a tap beside it or Escape closes it. The actions lie along [direction], each out of its
/// neighbour; with Reduce Motion they fade. Keep [open] and [onOpenChanged] to hold it from outside, or leave them for it to hold itself.
///
/// Its actions are as large beside it as a finger's 48 beside its 56, or with a Mac's sizes 28 beside 36, at any [diameter], and their icons
/// and the room between them go with them. It comes to rest at once: after a press it goes back to its size without passing it, and as its
/// actions come out of it or go back in it swells a little, once and round its middle; rigid glass ([GlassFeel.growth] 0) doesn't swell.
///
/// ```dart
/// GlassFab(
///   icon: const Icon(Symbols.add),
///   semanticLabel: 'New',
///   actions: [
///     GlassFabAction(icon: const Icon(Symbols.photo_camera), label: 'Photo', onPressed: takePhoto),
///     GlassFabAction(icon: const Icon(Symbols.edit_note), label: 'Note', onPressed: writeNote),
///   ],
/// )
/// ```
class GlassFab extends StatefulWidget {
  /// Creates the button.
  const GlassFab({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.actions,
    this.openIcon,
    this.open,
    this.onOpenChanged,
    this.direction = AxisDirection.up,
    this.diameter,
    this.actionDiameter,
    this.spacing,
    this.tint,
    this.color,
    this.kind = GlassKind.regular,
    this.brightness,
  });

  /// What lies on the button. Open, it turns an eighth round (a plus becomes a cross) unless there is an [openIcon].
  final Widget icon;

  /// What lies on the button while it is open, in place of [icon].
  final Widget? openIcon;

  /// What a screen reader says for the button.
  final String semanticLabel;

  /// What it parts into, nearest first.
  final List<GlassFabAction> actions;

  /// Whether it is open, when the app holds it.
  final bool? open;

  /// Asked to open or close.
  final ValueChanged<bool>? onOpenChanged;

  /// Where the actions lie: above it (up), or along a bar (left, right).
  final AxisDirection direction;

  /// How large the button is: 56 when null, and 36 with a Mac's sizes ([GlassSizes]).
  final double? diameter;

  /// How large its actions are. When null they follow [diameter]: 48 at 56, and with a Mac's sizes 28 at 36, the same share at any other
  /// diameter. Their icons are half as large as they are.
  final double? actionDiameter;

  /// How far apart the button and its actions are: when null 12 at the button's usual size, and more or less as [diameter] makes it larger
  /// or smaller.
  final double? spacing;

  /// The button's colour; the page's accent when null.
  final Color? tint;

  /// The colour of the [icon]; white when null, as on a [GlassButton] with a tint.
  final Color? color;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassFab> createState() => _GlassFabState();
}

class _GlassFabState extends State<GlassFab> {
  bool _held = false;
  final _button = FocusNode(debugLabel: 'GlassFab');

  // How many actions are out: they leave one after another, nearest first, each out of the one before it, and come back farthest
  // first.
  int _out = 0;
  Timer? _step;

  void _follow() {
    final want = _open ? widget.actions.length : 0;
    _step?.cancel();
    if (Moves.of(context) != Moves.all) {
      _out = want;
      return;
    }
    void next() {
      if (!mounted || _out == want) return;
      setState(() => _out += want > _out ? 1 : -1);
      if (_out != want) _step = Timer(const Duration(milliseconds: 60), next);
    }

    next();
  }

  @override
  void didUpdateWidget(GlassFab old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open ||
        old.actions.length != widget.actions.length) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? _follow() : null,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_open && _out == 0) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? _follow() : null,
      );
    }
  }

  bool get _open => widget.open ?? _held;

  void _set(bool open) {
    if (open == _open) return;
    // Open, the keyboard is on the button, so that Escape takes the actions back (a finger shows no ring for it).
    if (open) _button.requestFocus();
    widget.onOpenChanged?.call(open);
    if (widget.open == null) {
      setState(() => _held = open);
      _follow();
    }
  }

  @override
  void dispose() {
    _step?.cancel();
    _button.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final open = _open,
        desk = GlassSizes.isDesktopOf(context),
        calm = Moves.of(context) != Moves.all,
        dir = widget.direction,
        empty = widget.actions.isEmpty;
    final horizontal = dir == AxisDirection.left || dir == AxisDirection.right;
    // The actions and the room between them follow the button's size, at a Mac's sizes too.
    final usual = desk ? 36.0 : 56.0,
        diameter = widget.diameter ?? usual,
        actionDiameter =
            widget.actionDiameter ?? diameter * (desk ? 28 / 36 : 48 / 56),
        spacing = widget.spacing ?? 12 * diameter / usual;
    final icon = widget.openIcon == null
        ? AnimatedRotation(
            turns: open ? .125 : 0,
            duration: calm ? Duration.zero : const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            child: widget.icon,
          )
        : AnimatedSwitcher(
            duration: calm ? Duration.zero : const Duration(milliseconds: 200),
            child: KeyedSubtree(
              key: ValueKey(open),
              child: open ? widget.openIcon! : widget.icon,
            ),
          );
    final button = GlassButton.round(
      expanded: empty ? null : open,
      onPressed: empty ? null : () => _set(!open),
      focusNode: _button,
      diameter: diameter,
      kind: widget.kind,
      brightness: widget.brightness,
      tint: widget.tint ?? GlassScope.accentOf(context),
      color: widget.color,
      semanticLabel: widget.semanticLabel,
      icon: icon,
    );
    final actions = [
      for (final (i, action) in widget.actions.indexed)
        GlassButton.round(
          onPressed: () {
            _set(false);
            action.onPressed();
          },
          diameter: actionDiameter,
          kind: widget.kind,
          brightness: widget.brightness,
          shown: i < _out,
          semanticLabel: action.label,
          icon: action.icon,
        ),
    ];
    return TapRegion(
      onTapOutside: open ? (_) => _set(false) : null,
      child: CallbackShortcuts(
        bindings: {
          if (open)
            const SingleActivator(LogicalKeyboardKey.escape): () {
              _set(false);
              _button.requestFocus();
            },
        },
        // Its pieces lie as far apart as the group reaches, so they rest round and each comes out of its neighbour, and come to rest at once.
        child: GlassSteady(
          child: GlassGroup(
            spacing: spacing,
            child: Flex(
              direction: horizontal ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              spacing: spacing,
              verticalDirection: dir == AxisDirection.up
                  ? VerticalDirection.up
                  : VerticalDirection.down,
              textDirection: dir == AxisDirection.left
                  ? TextDirection.rtl
                  : dir == AxisDirection.right
                  ? TextDirection.ltr
                  : null,
              children: [button, ...actions],
            ),
          ),
        ),
      ),
    );
  }
}
