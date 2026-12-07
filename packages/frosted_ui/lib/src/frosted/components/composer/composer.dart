import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_ui/material_ui.dart'
    show
        InputBorder,
        InputDecoration,
        Material,
        MaterialType,
        TextField,
        Theme,
        VisualDensity;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../editing.dart';
import '../../localizations.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/field_owner.dart';
import '../../parts/hit_slop.dart';
import '../../theme.dart';
import '../icon-button/round_button.dart';
import '../pressable/pressable.dart';
import '../../parts/styled.dart';

/// How a [FrostedComposer] stands: [messages] a single round line with the
/// seat for send at its end (a thread's reply bar), [assistant] a taller
/// box with its text over a row of tools (a prompt to an assistant).
enum FrostedComposerVariant {
  /// A single round line with send at its end.
  messages,

  /// A taller box, its text over a row of tools.
  assistant,
}

/// A composer: the box a message or a prompt is written in, a pill 48 tall of
/// the high glass in its rim and edge (the search well's), 4 round its parts.
/// The text grows with what is written (to five lines, six for an assistant),
/// an attach button (a glass round) stands before it when [onAttach] is given,
/// and at its end one seat: send, a round of the text colour act once there is text;
/// stop while a reply is [busy] and [onStop] is given; a microphone (a glass
/// round) while the box is empty and [onVoice] is given. Send hands [onSend]
/// the trimmed text and empties the box. A false [enabled] fades it and takes
/// no text.
///
/// ```dart
/// FrostedComposer(hintText: 'Message Maren', onSend: send, onAttach: attach)
/// ```
class FrostedComposer extends StatefulWidget {
  /// Creates a [FrostedComposer].
  const FrostedComposer({
    this.controller,
    this.hintText,
    this.onSend,
    this.onAttach,
    this.onVoice,
    this.onStop,
    this.onChanged,
    this.busy = false,
    this.enabled = true,
    this.variant = FrostedComposerVariant.messages,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The text, when the page owns it; the composer keeps its own otherwise.
  final TextEditingController? controller;

  /// The hint while the box is empty: "Message", or "Ask anything" for an
  /// assistant.
  final String? hintText;

  /// What send does with the written text.
  final ValueChanged<String>? onSend;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// What the attach button does; null hides it.
  final VoidCallback? onAttach;

  /// What the voice button does; null hides it.
  final VoidCallback? onVoice;

  /// What stopping a reply that is streaming does.
  final VoidCallback? onStop;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// A reply is streaming: the send seat becomes stop.
  final bool busy;

  /// Whether it takes text.
  final bool enabled;

  /// How it stands.
  final FrostedComposerVariant variant;

  /// This part's style, over the theme's `components.composer`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  State<FrostedComposer> createState() => _FrostedComposerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<String>>.has('onSend', onSend))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onAttach', onAttach))
      ..add(ObjectFlagProperty<VoidCallback>.has('onVoice', onVoice))
      ..add(ObjectFlagProperty<VoidCallback>.has('onStop', onStop))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        EnumProperty<FrostedComposerVariant>(
          'variant',
          variant,
          defaultValue: FrostedComposerVariant.messages,
        ),
      );
  }
}

class _FrostedComposerState extends State<FrostedComposer>
    with FrostedFieldOwner<FrostedComposer> {
  @override
  TextEditingController? controllerOf(FrostedComposer w) => w.controller;

  @override
  String? valueOf(FrostedComposer w) => null;

  @override
  FocusNode? focusNodeOf(FrostedComposer w) => w.focusNode;

  void _send() {
    final text = fieldController.text.trim();
    if (text.isEmpty) return;
    widget.onSend?.call(text);
    fieldController.clear();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [widget.style, FrostedTheme.of(context).components.composer],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final assistant = widget.variant == FrostedComposerVariant.assistant;
    final live = widget.enabled;
    final typed = fieldController.text.trim().isNotEmpty;
    final hint =
        widget.hintText ??
        (assistant
            ? FrostedLocalizations.of(context).askAnything
            : FrostedLocalizations.of(context).message);
    final variant = t.textTheme.titleMedium.regular;
    final line =
        MediaQuery.textScalerOf(context).scale(variant.fontSize ?? 16) *
        (variant.height ?? 1.25);
    // Room over and under the text: half what the seat leaves round a line
    // (10 at the text's own size).
    final over = ((FrostedChromeMetrics.roundButton - line) / 2).clamp(
      0.0,
      double.infinity,
    );
    // The seat and the attach stand in a finger's target round their 40
    // faces, on every platform: a target over 40 takes from the 4 the well
    // keeps round them, so the well stays 48 tall and each face 4 off its
    // rim, and the field takes that back where it meets the rim. At the
    // floor of 40 the target is the face.
    final reach =
        ((FrostedBreakpoints.touchTargetOf(context) -
                    FrostedChromeMetrics.roundButton) /
                2)
            .clamp(0.0, FrostedChromeMetrics.composerInset);
    // The hint is drawn here, not by the field, so the field is named once
    // (by the label) and a screen reader never reads the hint a second time.
    final field = FrostedFieldTarget(
      label: hint,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          alignment: AlignmentDirectional.topStart,
          children: [
            if (fieldController.text.isEmpty)
              ExcludeSemantics(
                child: IgnorePointer(
                  child: Text(
                    hint,
                    style: variant.c(t.colorScheme.textTertiary),
                  ),
                ),
              ),
            TextField(
              autofocus: widget.autofocus,
              contextMenuBuilder: FrostedTextContextMenu.editable,
              selectionControls: FrostedTextSelectionControls.of(
                Theme.of(context).platform,
              ),
              controller: fieldController,
              focusNode: fieldFocus,
              enabled: live,
              minLines: assistant ? 2 : 1,
              maxLines: assistant ? 6 : 5,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onChanged: widget.onChanged,
              style: variant,
              cursorColor: t.colorScheme.accent,
              decoration: _bareDecoration(),
            ),
          ],
        ),
      ),
    );
    // An app's outline for the composer: the send and attach buttons run
    // concentric inside it, its inset and side less (a shape the app gives the icon
    // buttons themselves wins); nothing given, the look's rounds.
    final layers = FrostedStyleLayers(
      widget.style,
      t.components.composer,
      const <WidgetState>{},
      t,
    );
    final room = layers.paddingIn(Directionality.of(context));
    const round = FrostedChromeMetrics.roundButton;
    final buttonCut = layers.within(
      FrostedCorners.full,
      own: round / 2,
      by:
          (room == null
              ? FrostedChromeMetrics.composerInset - reach
              : math.min(room.left, room.top)) +
          frostedSideWidth(layers.side),
      height: round,
    );
    final iconStyle =
        buttonCut == null ||
            FrostedStyleLayers(null, t.components.iconButton).outline != null
        ? null
        : FrostedStyle.from(shape: buttonCut);
    final Widget seat;
    if (widget.busy && widget.onStop != null) {
      seat = _Seat(
        icon: FrostedGlyphs.square,
        label: FrostedLocalizations.of(context).stop,
        onTap: live ? widget.onStop : null,
        shape: buttonCut,
      );
    } else if (typed || widget.onVoice == null) {
      seat = _Seat(
        icon: FrostedGlyphs.arrowUp,
        label: FrostedLocalizations.of(context).send,
        onTap: live && typed && !widget.busy && widget.onSend != null
            ? _send
            : null,
        shape: buttonCut,
      );
    } else {
      seat = FrostedIconButton(
        const Icon(FrostedGlyphs.microphone),
        semanticLabel: FrostedLocalizations.of(context).dictate,
        onPressed: live ? widget.onVoice : null,
        style: iconStyle,
      );
    }
    final attach = widget.onAttach == null
        ? null
        : FrostedIconButton(
            const FrostedGlyph(RawGlyph.add),
            semanticLabel: FrostedLocalizations.of(context).attach,
            onPressed: live ? widget.onAttach : null,
            style: iconStyle,
          );
    final Widget inside = assistant
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedSpacing.s8 - reach,
            children: [
              // The line answers a tap anywhere over it to the well's rim.
              FrostedFieldLineBox(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    FrostedSpacing.s12 + reach,
                    FrostedSpacing.s8 + reach,
                    FrostedSpacing.s12 + reach,
                    0,
                  ),
                  child: field,
                ),
              ),
              Row(
                spacing: FrostedSpacing.s8,
                children: [?attach, const Spacer(), seat],
              ),
            ],
          )
        // The row bottom-aligns (the seat stays by the last line as the text
        // grows), so the text stands at least as tall as the seat and one
        // line sits on its centre by alignment: at one line, bottom and
        // centre are the same place. Over several lines the first starts
        // where the one line stands.
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: FrostedSpacing.s8,
            children: [
              ?attach,
              Expanded(
                // The line answers taps from the seat's top to its bottom.
                child: FrostedFieldLineBox(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: FrostedChromeMetrics.roundButton + 2 * reach,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          attach == null
                              ? FrostedSpacing.s8 + reach
                              : FrostedSpacing.s8 - reach,
                          over + reach,
                          FrostedSpacing.s8 - reach,
                          over + reach,
                        ),
                        child: field,
                      ),
                    ),
                  ),
                ),
              ),
              seat,
            ],
          );
    final box = FrostedGlass(
      material: FrostedMaterial.well,
      radius: BorderRadius.circular(
        assistant
            ? t.corner(RawCorner.extraLarge, FrostedCorners.r22)
            : FrostedChromeMetrics.composer / 2,
      ),
      // Focused, the edge takes the accent, as a field's well does.
      edge: fieldFocus.hasFocus ? t.colorScheme.accent : t.glass.edge,
      sheen: t.glass.rim,
      padding: EdgeInsets.all(FrostedChromeMetrics.composerInset - reach),
      child: FrostedTouchTargets(child: inside),
    );
    return FrostedDim(off: !live, child: box);
  }
}

/// The composer's one seat: a round of the text colour act 40 across wearing a
/// glyph in the text colour on it; a null [onTap] fades it.
class _Seat extends StatelessWidget {
  const _Seat({
    required this.icon,
    required this.label,
    required this.onTap,
    this.shape,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  // An app's outline, concentric with the composer's; null keeps the round.
  final OutlinedBorder? shape;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    const d = FrostedChromeMetrics.roundButton;
    Widget orb = SizedBox.square(
      dimension: d,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(d / 2),
        shape: shape,
        gradients: [t.colorScheme.buttonFill],
        sheen: t.colorScheme.buttonSheen,
        shadows: onTap == null ? const <BoxShadow>[] : t.shadows.button,
        child: Center(
          child: Icon(
            icon,
            size: FrostedChromeMetrics.roundGlyph,
            color: t.colorScheme.onButton,
          ),
        ),
      ),
    );
    orb = FrostedDim(off: onTap == null, child: orb);
    return FrostedPressable(
      onPressed: onTap,
      semanticLabel: label,
      radius: FrostedStyleLayers.radiusOf(shape, d, d / 2),
      shape: shape,
      child: orb,
    );
  }
}

// The decoration of every text entry in Frosted (kept the same in
// bare_field.dart, forms.dart and composer.dart): the hint only, and every
// field that could size or place the line set, so that no
// InputDecorationTheme above the field (its padding, isDense, its
// constraints, a fill or a border) and no platform's density moves it. The
// decorator stands exactly the line's height; the look's own well draws the
// box round it and centres the line by alignment.
// InputDecoration.collapsed alone leaves the constraints and density to the
// theme.
InputDecoration _bareDecoration({String? hint, TextStyle? hintStyle}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: hintStyle,
      isCollapsed: true,
      isDense: false,
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.standard,
      constraints: const BoxConstraints(),
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
