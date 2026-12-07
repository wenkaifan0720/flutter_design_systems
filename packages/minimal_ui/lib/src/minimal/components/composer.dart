import '../helpers/slots.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'pressable.dart';
import 'screen.dart';

/// A [MinimalComposer]'s register: `messages` is the one-line bordered box a
/// chat or a quick reply rests in, the attach and send squares inside it;
/// `assistant` is the issue-comment box — a taller writing area over its
/// own toolbar (attach, a model or visibility pill, dictate, send).
enum MinimalComposerVariant {
  /// The one-line box of a chat or a quick reply.
  messages,

  /// The taller writing area over its own toolbar.
  assistant,
}

/// Minimal's message input: a bordered box on the surface, a large
/// control's 40 px at rest in `messages`, growing line by line as the draft
/// does, with the 32 px attach control and send square inside it, centred on
/// the first line. Focus draws the box's hairline in the focus colour, and
/// focus on the draft takes the accent 1.5 px in from the box's outline,
/// with no ring outside it, as a text field's does.
///
/// Send is derived from the draft: the arrow when there is something to
/// send (a dimmed arrow when there is not), the solid stop square while
/// [busy],
/// the mic when the draft is empty and [onVoice] is wired. [onSend]
/// receives the trimmed draft and the field clears itself. Cmd+Enter (or
/// Ctrl+Enter) sends from the keyboard; Enter alone breaks the line.
///
/// ```dart
/// MinimalComposer(controller: draft, onSend: send)
/// ```
class MinimalComposer extends StatefulWidget {
  /// A message box.
  const MinimalComposer({
    super.key,
    this.controller,
    this.hintText,
    this.onSend,
    this.onAttach,
    this.onVoice,
    this.onDictate,
    this.onStop,
    this.onModel,
    this.onRemoveAttachment,
    this.attachment,
    this.model,
    this.busy = false,
    this.enabled = true,
    this.autofocus = false,
    this.variant = MinimalComposerVariant.messages,
    this.action,
    this.onChanged,
    this.focusNode,
    this.style,
  });

  /// The draft; null keeps one of its own.
  final TextEditingController? controller;

  /// Unstated, "Message" (messages) or "Leave a comment…" (assistant).
  final String? hintText;

  /// A file riding with the draft, shown as a chip above the text.
  final String? attachment;

  /// The assistant toolbar's pill label (a model, a visibility); the pill
  /// shows when this and [onModel] are both set.
  final String? model;

  /// Sends the trimmed draft; the field then clears itself.
  final ValueChanged<String>? onSend;

  /// Reports each edit of the draft.
  final ValueChanged<String>? onChanged;

  /// Opens a file picker: the attach control; null hides it.
  final VoidCallback? onAttach;

  /// Starts a voice message: the microphone in an empty draft; null hides it.
  final VoidCallback? onVoice;

  /// Starts dictation into the draft (assistant); null hides it.
  final VoidCallback? onDictate;

  /// Stops a streaming reply: the send seat while [busy].
  final VoidCallback? onStop;

  /// Opens the model or visibility choice behind the [model] pill; null
  /// hides the pill.
  final VoidCallback? onModel;

  /// Removes the [attachment] chip.
  final VoidCallback? onRemoveAttachment;

  /// A reply is streaming: send becomes stop.
  final bool busy;

  /// False dims the whole box once and takes no text, taps or focus; its
  /// controls leave the semantics tree, the field announcing it disabled.
  final bool enabled;

  /// Whether it takes focus when it first shows.
  final bool autofocus;

  /// Its register: messages (a chat) or assistant.
  final MinimalComposerVariant variant;

  /// The box's style, over `components.composer`, for its state (`focused`
  /// while the draft or a seat has the focus, `disabled` when not
  /// [enabled]): `fill` its surface, `side` (or `edge`) its border, `shape`,
  /// `borderRadius` and `corners` its outline, `shadows` and `depth` a
  /// lift, `minimumSize`, `maximumSize` and `fixedSize` its size,
  /// `foreground` and `textStyle` the draft's colour and text style (the hint takes
  /// the type in the quiet text colour), and `iconColor` and `iconSize` the voice
  /// seat's glyph. The send seat is a [MinimalComposerAction]
  /// (`components.composerAction`) and the attach and dictate buttons take
  /// `components.iconButton`. The box's space is reckoned from its line, so
  /// the seats and the draft keep one centre, and the box itself takes no
  /// press: `padding`, `overlay` and `tapTargetSize` do not apply.
  final MinimalStyle? style;

  /// A flow-owned action in the send seat (usually a
  /// [MinimalComposerAction]); it owns its own enabled state.
  final Widget? action;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  @override
  State<MinimalComposer> createState() => _MinimalComposerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('attachment', attachment, defaultValue: null))
      ..add(StringProperty('model', model, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<String>>.has('onSend', onSend))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAttach', onAttach))
      ..add(ObjectFlagProperty<VoidCallback>.has('onVoice', onVoice))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDictate', onDictate))
      ..add(ObjectFlagProperty<VoidCallback>.has('onStop', onStop))
      ..add(ObjectFlagProperty<VoidCallback>.has('onModel', onModel))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onRemoveAttachment',
          onRemoveAttachment,
        ),
      )
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<MinimalComposerVariant>(
          'variant',
          variant,
          defaultValue: MinimalComposerVariant.messages,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalComposerState extends State<MinimalComposer> {
  late TextEditingController _controller =
      widget.controller ?? TextEditingController();
  bool _focused = false;

  /// The draft's focus, the caller's or one of its own: the accent edge
  /// shows while it has it.
  FocusNode? _ownedDraft;
  FocusNode get _draft =>
      widget.focusNode ??
      (_ownedDraft ??= FocusNode(debugLabel: 'MinimalComposer draft'));

  @override
  void initState() {
    super.initState();
    _draft.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant MinimalComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedDraft)?.removeListener(_rebuild);
      _draft.addListener(_rebuild);
    }
    if (oldWidget.controller == widget.controller) return;
    final value = _controller.value;
    if (oldWidget.controller == null) _controller.dispose();
    _controller = widget.controller ?? TextEditingController.fromValue(value);
  }

  @override
  void dispose() {
    _draft.removeListener(_rebuild);
    _ownedDraft?.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  bool get _live => widget.enabled && !widget.busy;

  /// A disabled composer's controls stay wired to nothing rather than
  /// unwired, so they keep their full text colour: the box's own dimming is the
  /// one the eye reads, never doubled by each control's.
  static void _inert() {}

  /// A control's handler as the box's state allows it.
  VoidCallback? _wire(VoidCallback? onPressed) =>
      widget.enabled || onPressed == null ? onPressed : _inert;

  /// A control as the box's state allows it: gone from the semantics tree
  /// while the box is disabled, since it cannot be used.
  Widget _quiet(Widget control) =>
      widget.enabled ? control : ExcludeSemantics(child: control);

  void _send() {
    final value = _controller.value;
    final onSend = widget.onSend;
    if (onSend == null ||
        !_live ||
        (value.composing.isValid && !value.composing.isCollapsed)) {
      return;
    }
    final text = value.text.trim();
    if (text.isEmpty && widget.attachment == null) return;
    _controller.clear();
    onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final assistant = widget.variant == MinimalComposerVariant.assistant;
    final enabled = widget.enabled;
    final so = RawStyleOf([
      widget.style,
      t.components.composer,
    ], minimalStates(enabled: enabled, focused: _focused && enabled));
    final frame = so.outlineOr(
      t,
      assistant ? RawCorner.medium : RawCorner.small,
      assistant ? t.shapes.medium : t.shapes.small,
    );

    // One node whose reach is its outline, outermost: a tap past the line
    // lands on the line.
    final field = MinimalFieldTarget(
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.enter, meta: true): _send,
          const SingleActivator(LogicalKeyboardKey.enter, control: true): _send,
        },
        child: MinimalBareTextField(
          controller: _controller,
          focusNode: _draft,
          onChanged: widget.onChanged,
          enabled: enabled,
          autofocus: widget.autofocus,
          minLines: assistant ? 3 : 1,
          maxLines: assistant ? 10 : 6,
          style: so.text(t.body, so.foregroundColor ?? t.foreground),
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          hint:
              widget.hintText ??
              MinimalLocalizations.of(context)
                  .composerHint(assistant: assistant),
          hintStyle: so.text(t.body, t.mutedForeground),
          // A chat's box starts one line tall, so its hint is one line, cut
          // with an ellipsis: a wrapped hint would hold the box at two.
          hintMaxLines: assistant ? null : 1,
        ),
      ),
    );

    // One line's band inside the rims: the large control's height at rest,
    // more when larger text needs it. Every child of the messages row takes
    // it as its height, so at one line their centres are one centre; the
    // air above the text puts a first line of several where the one was.
    final rim = t.hairline;
    final line = minimalLineHeight(context, t.body);
    final band = math.max(
      t.density.height(MinimalChromeMetrics.controlLg) - 2 * rim,
      line + 2 * MinimalSpacing.s4,
    );
    final air = minimalLinePadding(
      height: band + 2 * rim,
      borderWidth: rim,
      line: line,
    );
    Widget seat(Widget control) => SizedBox(
      height: band,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: MinimalSpacing.s4 - rim),
        child: Center(child: control),
      ),
    );

    final attach = widget.onAttach == null
        ? null
        : _quiet(
            MinimalIconButton(
              const Icon(LucideIcons.paperclip),
              semanticLabel: MinimalLocalizations.of(context).addAttachment,
              // The assistant's toolbar is a row of small controls; the
              // messages box seats standard ones.
              size: assistant
                  ? MinimalButtonSize.small
                  : MinimalButtonSize.medium,
              variant: MinimalIconButtonVariant.ghost,
              onPressed: _wire(widget.onAttach),
            ),
          );

    final attachment = widget.attachment;
    final chip = attachment == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              MinimalSpacing.s8,
              MinimalSpacing.s8,
              MinimalSpacing.s8,
              0,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _AttachmentChip(
                name: attachment,
                onRemove: _wire(widget.onRemoveAttachment),
                quiet: !enabled,
              ),
            ),
          );

    final box = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final ready = value.text.trim().isNotEmpty || attachment != null;
        final send = _quiet(
          widget.action ??
              (widget.busy
                  ? MinimalComposerAction(
                      icon: const Icon(MinimalComposerAction.stop),
                      semanticLabel: MinimalLocalizations.of(context)
                          .stopResponse,
                      variant: widget.variant,
                      onPressed: _wire(widget.onStop),
                    )
                  : !ready && widget.onVoice != null
                  ? _Seat(
                      icon: const Icon(LucideIcons.mic),
                      label: MinimalLocalizations.of(context).voiceMessage,
                      onPressed: _wire(widget.onVoice),
                      glyph: so.iconColor,
                      glyphSize: so.iconSize,
                    )
                  : MinimalComposerAction(
                      variant: widget.variant,
                      onPressed: !enabled
                          ? (widget.onSend == null ? null : _inert)
                          : ready && _live && widget.onSend != null
                          ? _send
                          : null,
                    )),
        );

        if (!assistant) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?chip,
              // Bottom-aligned so the seats stay by the last line as the
              // draft grows; at one line every child is the band's height,
              // so bottom and centre are one place. The row's air over a
              // seat (beside a grown draft's first lines) is the nearest
              // part's; under a chip the row stands at least the tap floor,
              // so the seats and the draft reach a finger's height without
              // running into the chip's own key.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: chip == null
                      ? 0
                      : math.max(band, minimalTapTargetHeight(context)),
                ),
                child: MinimalTapReach(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (attach != null) seat(attach),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: band),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: MinimalSpacing.s8,
                                vertical: air,
                              ),
                              // By its line (ui_core keeps an entry that may
                              // wrap where it is laid out: it moves as lines
                              // come and go), on the seats' middle.
                              child: field,
                            ),
                          ),
                        ),
                      ),
                      seat(send),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        final onModel = widget.onModel;
        final model = widget.model;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?chip,
            // Several lines from the top: the first where the messages
            // box's one line stands.
            Padding(
              padding: EdgeInsets.fromLTRB(
                MinimalSpacing.s12,
                air,
                MinimalSpacing.s12,
                MinimalSpacing.s4,
              ),
              child: field,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MinimalSpacing.s4,
                0,
                MinimalSpacing.s4,
                MinimalSpacing.s4,
              ),
              child: Row(
                children: [
                  ?attach,
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: onModel == null || model == null
                          ? const SizedBox.shrink()
                          : _quiet(
                              _ModelPill(
                                label: model,
                                onPressed: _wire(onModel),
                              ),
                            ),
                    ),
                  ),
                  if (widget.onDictate != null)
                    _quiet(
                      MinimalIconButton(
                        const Icon(LucideIcons.mic),
                        semanticLabel: MinimalLocalizations.of(context)
                            .dictateMessage,
                        size: MinimalButtonSize.small,
                        variant: MinimalIconButtonVariant.ghost,
                        onPressed: _wire(widget.onDictate),
                      ),
                    ),
                  const SizedBox.square(dimension: MinimalSpacing.s4),
                  send,
                ],
              ),
            ),
          ],
        );
      },
    );

    return Material(
      type: MaterialType.transparency,
      textStyle: minimalMaterialBody(context.minimalTheme),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (focused) => setState(() => _focused = focused),
        // Disabled, the box says so round all it holds.
        child: Semantics(
          enabled: enabled ? null : false,
          child: AnimatedOpacity(
            opacity: enabled ? 1 : t.disabledOpacity,
            duration: MinimalMotion.of(context).fast,
            // Disabled, the box is the one dimmed thing: nothing inside it
            // takes a tap or a focus, and its controls say nothing.
            child: IgnorePointer(
              ignoring: !enabled,
              child: ExcludeFocus(
                excluding: !enabled,
                // At a finger the box stands in a band as tall as the floor:
                // a tap in it, or on the box's rim, lands just inside, where
                // a seat or the draft takes it.
                child: MinimalTapBand(
                  // The messages box's room is reckoned from its last line, so
                  // a grown box keeps it too: a seat's and the draft's targets
                  // reach as far under the last line as at one line.
                  childHeight: assistant ? null : band + 2 * rim,
                  // Past the rim and the toolbar's foot, onto a seat or the
                  // draft.
                  inset: MinimalSpacing.s8,
                  child: AnimatedContainer(
                    duration: MinimalMotion.of(context).fast,
                    constraints: so.boxConstraints(
                      BoxConstraints(minHeight: band + 2 * rim),
                    ),
                    decoration: minimalFrame(
                      frame,
                      fill: so.backgroundColor ?? t.card,
                      side: so.borderSide(
                        _focused && enabled ? t.ring : t.border,
                        t.hairline,
                      ),
                      shadows: so.lift(t, null),
                    ),
                    foregroundDecoration: minimalFocusEdge(
                      t,
                      shown: enabled && _draft.hasFocus,
                      shape: frame,
                    ),
                    child: box,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The send seat of a [MinimalComposer], public for a flow that owns its
/// action: a square in the accent, the act to take in both registers (32 px
/// in `messages`, 28 among the `assistant` toolbar's small controls),
/// holding the arrow (or [icon]). No [onPressed] dims it: nothing to send
/// yet.
///
/// ```dart
/// MinimalComposerAction(onPressed: send)
/// ```
class MinimalComposerAction extends StatelessWidget {
  /// A button in the composer's send seat.
  const MinimalComposerAction({
    super.key,
    this.onPressed,
    this.icon = const Icon(LucideIcons.arrowUp),
    this.semanticLabel,
    this.variant = MinimalComposerVariant.messages,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Its press; null disables it.
  final VoidCallback? onPressed;

  /// Its glyph.
  final Widget icon;

  /// What a screen reader announces.
  final String? semanticLabel;

  /// The composer register it matches.
  final MinimalComposerVariant variant;

  /// The stop seat's glyph: passed as [icon], the seat paints a filled
  /// square in the glyph's colour — an outline square at 16 px reads as a
  /// checkbox, not a stop.
  static const IconData stop = LucideIcons.square;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The seat's style, over `components.composerAction`, for its state
  /// (`disabled` without [onPressed]): `fill` its surface, `iconColor` (or
  /// `foreground`) and `iconSize` its glyph, `side` (or `edge`) a border,
  /// `shape`, `borderRadius` and `corners` its outline, `shadows` and
  /// `depth` a lift, `minimumSize`, `maximumSize` and `fixedSize` its
  /// size, and `overlay` and `tapTargetSize` its press. It holds a glyph,
  /// no words, in its seat's set space: `textStyle` and `padding` do not
  /// apply.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // Send is the act to take in either register, so it wears the accent
    // in both; only its side follows the controls beside it.
    return _Seat(
      style: RawStyleOf([
        style,
        t.components.composerAction,
      ], minimalStates(enabled: onPressed != null)),
      focusNode: focusNode,
      autofocus: autofocus,
      icon: icon,
      label: semanticLabel ?? MinimalLocalizations.of(context).sendMessage,
      onPressed: onPressed,
      fill: t.primary,
      glyph: t.primaryForeground,
      small: variant == MinimalComposerVariant.assistant,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<MinimalComposerVariant>(
          'variant',
          variant,
          defaultValue: MinimalComposerVariant.messages,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A square control in the composer, a standard control's side (a small
/// one's in the assistant toolbar): filled when [fill] is given, else the
/// bare glyph.
class _Seat extends StatelessWidget {
  const _Seat({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.fill,
    this.glyph,
    this.glyphSize,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  final FocusNode? focusNode;
  final bool autofocus;
  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? fill;
  final Color? glyph;
  final double? glyphSize;
  final bool small;

  /// The send seat's style, resolved for its state; null for the other
  /// seats.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final base = Size.square(
      t.density.height(
        small ? MinimalChromeMetrics.controlSm : MinimalChromeMetrics.control,
      ),
    );
    final size = style?.boxSize(base) ?? base;
    // Concentric inside the messages box's small step, 4 px in; the
    // toolbar's small seat keeps its own corners 2 px in.
    final inset = MinimalShapes.inset(
      t.shapes.small,
      small ? 2 : MinimalSpacing.s4,
    );
    final seat = style?.outlineOr(t, RawCorner.small, inset) ?? inset;
    final face = style?.backgroundColor ?? fill;
    final ink = style?.iconColor ?? style?.foregroundColor ?? glyph;
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      enabled: onPressed != null,
      shape: seat,
      style: style?.press,
      semanticLabel: label,
      backgroundColor: face,
      foregroundColor: face == null ? null : ink,
      child: Container(
        width: size.width,
        height: size.height,
        decoration: minimalFrame(
          seat,
          fill: face,
          side: style?.borderSide(null, t.hairline) ?? BorderSide.none,
          shadows: style?.lift(t, null),
        ),
        alignment: Alignment.center,
        child: _stops
            ? Container(
                width: _stop,
                height: _stop,
                decoration: BoxDecoration(
                  color: ink ?? t.mutedForeground,
                  borderRadius: BorderRadius.circular(t.smallRadius / 2),
                ),
              )
            : minimalGlyph(
                icon,
                size: style?.iconSize ?? glyphSize ?? MinimalIconSize.i16,
                color: ink ?? t.mutedForeground,
              ),
      ),
    );
  }

  /// Whether [icon] is the stop glyph, drawn as a solid square.
  bool get _stops => switch (icon) {
    Icon(icon: MinimalComposerAction.stop) => true,
    _ => false,
  };

  /// The solid stop square's side inside the seat.
  static const double _stop = 10;
}

/// The file riding with a draft: a 28 px hairline chip on the quiet fill,
/// the file glyph, its name, and the remove `x`.
class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({
    required this.name,
    required this.onRemove,
    required this.quiet,
  });

  final String name;
  final VoidCallback? onRemove;

  /// Keep the remove control out of the semantics tree (a disabled box).
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: MinimalSpacing.s8),
      decoration: minimalFrame(
        t.shapes.mark,
        fill: t.muted,
        side: minimalLineSide(t.border, t.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MinimalIcon(LucideIcons.fileText, size: MinimalIconSize.i14),
          const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
          Flexible(
            // A file's name is a name, in the sans, as the upload list
            // prints it; only its size would be a figure.
            child: Text(
              name,
              style: t.bodySmall.c(t.foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ExcludeSemantics(
            excluding: quiet,
            child: MinimalIconButton(
              const MinimalGlyph(RawGlyph.close),
              semanticLabel: MinimalLocalizations.of(context).removeAttachment,
              size: MinimalButtonSize.small,
              variant: MinimalIconButtonVariant.ghost,
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

/// The assistant toolbar's pill: its label in the quiet text colour and a chevron.
class _ModelPill extends StatelessWidget {
  const _ModelPill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return MinimalPressable(
      onPressed: onPressed,
      enabled: onPressed != null,
      semanticLabel: label,
      child: ExcludeSemantics(
        child: Container(
          // The toolbar's small squares' height, at the theme's density.
          constraints: BoxConstraints(
            minHeight: t.density.height(MinimalChromeMetrics.controlSm),
          ),
          padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: minimalCapLabel(
                  Text(
                    label,
                    style: t.bodySmall.c(t.mutedForeground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s4),
              const MinimalGlyph(RawGlyph.expand, size: MinimalIconSize.i14),
            ],
          ),
        ),
      ),
    );
  }
}

/// A conversation page with its composer docked at the bottom edge, over
/// the footer's hairline, and the transcript filling the rest. [bodyBuilder]
/// receives the trailing inset to give the INNER scrollable's content (never
/// the viewport), so the last message clears the composer's rule.
///
/// ```dart
/// MinimalComposerLayout(composer: MinimalComposer(onSend: send), bodyBuilder: (context, bottomInset) => ListView(padding: EdgeInsets.only(bottom: bottomInset), children: messages))
/// ```
class MinimalComposerLayout extends StatelessWidget {
  /// A page with [composer] docked under its body.
  const MinimalComposerLayout({
    super.key,
    required this.composer,
    required this.bodyBuilder,
    this.topBar,
    this.fullBleed = false,
  });

  /// The message box at the bottom.
  final Widget composer;

  /// Builds the transcript; give `bottomInset` to its scrollable's content padding.
  final Widget Function(BuildContext context, double bottomInset) bodyBuilder;

  /// The page's bar.
  final Widget? topBar;

  /// Whether the body runs to the screen's sides, without the gutter.
  final bool fullBleed;

  @override
  Widget build(BuildContext context) => MinimalScaffold(
    scroll: false,
    padding: EdgeInsets.zero,
    topBar: topBar,
    fullBleed: fullBleed,
    footer: composer,
    body: Builder(
      builder: (context) => bodyBuilder(
        context,
        MediaQuery.paddingOf(context).bottom + MinimalSpacing.s12,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, double bottomInset)
        >.has('bodyBuilder', bodyBuilder),
      )
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}
