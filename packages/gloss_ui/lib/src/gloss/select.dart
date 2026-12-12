/// Gloss's select: a field well with a pearl dial bead at its end, opening a
/// porcelain list of choices under it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'parts/chevron.dart';
import 'parts/field_frame.dart';
import 'parts/menu_parts.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';
import 'parts/corners.dart';
import 'parts/error_well.dart';

/// One choice of a [GlossSelect].
@immutable
class GlossSelectItem<T> {
  /// The choice [value], reading [label].
  const GlossSelectItem({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.leading,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its text.
  final Widget label;

  /// Optional glyph beside this option.
  final Widget? leading;

  /// Spoken name for content that has no plain text.
  final String? semanticLabel;

  /// The name used for announcements and keyboard matching.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// Whether it can be chosen.
  final bool enabled;
}

/// A Gloss select: a field well showing the choice, a pearl dial bead at
/// its end; a press opens the choices on a porcelain panel under it (above
/// it when the space is there), the chosen one checked in jade and in view.
///
/// One row is current at a time: the pointer's row takes the keyboard's
/// place (`highlightFollowsPointer`), and a list opened by a pointer lights
/// no row until the pointer or a key moves. Up and Down move, Enter
/// chooses, Escape closes and gives focus back to the field.
///
/// ```dart
/// GlossSelect<String>(labelText: 'Units', value: 'metric', items: const [GlossSelectItem(value: 'metric', label: Text('Metric')), GlossSelectItem(value: 'us', label: Text('US cups'))], onChanged: (value) {})
/// ```
class GlossSelect<T> extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A select over [items], [value] chosen.
  const GlossSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.focusNode,
    this.style,
  });

  /// The choices.
  final List<GlossSelectItem<T>> items;

  /// The chosen value; [hintText] shows when null.
  final T? value;

  /// Called with the value chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The label above the field.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// What the field says while nothing is chosen.
  final String? hintText;

  /// Custom hint content.
  final Widget? hint;

  /// Help under the field.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under the field in ruby.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// This select's own style, over [GlossThemeData.selectStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final height = glossGrownHeight(context, theme.controlHeight);
    // The field: [toggle] opens and closes its list, [open] while it shows.
    Widget anchorField(VoidCallback? toggle, bool open) => RawButton(
      onPressed: toggle,
      focusNode: focusNode,
      // A field that cannot open says nothing of opening.
      expanded: enabled ? open : null,
      // Named by its field (ui_core's RawInputDecorator), with its help.
      semanticValue: chosen?.spokenLabel,
      builder: (context, states, _) {
        final layered = RawStyleOf(
          [style, theme.selectStyle],
          {
            ...states,
            if (error != null ||
                errorText != null ||
                RawInputDecorator.isErrorOf(context))
              WidgetState.error,
          },
        );
        final pressed = states.contains(WidgetState.pressed);
        var well =
            GlossSurfaceDecoration.well(
              c,
              radius: glossCorner(theme, RawCorner.small),
            ).copyWith(
              // An app's corners for the field's well, else its own small step.
              shape: glossMould(layered, theme),
              side: layered.side,
              depth: layered.depth,
              shadows: layered.shadows,
              corners: glossCornersOf(
                theme,
                layered,
                RawCorner.small,
                Directionality.of(context),
              ),
            );
        if (layered.backgroundColor != null) {
          well = well.glazed(layered.backgroundColor!);
        }
        // Focused by the keys, the well lights jade from inside, as a
        // text field's does: that one mark, no reflection along its floor
        // as well.
        final keyed = states.contains(WidgetState.focused);
        final wrong =
            error != null ||
            errorText != null ||
            RawInputDecorator.isErrorOf(context);
        final lit = keyed && !wrong;
        // Wrong, the ruby gel under its glaze and, focused, the red light
        // inside, as a wrong field's well takes them; no rim of its own.
        well = glossErrorWell(
          well.copyWith(
            lift: enabled ? -1 : -0.45,
            edge: layered.sideColor ?? (lit ? c.focus : null),
            glow: lit ? glossFocusGlow(c) : null,
            focus: lit
                ? c.focus.withValues(alpha: 0)
                : glossGlazeOf(c, {...states, if (open) WidgetState.focused}),
            travel: states.contains(WidgetState.pressed) ? 1 : 0,
          ),
          c,
          error: wrong,
          focused: keyed,
        );
        final body = glossBodySize(layered, Size(0, height));
        // The bead keeps its size as the field grows with its words.
        final bead = math.max(
          0.0,
          glossBodySize(layered, Size(0, theme.controlHeight)).height - 14,
        );
        return SizedBox(
          width: body.width > 0 ? body.width : null,
          height: body.height,
          child: AnimatedGlossSurface(
            decoration: well,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(
                          start: GlossSpacing.regular,
                          end: GlossSpacing.small,
                        ),
                    child: RawCapCenter(
                      capHeightFactor: glossCapHeightFactor,
                      child: glossContent(
                        chosen?.label ?? hint ?? Text(hintText ?? ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body
                            .merge(layered.textStyle)
                            .copyWith(
                              color: !enabled
                                  ? c.textDisabled
                                  : chosen == null
                                  ? c.textSecondary
                                  : c.text,
                            ),
                      ),
                    ),
                  ),
                ),
                // The dial bead: a pearl knob seated at the well's end,
                // turning as the list opens.
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 7),
                  child: GlossDialBead(
                    size: bead,
                    enabled: enabled,
                    open: open,
                    pressed: pressed,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    // A select that cannot change is its field alone: nothing to open.
    final box = !enabled
        ? anchorField(null, false)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: GlossTheme.of(context)
                  .motion
                  .panelSpring
                  .dampingRatio,
              stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
            ),
            arrowKeyNavigation: true,
            semanticLabel: labelText,
            placement: const RawPopoverPlacement(margin: GlossSpacing.small),
            anchorBuilder: (context, anchor) =>
                anchorField(anchor.toggle, anchor.isOpen),
            overlayBuilder: (context, info) {
              final shown = info.animation.drive(
                Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
              );
              return FadeTransition(
                opacity: shown,
                child: AnimatedBuilder(
                  animation: info.animation,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(
                      0,
                      (1 - info.animation.value) *
                          (info.side == RawPopoverSide.above ? 6 : -6),
                    ),
                    child: child,
                  ),
                  child: _SelectList<T>(
                    items: items,
                    value: value,
                    rowHeight: height - 4,
                    maxHeight: info.maxSize.height,
                    onChosen: (v) {
                      info.close();
                      onChanged?.call(v);
                    },
                  ),
                ),
              );
            },
          );
    // It takes its column at every width, as every field does (Material's
    // dropdown field too); a row that wants it narrower gives it less.
    return GlossFieldFrame(
      label: label,
      helper: helper,
      error: error,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      child: box,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.rowHeight,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<GlossSelectItem<T>> items;
  final T? value;
  final double rowHeight;
  final double maxHeight;
  final ValueChanged<T> onChosen;

  @override
  State<_SelectList<T>> createState() => _SelectListState<T>();
}

class _SelectListState<T> extends State<_SelectList<T>> {
  static const double _inset = 4;

  late final List<FocusNode> _nodes = [
    for (final item in widget.items)
      FocusNode(debugLabel: 'GlossSelect ${item.label}'),
  ];
  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final light = c.brightness == Brightness.light;
    return GlossSurface(
      decoration:
          GlossSurfaceDecoration.porcelain(
            c,
            radius: glossCorner(theme, RawCorner.medium),
          ).copyWith(
            lift: 1,
            top: light ? const Color(0xFFFFFFFF) : const Color(0xFF343A41),
            middle: light ? const Color(0xFFF8F9FA) : const Color(0xFF2C3137),
            bottom: light ? const Color(0xFFF3F5F7) : const Color(0xFF282C32),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: (widget.rowHeight * 7.5 + 2 * _inset).clamp(
            widget.rowHeight + 2 * _inset,
            widget.maxHeight,
          ),
        ),
        // The rows scroll inside the rim: what passes the first or the last
        // row's place is cut there, concentric with the panel, so no words
        // run on into the panel's edge.
        child: Padding(
          padding: const EdgeInsets.all(_inset),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              glossCorner(theme, RawCorner.medium) - _inset,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, item) in widget.items.indexed)
                    _row(context, theme, c, i, item, light),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    GlossThemeData theme,
    GlossColors c,
    int i,
    GlossSelectItem<T> item,
    bool light,
  ) {
    final isChosen = item.value == widget.value;
    return MouseRegion(
      // The pointer's row is the current row: it takes the focus, so the
      // keys go on from it and never light a second row.
      onEnter: item.enabled ? (_) => _nodes[i].requestFocus() : null,
      child: RawButton(
        focusNode: _nodes[i],
        onPressed: item.enabled ? () => widget.onChosen(item.value) : null,
        // A long list opens on its value: the chosen row takes the keys and
        // the popover keeps it in view from the first frame.
        autofocus: isChosen,
        selected: isChosen,
        semanticSelected: isChosen,
        semanticLabel: item.spokenLabel,
        builder: (context, states, _) {
          final lit =
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered);
          final pressed = states.contains(WidgetState.pressed);
          final plate = glossRowPlate(
            c,
            highlighted: lit,
            pressed: pressed,
            radius: glossCorner(theme, RawCorner.medium) - _inset,
          );
          final words = !item.enabled
              ? c.textDisabled
              : isChosen
              ? c.jadeText
              : c.text;
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.rowHeight),
            child: AnimatedGlossSurface(
              // The lit plate alone: no streak of light across the row.
              decoration: plate.copyWith(foreground: words),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GlossSpacing.medium,
                  vertical: GlossSpacing.tight,
                ),
                child: Row(
                  children: [
                    if (item.leading != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: GlossSpacing.small,
                        ),
                        child: item.leading!,
                      ),
                    Expanded(
                      child: RawCapCenter(
                        capHeightFactor: glossCapHeightFactor,
                        child: glossContent(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.body.copyWith(
                            color: words,
                            fontWeight: isChosen
                                ? FontWeight.w600
                                : FontWeight.w400,
                            fontVariations: glossWeightAxis(
                              isChosen ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isChosen)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CustomPaint(painter: _CheckPainter(words)),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.16, size.height * 0.54)
        ..lineTo(size.width * 0.42, size.height * 0.78)
        ..lineTo(size.width * 0.86, size.height * 0.26),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.color != color;
}
