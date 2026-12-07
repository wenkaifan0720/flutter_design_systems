import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../components/pressable/pressable.dart';
import '../theme.dart';
import 'face.dart';

/// What [LedgerPressable] draws round a surface, for a surface one of ui_core's
/// behaviours presses (a toggle group's pill, a split button's half): the
/// accountant's double rule under it while the keyboard holds it, and the
/// stamp's impression while it is held, its marks a shade deeper and the
/// bare paper of its box taking the same text colour ([LedgerImpression]), each in
/// Ledger's one motion. [states] also reach the surface's own text colour through
/// [LedgerPressStates].
class LedgerStateSurface extends StatelessWidget {
  /// The states' marks round [child].
  const LedgerStateSurface({
    required this.states,
    required this.borderRadius,
    required this.child,
    this.ringInsets = EdgeInsets.zero,
    this.sinks = true,
    bool showsOverlay = true,
    @Deprecated('Use showsOverlay. This was deprecated in ledger_ui 4.1.0.')
    bool? washes,
    super.key,
  }) : showsOverlay = washes ?? showsOverlay;

  /// The surface's states, as the behaviour reports them.
  final Set<WidgetState> states;

  /// The surface's corners, which the focus rule keeps clear of and a press's
  /// overlay takes.
  final BorderRadiusGeometry borderRadius;

  /// How far the surface stands inside the box (the rule rules under the surface).
  final EdgeInsetsGeometry ringInsets;

  /// Whether a press deepens the surface's colour ([LedgerImpression]). False
  /// where the surface answers a press in its own fill, as a split button's
  /// halves do.
  final bool sinks;

  /// Whether a press also overlays the bare paper of the surface's box, its
  /// corners [borderRadius]. False where the box holds more than the mark
  /// the press deepens, as the tab bar's disc column holds its name.
  final bool showsOverlay;

  /// Whether a press also tints the bare paper of the surface's box, its
  /// corners [borderRadius]. False where the box holds more than the mark
  /// the press deepens, as the tab bar's disc column holds its name.
  @Deprecated('Use showsOverlay. This was deprecated in ledger_ui 4.1.0.')
  bool get washes => showsOverlay;

  /// The surface.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>('borderRadius', borderRadius),
      )
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('ringInsets', ringInsets))
      ..add(FlagProperty('sinks', value: sinks, ifTrue: 'sinks'))
      ..add(
        FlagProperty('showsOverlay', value: showsOverlay, ifTrue: 'washes'),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final held = states.contains(WidgetState.pressed);
    final face = LedgerPressStates(states: states, child: child);
    return LedgerFocusRing(
      borderRadius: borderRadius,
      insets: ringInsets,
      color: t.textPrimary,
      shown: states.contains(WidgetState.focused),
      child: sinks
          ? LedgerEase(
              value: held ? LedgerImpression.pressed : 0,
              builder: (context, depth, face) => LedgerImpression(
                color: t.textPrimary,
                depth: depth,
                borderRadius: showsOverlay
                    ? borderRadius.resolve(Directionality.of(context))
                    : null,
                child: face,
              ),
              child: face,
            )
          : face,
    );
  }
}

/// The same as [LedgerStateSurface].
@Deprecated('Use LedgerStateSurface. This was deprecated in ledger_ui 4.1.0.')
class LedgerStateFace extends LedgerStateSurface {
  /// The same as [LedgerStateSurface.new].
  const LedgerStateFace({
    required super.states,
    required super.borderRadius,
    required super.child,
    super.ringInsets = EdgeInsets.zero,
    super.sinks = true,
    super.showsOverlay,
    super.washes,
    super.key,
  });
}
