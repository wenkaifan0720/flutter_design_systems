part of '../stint_mac_os_9.dart';

/// A question, as a letter: who asks, what, and where from; its words and the
/// answers under it.
class _Letter extends StatelessWidget {
  const _Letter({
    required this.who,
    required this.says,
    required this.facts,
    required this.act,
    required this.child,
  });

  final String who, says;
  final List<String> facts;

  /// The way to the talk it came from.
  final Widget act;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.px(10),
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.px(10),
        children: [
          _Face(who, size: 32, named: false),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: context.px(2),
              children: [
                Semantics(
                  header: true,
                  child: KitText(says, style: context.kit.text(context).name),
                ),
                Facts(facts),
              ],
            ),
          ),
          if (!context.isPhone) act,
        ],
      ),
      child,
      // On a phone the question has the whole line.
      if (context.isPhone)
        Align(alignment: AlignmentDirectional.centerStart, child: act),
    ],
  );
}

/// A talk over its field.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      // A notice stands over the field, not on it.
      RawToasterKeepClear(
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          child: Padding(
            padding: EdgeInsets.only(top: context.px(8)),
            // What Maya could ask goes on past a small window's edge: the mouse
            // pulls it along too.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              child: field,
            ),
          ),
        ),
      ),
    ],
  );
}

/// The field of a talk and the one button after it: to speak while it is empty,
/// to send once there are words.
class _Writes extends StatelessWidget {
  const _Writes({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.triggers,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) => CommentField(
    controller: controller,
    onSend: onSend,
    builder: (context, text, send) {
      final w = context.words, speaks = send == null && onVoice != null;
      final field = ScrollConfiguration(
        // In the field the mouse chooses words.
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: PointerDeviceKind.values
              .where((kind) => kind != PointerDeviceKind.mouse)
              .toSet(),
        ),
        child: MacOs9TextField(
          controller: text,
          focusNode: focusNode,
          hintText: hint,
          style: MacOs9Style(
            textStyle: WidgetStatePropertyAll(context.look.textTheme.list),
          ),
          minLines: 1,
          maxLines: 6,
        ),
      );
      return FieldAndButton(
        spacing: context.px(8),
        field: triggers.isEmpty
            ? field
            : MacOs9Mentions(triggers: triggers, child: field),
        button: _IconAct(
          icon: speaks ? _Drawn.speak : _Drawn.send,
          label: speaks ? w.speak : w.send,
          act: speaks ? onVoice : send,
          besideField: true,
        ),
      );
    },
  );
}

/// The field's place while a message is spoken.
class _Speaks extends StatelessWidget {
  const _Speaks({
    required this.level,
    required this.length,
    required this.onCancel,
    required this.onSend,
  });

  final double level;
  final String length;
  final VoidCallback onCancel, onSend;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Row(
      spacing: context.px(8),
      children: [
        _IconAct(icon: MacOs9Icons.close, label: w.cancel, act: onCancel),
        Expanded(child: MacOs9SoundBars.recording(level)),
        KitText(length, style: context.kit.text(context).small),
        _IconAct(icon: _Drawn.send, label: w.send, act: onSend),
      ],
    );
  }
}
