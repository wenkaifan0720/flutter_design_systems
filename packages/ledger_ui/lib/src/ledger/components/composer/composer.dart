import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/text_input.dart';
import '../../theme.dart';
import '../chip/chip.dart';
import '../icon-button/icon_button.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// How a [LedgerComposer] sits.
enum LedgerComposerKind {
  /// A message box in one round of the raised paper, 46 tall, growing to five
  /// lines: attach at its start, the text, then send, voice or stop.
  messages,

  /// A slip for a longer ask: the text on top (two lines to six), a toolbar
  /// of the page's own chips under them and the send at the foot.
  assistant,
}

/// The message input that docks at the foot of a conversation: a ringed round
/// of the raised paper holding the field, [onAttachPressed] before it, and at
/// its end the green send once there are text to send, [onVoicePressed] while
/// there are none, and the text colour stop while [sending] runs ([onStopPressed] ends
/// it). Enter sends from a hardware keyboard on a single line field; the field
/// grows with its text. Stand it as a `LedgerScreen(footer:)` or in a sheet's
/// foot, where the band owns the space round it. [LedgerComposerKind.assistant]
/// is the larger slip for an ask to an assistant, with a [toolbar] under the
/// text. Says its [semanticLabel] (the hint by default), and each action its own
/// name.
///
/// ```dart
/// LedgerComposer(controller: reply, hintText: 'Write a reply', onAttachPressed: pick, onSubmitted: () => send(reply.text))
/// ```
class LedgerComposer extends StatefulWidget {
  /// A message input that sends its text with [onSubmitted].
  const LedgerComposer({
    this.controller,
    this.hintText,
    this.kind = LedgerComposerKind.messages,
    this.onSubmitted,
    this.onStopPressed,
    this.onAttachPressed,
    this.onVoicePressed,
    this.sending = false,
    this.toolbar = const [],
    this.sendLabel,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The text typed; null gives the composer one of its own.
  final TextEditingController? controller;

  /// What stands in the field while it is empty.
  /// Null says `LedgerLocalizations.composerHint` ("Write a message" in English).
  final String? hintText;

  /// How the composer sits.
  final LedgerComposerKind kind;

  /// Sends the text; null leaves the send inert.
  final VoidCallback? onSubmitted;

  /// Ends the send in flight (shown while [sending]).
  final VoidCallback? onStopPressed;

  /// Opens the attachment picker; the glyph is left out without it.
  final VoidCallback? onAttachPressed;

  /// Starts a spoken message; shown while the field is empty.
  final VoidCallback? onVoicePressed;

  /// Whether a send is in flight: the stop shows in the send's place.
  final bool sending;

  /// The assistant slip's chips under the text.
  final List<Widget> toolbar;

  /// What a screen reader says the send is.
  /// Null says `LedgerLocalizations.send` ("Send" in English).
  final String? sendLabel;

  /// Its name for a screen reader; null speaks the hint.
  final String? semanticLabel;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.textField`: the box's paper, rule, corners,
  /// height and space, its text, and its rings' glyphs. Its rings keep
  /// concentric with corners it gives, each the corner less its inset.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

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
      ..add(EnumProperty<LedgerComposerKind>('kind', kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onSubmitted', onSubmitted))
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onStopPressed', onStopPressed),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onAttachPressed',
          onAttachPressed,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onVoicePressed', onVoicePressed),
      )
      ..add(FlagProperty('sending', value: sending, ifTrue: 'sending'))
      ..add(StringProperty('sendLabel', sendLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerComposer> createState() => _LedgerComposerState();
}

class _LedgerComposerState extends State<LedgerComposer> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void didUpdateWidget(LedgerComposer old) {
    super.didUpdateWidget(old);
    // Flutter's TextField's swap: the words carry over when the caller
    // takes its controller back, and the input's own goes when one comes.
    if (widget.controller == null && old.controller != null) {
      _own = TextEditingController.fromValue(old.controller!.value);
    } else if (widget.controller != null && old.controller == null) {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([widget.style, t.components.textField], const {});
    final direction = Directionality.of(context);
    final assistant = widget.kind == LedgerComposerKind.assistant;
    // The message box's own round: one line's, kept as the box grows.
    final round = ledgerOwnRadius(
      t,
      so,
      RawCorner.full,
      BorderRadius.circular(
        math.min(
          ledgerStep(t, RawCorner.full).topLeft.x,
          LedgerChromeMetrics.searchHeight / 2,
        ),
      ),
    );
    final slip = ledgerRadius(t, so, RawCorner.medium);
    // Corners the style gives reach the rings inside, each the corner less
    // its inset (rule 8); else the rings stay round.
    BorderRadius? within(BorderRadiusGeometry outer, double inset) =>
        ledgerGivesCorners(so)
        ? ledgerNested(outer, inset, direction).resolve(direction)
        : null;
    return Semantics(
      container: true,
      label:
          widget.semanticLabel ??
          (widget.hintText ?? LedgerLocalizations.of(context).composerHint),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) {
          // The room each ring's target takes round its 36 (4 for a finger, none
          // for a pointer), taken from the 5 round the rings.
          final room = math.min(
            _padEnd - 1,
            math.max(
              0.0,
              (RawTapTargets.of(context).sizeOn().height -
                      LedgerChromeMetrics.ringButton) /
                  2,
            ),
          );
          final words = value.text.trim().isNotEmpty;
          // A height the style pins (an app's 40 control) holds one line:
          // the line's room and the acts fitted in it, centred. The box
          // grows with the words otherwise.
          final box = so.sized(
            const BoxConstraints(minHeight: LedgerChromeMetrics.searchHeight),
          );
          final pad =
              so.padding(direction) ??
              EdgeInsetsDirectional.only(
                start: widget.onAttachPressed == null
                    ? _pad
                    : _padAttach - room,
                end: _padEnd - room,
                top: _padEnd - room,
                bottom: _padEnd - room,
              ).resolve(direction);
          final inner = assistant || !box.maxHeight.isFinite
              ? null
              : math.max(0.0, box.maxHeight - pad.vertical);
          final type = so.textStyleIn(
            t.body,
            so.foregroundColor ?? t.textPrimary,
          );
          final line =
              MediaQuery.textScalerOf(context).scale(type.fontSize ?? 16) *
              (type.height ?? 1.2);
          final lift = inner == null
              ? _lift + room
              : clampDouble((inner - line) / 2, 0, _lift + room);
          final act = inner == null
              ? null
              : math.min(
                  inner,
                  t.density.height(
                    LedgerChromeMetrics.ringButton,
                    least: LedgerChromeMetrics.minimumControlHeight,
                  ),
                );
          final field = LedgerTextInput(
            controller: _controller,
            hintText:
                (widget.hintText ??
                LedgerLocalizations.of(context).composerHint),
            style: type,
            hintStyle: so.textStyleIn(t.body, t.textTertiary),
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            maxLines: assistant
                ? _assistantLines
                : inner == null
                ? _messageLines
                : 1,
            textInputAction: assistant
                ? TextInputAction.newline
                : TextInputAction.send,
            keyboardType: TextInputType.multiline,
            // The send key sends and the field keeps the focus for the next
            // message (an empty one sends nothing): in onEditingComplete,
            // never onSubmitted, whose submit restarts the text input of a
            // field that keeps the focus (a browser's then takes no typing).
            onEditingComplete: assistant
                ? null
                : () {
                    if (words) widget.onSubmitted?.call();
                  },
          );
          final ring = within(round, _padEnd);
          final end = _End(
            sending: widget.sending,
            words: words,
            sendLabel:
                (widget.sendLabel ?? LedgerLocalizations.of(context).send),
            onSend: widget.onSubmitted,
            onStop: widget.onStopPressed,
            onVoice: widget.onVoicePressed,
            side: act,
            corners: ring,
            glyph: so.iconSize,
            target: so.tapTargetSize,
          );
          if (assistant) {
            final toolRing = within(slip, _slipFoot);
            return DecoratedBox(
              decoration: so.paper(
                BoxDecoration(
                  color: t.surface,
                  borderRadius: ledgerStep(t, RawCorner.medium),
                  border: Border.all(color: t.border),
                ),
              ),
              child: Padding(
                padding:
                    so.padding(direction) ??
                    const EdgeInsetsDirectional.fromSTEB(
                      _slipPad,
                      _slipPad,
                      _slipFoot,
                      _slipFoot,
                    ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: so.sized(
                        const BoxConstraints(minHeight: _slipMin),
                      ),
                      child: field,
                    ),
                    const SizedBox(height: _slipGap),
                    // The toolbar's rings stand at its chips' height, so
                    // the row shows one top and one bottom at every density.
                    Row(
                      spacing: _toolGap,
                      children: [
                        if (widget.onAttachPressed != null)
                          _attach(
                            side: LedgerChip.heightOf(t),
                            corners: toolRing,
                            glyph: so.iconSize,
                            target: so.tapTargetSize,
                          ),
                        Expanded(
                          child: Wrap(
                            spacing: _toolGap,
                            runSpacing: _toolGap,
                            children: widget.toolbar,
                          ),
                        ),
                        _End(
                          sending: widget.sending,
                          words: words,
                          sendLabel:
                              (widget.sendLabel ??
                              LedgerLocalizations.of(context).send),
                          onSend: widget.onSubmitted,
                          onStop: widget.onStopPressed,
                          onVoice: widget.onVoicePressed,
                          side: LedgerChip.heightOf(t),
                          corners: toolRing,
                          glyph: so.iconSize,
                          target: so.tapTargetSize,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
          return DecoratedBox(
            decoration: so.paper(
              BoxDecoration(
                color: t.surface,
                // The round of one line, kept as the box grows: its discs
                // stay concentric with the corners.
                borderRadius: round,
                border: Border.all(color: t.border),
              ),
            ),
            child: ConstrainedBox(
              constraints: box,
              child: Padding(
                padding: pad,
                child: Row(
                  crossAxisAlignment: inner == null
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.center,
                  spacing: _gap - room,
                  children: [
                    if (widget.onAttachPressed != null)
                      _attach(
                        side: act,
                        corners: ring,
                        glyph: so.iconSize,
                        target: so.tapTargetSize,
                      ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: lift),
                        child: field,
                      ),
                    ),
                    // Growing, the acts keep to the last line: on one line's
                    // middle, as the box is one line tall at first.
                    if (inner == null)
                      ConstrainedBox(
                        constraints: BoxConstraints(minHeight: line + 2 * lift),
                        child: Align(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: end,
                        ),
                      )
                    else
                      end,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The attach ring: the small icon button, or at [side] (the assistant's
  /// toolbar, beside its chips) the composer's own ring.
  Widget _attach({
    double? side,
    BorderRadius? corners,
    double? glyph,
    Size? target,
  }) => side == null
      ? LedgerIconButton.outlined(
          const Icon(LucideIcons.paperclip),
          semanticLabel: LedgerLocalizations.of(context).attach,
          size: LedgerIconButtonSize.small,
          onPressed: widget.onAttachPressed,
          style: _ringStyle(corners, glyph),
        )
      : _Disc(
          icon: const Icon(LucideIcons.paperclip),
          label: LedgerLocalizations.of(context).attach,
          ringed: true,
          side: side,
          corners: corners,
          glyph: glyph,
          target: target,
          onTap: widget.onAttachPressed,
        );

  // The message round is the search
  // field's 46, its acts the 36 rings and discs of the top bar, 5 round them.
  static const int _messageLines = 5;
  static const int _assistantLines = 6;
  static const double _pad = 16;
  static const double _round = 46;
  static const double _act = 36;
  // Each act centred in the round's height.
  static const double _padAttach = (_round - _act) / 2;
  static const double _padEnd = (_round - _act) / 2;
  static const double _gap = 8;
  static const double _lift = 10;
  static const double _slipPad = 16;
  static const double _slipFoot = 10;
  static const double _slipMin = 48;
  static const double _slipGap = 8;
  static const double _toolGap = 6;
}

/// The end of the composer: send, voice or stop.
class _End extends StatelessWidget {
  const _End({
    required this.sending,
    required this.words,
    required this.sendLabel,
    required this.onSend,
    required this.onStop,
    required this.onVoice,
    this.side,
    this.corners,
    this.glyph,
    this.target,
  });

  final bool sending;
  final bool words;
  final String sendLabel;
  final VoidCallback? onSend;
  final VoidCallback? onStop;
  final VoidCallback? onVoice;

  /// The side its ring stands at; null, the small icon button's.
  final double? side;

  /// Its ring's corners, concentric with the composer's; null keeps it round.
  final BorderRadius? corners;

  /// Its glyph's size; null keeps the ring's own.
  final double? glyph;

  /// Its touch target; null, the minimum's.
  final Size? target;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    if (sending && onStop != null) {
      return _Disc(
        icon: const Icon(LucideIcons.square),
        label: LedgerLocalizations.of(context).stop,
        fill: t.textPrimary,
        ink: t.surface,
        side: side,
        corners: corners,
        glyph: glyph,
        target: target,
        onTap: onStop,
      );
    }
    if (!words && onVoice != null) {
      return side == null
          ? LedgerIconButton.outlined(
              const Icon(LucideIcons.mic),
              semanticLabel: LedgerLocalizations.of(context).voiceMessage,
              size: LedgerIconButtonSize.small,
              onPressed: onVoice,
              style: _ringStyle(corners, glyph),
            )
          : _Disc(
              icon: const Icon(LucideIcons.mic),
              label: LedgerLocalizations.of(context).voiceMessage,
              ringed: true,
              side: side,
              corners: corners,
              glyph: glyph,
              target: target,
              onTap: onVoice,
            );
    }
    // With nothing to send it is written in pencil, as any act out of
    // reach: no fill, the light rule round it, its arrow in the third ink.
    final live = words && onSend != null;
    return _Disc(
      icon: const Icon(LucideIcons.arrowUp),
      label: sendLabel,
      fill: live ? t.accent : null,
      ink: live ? t.onAccent : t.textTertiary,
      ringed: !live,
      side: side,
      corners: corners,
      glyph: glyph,
      target: target,
      onTap: words ? onSend : null,
    );
  }
}

/// A round action of the composer: 36 across at standard and 4 off each
/// density step, as the small icon button beside it is (or [side] across),
/// a glyph in its middle; filled, or [ringed] in the rule as that button.
class _Disc extends StatelessWidget {
  const _Disc({
    required this.icon,
    required this.label,
    required this.onTap,
    this.fill,
    this.ink,
    this.ringed = false,
    this.side,
    this.corners,
    this.glyph,
    this.target,
  });

  final Widget icon;
  final String label;
  final Color? fill;
  final Color? ink;
  final bool ringed;
  final double? side;
  final BorderRadius? corners;
  final double? glyph;
  final Size? target;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final across =
        side ??
        t.density.height(
          LedgerChromeMetrics.ringButton,
          least: LedgerChromeMetrics.minimumControlHeight,
        );
    return RawTapTargetPadding(
      minSize: target,
      child: LedgerPressable(
        onTap: onTap,
        semanticLabel: label,
        borderRadius: corners ?? BorderRadius.circular(across / 2),
        child: Container(
          width: across,
          height: across,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            shape: corners == null ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: corners,
            border: ringed ? Border.all(color: t.border) : null,
          ),
          child: ledgerIcon(
            context,
            icon,
            size: glyph ?? LedgerChromeMetrics.ringGlyph,
            // A ringed way that cannot act is in pencil.
            color: onTap == null && ringed
                ? t.textTertiary
                : ink ?? t.textPrimary,
          ),
        ),
      ),
    );
  }
}

// The small icon button's style inside the composer: [corners] concentric with
// the composer's, [glyph] its glyph's size; null where neither is given.
LedgerStyle? _ringStyle(BorderRadius? corners, double? glyph) =>
    corners == null && glyph == null
    ? null
    : LedgerStyle(
        borderRadius: corners == null ? null : WidgetStatePropertyAll(corners),
        iconSize: glyph == null ? null : WidgetStatePropertyAll(glyph),
      );
