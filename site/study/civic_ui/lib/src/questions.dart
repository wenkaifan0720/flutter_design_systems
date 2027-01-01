part of '../stint_civic.dart';

/// Civic's own words in Stint's four languages.
extension _CivicWords on StintWords {
  String _own(String en, String ar, String zh, String es) => switch (language) {
    StintLanguage.en => en,
    StintLanguage.ar => ar,
    StintLanguage.zh => zh,
    StintLanguage.es => es,
  };

  String questionOf(int n, int of) => _own(
    'Question $n of $of',
    'السؤال ${number(n)} من ${number(of)}',
    '第 $n 个问题，共 $of 个',
    'Pregunta $n de $of',
  );
  String get yourAnswers =>
      _own('Your answers', 'إجاباتك', '你的答复', 'Tus respuestas');
  String get change => _own('Change', 'تغيير', '更改', 'Cambiar');
  String changeAnswer(String said) => _own(
    'Change your answer: $said',
    'تغيير إجابتك: $said',
    '更改答复：$said',
    'Cambiar tu respuesta: $said',
  );
  String get answered => _own('Answered', 'أُجيب عنه', '已答复', 'Respondida');
}

/// What the agents ask of Maya, one question at a time: the first is open, the
/// others wait under it by their names. What she answered stays under them,
/// with what happens next and the way to change it.
class _Questions extends StatefulWidget {
  const _Questions({this.spot});

  /// Put on the first question, or on the line that says there is none.
  final GlobalKey? spot;

  @override
  State<_Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<_Questions> {
  /// The question Maya opened; the first, unless it still waits.
  String? chosen;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words, needs = crew.needs;
    final asked = context.desk.asked;
    for (final need in needs) {
      asked[need.id] = need;
    }
    final open = needs.any((need) => need.id == chosen)
        ? chosen
        : needs.firstOrNull?.id;
    final answers = [
      for (final need in asked.values)
        if (!needs.any((other) => other.id == need.id))
          if (_answerTo(crew, need) case (final said, final change)?)
            (
              need,
              (
                said,
                // The question that stands again is the open one.
                change == null
                    ? null
                    : () {
                        chosen = need.id;
                        change();
                      },
              ),
            ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CivicSpacing.s32,
      children: [
        _Section(
          w.needsYou,
          end: needs.isEmpty ? null : context.kit.count(context, needs.length),
          child: needs.isEmpty
              ? _Card(
                  child: KeyedSubtree(
                    key: widget.spot,
                    child: Settled(w.nothingNeedsYou),
                  ),
                )
              : _Card(
                  rows: true,
                  waits: true,
                  child: CivicAnimatedRows<Need>(
                    items: needs,
                    keyOf: (need) => need.id,
                    itemBuilder: (context, need) {
                      final at = needs.indexWhere((n) => n.id == need.id);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (at > 0) const _Rule(),
                          _Question(
                            need,
                            key: at == 0 ? widget.spot : null,
                            of: (at + 1, needs.length),
                            open: need.id == open,
                            onOpen: () => setState(() => chosen = need.id),
                          ),
                        ],
                      );
                    },
                  ),
                ),
        ),
        if (answers.isNotEmpty)
          _Section(
            w.yourAnswers,
            child: _Card(
              rows: true,
              child: _Ruled([
                for (final (need, (said, change)) in answers)
                  _Answer(need, said, change),
              ]),
            ),
          ),
      ],
    );
  }

  /// What was answered to [need] and what comes of it, and the way back.
  static (String, VoidCallback?)? _answerTo(StintCrew crew, Need need) {
    final w = crew.c.words;
    switch (need) {
      case TaskNeed(:final task):
        final now = crew.c.data.tasks.where((t) => t.id == task.id);
        if (now.firstOrNull case final task? when task.done) {
          return (w.text(crew.outcomeOf(task).done), () => crew.reopen(task));
        }
        return null;
      case CardNeed(:final message):
        void change() => crew.askAgain(message);
        return switch ((message.card, message.answer)) {
          (_, null || Answer.approved) => null,
          (_, Answer.waiting) => (w.askedTheTrust, null),
          // It is at the printer's.
          (_, Answer.sent) => (w.sentToThePrinter, null),
          (CardKind.names, Answer.kept) => (w.newNamesStay, change),
          (CardKind.names, _) => (w.oldNamesBack, change),
          (CardKind.entries, _) => (w.bothSaved, change),
          _ => (w.answered, change),
        };
    }
  }
}

/// A question: open, with all that is needed to answer it, or by its name.
class _Question extends StatelessWidget {
  const _Question(
    this.need, {
    super.key,
    required this.of,
    required this.open,
    required this.onOpen,
  });

  final Need need;
  final (int, int) of;
  final bool open;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, w = context.words, need = this.need;
    final talk = _talkOf(crew, need), facts = _factsOf(crew, need);
    final question = askOf(w, need);
    final inset = _inset(context);
    if (!open) {
      return _PressRow(
        label: [question, ...facts].join(w.listSeparator),
        expanded: false,
        onPressed: onOpen,
        child: Row(
          spacing: CivicSpacing.s12,
          children: [
            _Face(need.agent, size: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                // In Arabic the line under a link stands deeper, clear of the
                // letters that reach down.
                spacing: Directionality.of(context) == TextDirection.rtl
                    ? CivicSpacing.s12
                    : CivicSpacing.s4,
                children: [
                  _LinkWords(question),
                  Text(facts.join(w.dot), style: text.quiet),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return _InCard(
      true,
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (of.$2 > 1) ...[
              Text(w.questionOf(of.$1, of.$2), style: text.quiet),
              const SizedBox(height: CivicSpacing.s4),
            ],
            Semantics(
              header: true,
              child: Text(question, style: context.civicText.headingL),
            ),
            const SizedBox(height: CivicSpacing.s12),
            // Enlarged, the way to the talk stands under who asks.
            RawBesideOrUnder(
              spacing: CivicSpacing.s12,
              underSpacing: CivicSpacing.s8,
              end: _InLine(
                child: CivicLink(
                  textStyle: _linkOf(context),
                  semanticLabel: w.openTheTalkIn(crew.titleOf(talk)),
                  onPressed: () => switch (talk.project) {
                    final project? => context.host.openRoom(project),
                    null => context.host.openTalk(talk.id),
                  },
                  child: Text(w.openTheTalk),
                ),
              ),
              child: Row(
                spacing: CivicSpacing.s12,
                children: [
                  _Face(need.agent, size: 36),
                  Expanded(
                    child: Text(
                      // No break within a name: the way to the talk goes
                      // under before one is cut.
                      [for (final fact in facts) fact.replaceAll(' ', '\u00A0')]
                          .join(w.dot),
                      style: text.quiet,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CivicSpacing.s16),
            NeedBody(need),
          ],
        ),
      ),
    );
  }
}

/// What became of a question: what was answered and what happens next, who had
/// asked, and the way to change it.
class _Answer extends StatelessWidget {
  const _Answer(this.need, this.said, this.onChange);

  final Need need;
  final String said;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), w = context.words;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _inset(context),
        vertical: CivicSpacing.s16,
      ),
      child: Row(
        spacing: CivicSpacing.s12,
        children: [
          _Face(need.agent, size: 36),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CivicSpacing.s4,
              children: [
                Text(said, style: text.name),
                Text(
                  _factsOf(context.crew, need).join(w.dot),
                  style: text.quiet,
                ),
              ],
            ),
          ),
          if (onChange != null)
            _InLine(
              child: CivicLink(
                textStyle: _linkOf(context),
                semanticLabel: w.changeAnswer(said),
                onPressed: onChange,
                child: Text(w.change),
              ),
            ),
        ],
      ),
    );
  }
}

/// Where a question was asked: in a project's talk, or the agent's own.
Talk _talkOf(StintCrew crew, Need need) => switch (need) {
  CardNeed(:final talk) => talk,
  TaskNeed(:final task) => crew.roomOf(task.project),
};

/// Who asked, where, and when.
List<String> _factsOf(StintCrew crew, Need need) {
  final talk = _talkOf(crew, need);
  return [
    crew.shortName(need.agent),
    // A chat is called by the agent's own name.
    if (talk.isRoom) crew.titleOf(talk),
    crew.stamp(need.at),
  ];
}
