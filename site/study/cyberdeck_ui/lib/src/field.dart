part of '../stint_cyberdeck.dart';

/// The deck's prompt: a sign before the words and one button at its end, the
/// microphone until there is something to send. Return sends, with Shift it
/// starts a line.
class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.triggers,
    required this.onSend,
    this.focusNode,
    this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    // Whom the words name is read before they go.
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      final w = context.words;
      final empty = value.text.trim().isEmpty,
          speaks = empty && onVoice != null;
      final field = CyberdeckTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: hint,
        leading: Icon(
          LucideIcons.chevronRightDir,
          size: 18,
          color: context.lit,
          applyTextScaling: true,
        ),
        minLines: 1,
        maxLines: 6,
        trailing: CyberdeckIconButton(
          icon: Icon(speaks ? LucideIcons.mic : LucideIcons.cornerDownLeft),
          semanticLabel: speaks ? w.speak : w.send,
          onPressed: speaks
              ? onVoice
              : empty
              ? null
              : _send,
          style: empty
              ? null
              : CyberdeckStyle(iconColor: WidgetStatePropertyAll(context.lit)),
        ),
      );
      return RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : CyberdeckMentions(triggers: triggers, child: field),
      );
    },
  );
}
