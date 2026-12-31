/// A radio button of a [RadioGroup].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Builds the control around a radio button.
typedef ExpressiveGroupRadioControl = Widget Function(
  BuildContext context,
  Widget focusTarget,
  bool chosen,
);

/// Builds a radio button for its [states].
typedef ExpressiveGroupRadioBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
);

/// A radio button of the [RadioGroup] above it, for a component of your own.
///
/// Give it a [control] that handles its own taps, or use
/// [ExpressiveGroupRadio.builder] for one that is only drawn. Without a
/// [RadioGroup] it is disabled.
class ExpressiveGroupRadio<T> extends StatefulWidget {
  /// A radio button for [value] in the control that [control] builds.
  const ExpressiveGroupRadio({
    required this.value,
    required this.enabled,
    required ExpressiveGroupRadioControl this.control,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : builder = null,
       semanticLabel = null,
       minimumSize = Size.zero;

  /// A radio button for [value] that [builder] draws.
  const ExpressiveGroupRadio.builder({
    required this.value,
    required this.enabled,
    required ExpressiveGroupRadioBuilder this.builder,
    this.semanticLabel,
    this.minimumSize = Size.zero,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : control = null;

  /// The value it stands for.
  final T value;

  /// Whether it can be chosen.
  final bool enabled;

  /// Builds the control around it.
  final ExpressiveGroupRadioControl? control;

  /// Draws it.
  final ExpressiveGroupRadioBuilder? builder;

  /// The name for a screen reader, with a [builder].
  final String? semanticLabel;

  /// The least size, with a [builder].
  final Size minimumSize;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<ExpressiveGroupRadio<T>> createState() =>
      _ExpressiveGroupRadioState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        ObjectFlagProperty<ExpressiveGroupRadioControl>.has('control', control),
      )
      ..add(
        ObjectFlagProperty<ExpressiveGroupRadioBuilder>.has('builder', builder),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Size>(
          'minimumSize',
          minimumSize,
          defaultValue: Size.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

class _ExpressiveGroupRadioState<T> extends State<ExpressiveGroupRadio<T>> {
  FocusNode? _own;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    final builder = widget.builder;
    final radio = RawRadioButton<T>(
      value: widget.value,
      // A control under the radio shows its own cursor.
      mouseCursor: builder == null
          ? const WidgetStatePropertyAll<MouseCursor>(MouseCursor.defer)
          : WidgetStateMouseCursor.clickable,
      focusNode: _node,
      autofocus: widget.autofocus,
      groupRegistry: registry,
      enabled: widget.enabled && registry != null,
      builder: builder == null
          // Over the control: nothing drawn and nothing hit, so the
          // control's ripple takes the pointer.
          ? (context, radio, radioStates) => const SizedBox.expand()
          : (context, radio, radioStates) =>
                _face(context, radio, radioStates, builder),
    );
    if (builder == null) {
      return widget.control!(
        context,
        radio,
        registry?.groupValue == widget.value,
      );
    }
    return MergeSemantics(child: radio);
  }

  Widget _face(
    BuildContext context,
    ToggleableStateMixin radio,
    Set<WidgetState> radioStates,
    ExpressiveGroupRadioBuilder builder,
  ) {
    final minimum = widget.minimumSize;
    // The whole target hovers, the drawn radio and the room round it.
    final Widget drawn = _PointerHover(
      builder: (context, hovered) {
        Widget drawn = builder(context, <WidgetState>{
          ...radioStates,
          // RawRadio shows a hover only while Flutter's highlight mode is
          // traditional; the radio shows one wherever a pointer rests on it,
          // as before.
          if (hovered && radio.isInteractive) WidgetState.hovered,
          if (radio.downPosition != null) WidgetState.pressed,
        });
        if (minimum != Size.zero) {
          drawn = ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: minimum.width,
              minHeight: minimum.height,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: drawn),
          );
        }
        return drawn;
      },
    );
    return Semantics(
      label: widget.semanticLabel,
      // The whole target takes the tap, the drawn radio and the room round it.
      child: ExcludeSemantics(
        child: MetaData(behavior: HitTestBehavior.opaque, child: drawn),
      ),
    );
  }
}

/// Tells its child whether a pointer is on it.
class _PointerHover extends StatefulWidget {
  const _PointerHover({required this.builder});

  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<_PointerHover> createState() => _PointerHoverState();
}

class _PointerHoverState extends State<_PointerHover> {
  bool _hovered = false;

  void _hover(bool hovered) {
    if (hovered != _hovered) setState(() => _hovered = hovered);
  }

  // Opaque, so the region counts as hit and the radio's own detector above it
  // takes the press.
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => _hover(true),
    onExit: (_) => _hover(false),
    child: widget.builder(context, _hovered),
  );
}
