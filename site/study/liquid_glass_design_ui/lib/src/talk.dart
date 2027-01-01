part of '../stint_liquid_glass_design.dart';

/// The colour of the page a talk is on: a talk's own white, a new one's grey while it is a form.
Color _groundOf(BuildContext context) => (context.findAncestorWidgetOfExactType<_Page>()?.talk ?? false ? _Ink.talk : _Ink.ground).at(context);

/// A talk with its field floating over its foot, as in Messages: the words run under the glass of the bar and of the field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final room = _Room.of(context), sides = _sides(context), media = MediaQuery.of(context);
    final photograph = context.findAncestorWidgetOfExactType<_Page>()?.overPhotograph(context) ?? false;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Beside an inspector it has the room that is left.
        Padding(
          padding: EdgeInsets.only(left: media.padding.left, right: media.padding.right),
          child: MediaQuery(
            data: media.copyWith(padding: EdgeInsets.only(top: room.top, bottom: room.fieldHigh)),
            child: talk,
          ),
        ),
        // The edge is the page's own colour, which would hide a photograph.
        if (!photograph) Positioned(left: 0, right: 0, bottom: 0, height: room.fieldHigh + 16, child: _Veil(_groundOf(context), foot: true)),
        Positioned(
          left: sides.left,
          right: sides.right,
          bottom: room.under,
          child: _Measured(
            onSize: (size) {
              if (context.mounted) room.field.value = size.height;
            },
            child: _Floats(child: field),
          ),
        ),
      ],
    );
  }
}

/// A form that scrolls under the bar and under the field of a talk that begins.
class _OverField extends StatelessWidget {
  const _OverField(this.form);

  final Widget form;

  @override
  Widget build(BuildContext context) {
    final room = _Room.of(context), sides = _sides(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(sides.left, room.top, sides.right, room.fieldHigh + 16),
      child: form,
    );
  }
}

/// Where a message is in what its writer says in one go, for its bubble.
class _InRun extends InheritedWidget {
  const _InRun({required this.message, required this.position, required super.child});

  final Message message;
  final RawChatRunPosition position;

  static _InRun? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InRun>();

  @override
  bool updateShouldNotify(_InRun old) => position != old.position || message != old.message;
}

/// What a held message offers: its words, to take along.
List<GlassMenuItem> _copies(BuildContext context, String words) => [
  GlassMenuItem(
    label: WidgetsLocalizations.of(context).copyButtonLabel,
    icon: const Icon(CupertinoIcons.doc_on_doc),
    onPressed: () => Clipboard.setData(ClipboardData(text: words)),
  ),
];

/// A message as Messages sets it: Maya's own at the end in the accent, everybody else's at the start in grey with their picture at the foot of
/// what they said in one go; what came with the words on a card under them.
class _Message extends StatelessWidget {
  const _Message(this.line);

  final MessageLine line;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words, m = line.message, text = context.kit.text(context);
    final own = m.who == 'maya', follows = line.follows && !line.startsDay;
    final position = switch ((follows, line.followed)) {
      (false, false) => RawChatRunPosition.single,
      (false, true) => RawChatRunPosition.first,
      (true, true) => RawChatRunPosition.middle,
      (true, false) => RawChatRunPosition.last,
    };
    final words = w.text(m.text);
    final Widget said;
    if (own) {
      said = GlassChatBubble(
        side: RawChatSide.outgoing,
        text: words,
        position: position,
        time: m.at,
        menu: _copies(context, words),
        child: switch (m.voice) {
          final length? => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [VoiceBars(length), Text(words)],
          ),
          null => null,
        },
      );
    } else {
      said = Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          SizedBox(width: 28, child: line.followed ? null : ExcludeSemantics(child: _Face(m.who, size: 28))),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!follows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(crew.shortName(m.who), style: text.small),
                  ),
                _InRun(message: m, position: position, child: MessageBody(m)),
              ],
            ),
          ),
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.only(
        top: follows
            ? 3
            : line.startsDay
            ? 0
            : 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (line.startsDay)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 18, 0, 12),
              child: Text(
                crew.stamp(m.at),
                textAlign: TextAlign.center,
                style: text.small.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          said,
        ],
      ),
    );
  }
}

/// The room round a field: none, so that it begins and ends with what is said over it. Only a phone's that floats stands as far from the
/// screen's sides as Messages' does, inside the screen's corners, and in line with the talk while the keyboard is up.
EdgeInsets _besideField(BuildContext context) => context.isPhone && _Floats.of(context) && MediaQuery.viewInsetsOf(context).bottom == 0
    ? EdgeInsets.symmetric(horizontal: 28 - GlassListSection.marginOf(context).left)
    : EdgeInsets.zero;

/// Where one writes: Messages' field, a microphone in it while it is empty.
class _TalkField extends StatelessWidget {
  const _TalkField({required this.controller, this.focusNode, required this.hint, required this.triggers, required this.onSend, this.onVoice});

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) {
    final w = context.words, desk = GlassDevice.of(context) == GlassDevice.desktop, beside = _besideField(context);
    final field = Stack(
      children: [
        GlassComposer(margin: beside, controller: controller, focusNode: focusNode, hintText: hint, semanticLabel: hint, sendLabel: w.send, onSend: onSend),
        if (onVoice case final onVoice?)
          PositionedDirectional(
            end: beside.right + (desk ? 2 : 3),
            top: 0,
            bottom: 0,
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? Center(
                      child: _PlainKey(CupertinoIcons.mic, label: w.speak, side: desk ? 24 : 36, quiet: true, onPressed: onVoice),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
      ],
    );
    // On a card it stands clear of what was said last, its ring as well, and as far from the card's foot as from its sides.
    final clear = _Floats.of(context) ? field : Padding(padding: desk ? const EdgeInsets.only(top: 16, bottom: 4) : const EdgeInsets.only(top: 8), child: field);
    return triggers.isEmpty ? clear : GlassMentions(triggers: triggers, child: clear);
  }
}

/// The field's place while a message is spoken: a key that drops it, and in the field's glass how loud it is, how long, and the send key.
class _Speaking extends StatelessWidget {
  const _Speaking({required this.level, required this.length, required this.onCancel, required this.onSend});

  final double level;
  final String length;
  final VoidCallback onCancel, onSend;

  @override
  Widget build(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop, w = context.words;
    return Padding(
      padding: _besideField(context),
      child: Row(
        spacing: desk ? 8 : 11,
        children: [
          GlassButton.round(onPressed: onCancel, diameter: desk ? 28 : 40.67, semanticLabel: w.cancel, icon: const Icon(CupertinoIcons.xmark)),
          Expanded(
            child: Glass(
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(16, desk ? 4 : 6.33, 6, desk ? 4 : 6.33),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(child: GlassSoundBars.recording(level: level, height: desk ? 20 : 26)),
                    Text(length, style: context.kit.text(context).small),
                    GlassButton.round(
                      onPressed: onSend,
                      diameter: desk ? 20 : 28,
                      tint: _Ink.accent(context),
                      semanticLabel: w.send,
                      icon: Icon(CupertinoIcons.arrow_up, size: desk ? 12 : 16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A spoken message to play, in the ink of the words round it.
class _Voice extends StatelessWidget {
  const _Voice({required this.levels, required this.position, required this.length, required this.playing, required this.onPlay, required this.onSeek});

  final List<double> levels;
  final Duration position, length;
  final bool playing;
  final VoidCallback onPlay;
  final ValueChanged<Duration> onSeek;

  @override
  Widget build(BuildContext context) {
    final w = context.words, ink = DefaultTextStyle.of(context).style.color ?? _Ink.label.at(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        RawButton(
          onPressed: onPlay,
          semanticLabel: playing ? w.pause : w.play,
          excludeSemantics: true,
          mouseCursor: SystemMouseCursors.click,
          builder: (context, states, _) => GlassFocusRing(
            shown: states.contains(WidgetState.focused),
            shape: const GlassShape.capsule(),
            child: SizedBox.square(
              dimension: 32,
              child: Icon(playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill, size: 20, color: ink),
            ),
          ),
        ),
        Flexible(
          child: SizedBox(
            width: 150,
            child: GlassSoundBars(
              levels: levels,
              position: position,
              duration: length,
              onSeek: onSeek,
              height: 26,
              color: ink,
              aheadColor: ink.withValues(alpha: .5),
              semanticLabel: w.voiceMessage,
            ),
          ),
        ),
        Text(
          w.playLength(length),
          style: TextStyle(fontSize: 13, color: ink, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}
