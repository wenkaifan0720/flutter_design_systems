import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import '../ends_in_action.dart';
import '../kept_place.dart' show StandsIn;
import 'at_foot.dart';
import 'cards.dart';
import 'edges.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// A talk: its messages, the newest at the foot, and the field to write in. It
/// runs to the window's sides, so that no card's shadow is cut; its words keep
/// to a column in the middle.
class TalkView extends StatefulWidget {
  const TalkView(this.talk, {super.key, this.beside = false});

  final Talk talk;

  /// Whether something stands at its end, where the talk then stops short.
  final bool beside;

  @override
  State<TalkView> createState() => _TalkViewState();
}

/// What scrolls a talk. It opens at its end, in its first frame: from beyond it,
/// the list comes back to it as it is laid out.
class _TalkScroll extends ScrollController with StandsIn {
  _TalkScroll() : super(initialScrollOffset: 1e6);
}

class _TalkViewState extends State<TalkView> {
  final scroll = _TalkScroll();
  final focus = FocusNode();
  RawMentionsController get field => context.host.wordsFor(widget.talk.id);
  int seen = 0;
  bool atEnd = true, speaking = false;

  @override
  void initState() {
    super.initState();
    final host = context.host;
    if (host.writesOn == widget.talk.id) {
      host.writesOn = null;
      focus.requestFocus();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.host.crew.read(widget.talk);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scroll.standIn(context);
  }

  @override
  void dispose() {
    scroll.dispose();
    focus.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    context.host.crew.say(widget.talk, text);
    _toEnd();
  }

  // What was said into the microphone: the study hears a suggestion.
  void _spoke(Duration length) {
    final crew = context.host.crew, talk = widget.talk;
    setState(() => speaking = false);
    final offer = crew.offersIn(talk).firstOrNull;
    if (offer == null) {
      crew.say(talk, crew.c.words.thatsAll, voice: length);
    } else {
      crew.ask(talk, offer, voice: length);
    }
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!scroll.hasClients) return;
    final end = scroll.position.maxScrollExtent;
    if (rawReduceMotionOf(context)) return scroll.jumpTo(end);
    scroll.animateTo(
      end,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  });

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final talk = widget.talk, messages = talk.messages;
    if (atEnd) seen = messages.length;
    final offers = crew.offersIn(talk);
    final room = kit.talkPadding(context, beside: widget.beside);
    // Between two, what Maya writes stands on her side, as in every chat; in a
    // room everybody has a face and the lines stand under each other.
    final sides = !talk.isRoom;
    final low = context.isLow;
    final suggestions = offers.isEmpty
        ? null
        : ManyActs(
            gap: kit.along(8),
            acts: [
              for (final offer in offers)
                kit.button(
                  context,
                  w.text(offer.text),
                  () {
                    crew.ask(talk, offer);
                    _toEnd();
                  },
                  sign: kit.face(context, offer.agent, size: 18),
                  small: true,
                ),
            ],
          );
    final frame = kit.talkFrame(
      context,
      beside: widget.beside,
      talk: kit.follow(
        context,
        controller: scroll,
        newCount: atEnd ? 0 : messages.length - seen,
        onFollowing: (following) => setState(() {
          atEnd = following;
          seen = messages.length;
        }),
        // Tab goes through the messages before the field: what the field covers
        // would come after it, and what has gone under the bar before the bar.
        child: StintGroup(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              controller: scroll,
              child: StandsAtFoot(
                room: box.maxHeight,
                padding: room,
                child: TalkColumn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (messages.isEmpty) _TalkStart(talk),
                      for (final (i, m) in messages.indexed)
                        KeyedSubtree(
                          key: ObjectKey(m),
                          child: Builder(
                            builder: (context) => kit.message(
                              context,
                              MessageLine(
                                m,
                                sides: sides,
                                startsDay:
                                    i == 0 ||
                                    !_sameDay(messages[i - 1].at, m.at),
                                follows: i > 0 && _follows(messages[i - 1], m),
                                followed:
                                    i + 1 < messages.length &&
                                    _follows(m, messages[i + 1]),
                              ),
                            ),
                          ),
                        ),
                      // In a low window they would take the talk's own room.
                      if (low && suggestions != null)
                        Padding(
                          padding: EdgeInsets.only(top: kit.down(12)),
                          child: suggestions,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      field: TalkColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!low && suggestions != null)
              Padding(
                padding: EdgeInsets.only(bottom: kit.down(10)),
                child: suggestions,
              ),
            if (speaking)
              _Speaking(
                onCancel: () => setState(() => speaking = false),
                onSend: _spoke,
              )
            else
              Writing(
                controller: field,
                focusNode: focus,
                hint: talk.isRoom
                    ? context.isPhone
                          ? w.writeInRoomShort
                          : w.writeInRoom
                    : w.messageTo(crew.titleOf(talk)),
                onSend: _send,
                onVoice: () => setState(() => speaking = true),
              ),
          ],
        ),
      ),
    );
    if (!low || !largeText(context)) return frame;
    // Where the page's head and the field leave the talk nothing, the page
    // scrolls from the field up to it.
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        primary: false,
        reverse: true,
        child: SizedBox(height: math.max(box.maxHeight, 300), child: frame),
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      calendarDay(a) == calendarDay(b);

  // Whether [next] goes on with what [message] said: the same author, within
  // ten minutes.
  static bool _follows(Message message, Message next) =>
      message.who == next.who &&
      next.at.difference(message.at).inMinutes.abs() < 10;
}

/// The page of a chat: one column, as wide as its talk, where the talk stands
/// [alone]; else it keeps its room.
class TalkRoom extends StatelessWidget {
  const TalkRoom({super.key, this.alone = true, required this.child});

  final bool alone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    return PageColumn(
      runsOn: kit.talkBarRunsOn,
      width: alone
          ? (context) =>
                kit.talkWidth +
                kit.talkPadding(context, beside: false).horizontal
          : null,
      child: child,
    );
  }
}

/// The one column of a talk: its messages and its field, as wide as the page leaves
/// them ([TalkRoom]).
class TalkColumn extends StatelessWidget {
  const TalkColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: double.infinity),
      child: child,
    ),
  );
}

/// What stands in a talk before its first message.
class _TalkStart extends StatelessWidget {
  const _TalkStart(this.talk);

  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final agent = switch (talk.only) {
      final who? => agentOf(who),
      null => null,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: kit.down(20)),
      child: Column(
        spacing: kit.down(12),
        children: [
          TalkFace(talk, size: 52),
          KitText(crew.titleOf(talk), style: kit.text(context).title),
          KitText(
            agent != null
                ? w.text(agent.about)
                : talk.isRoom
                ? w.roomIsEmpty
                : w.chatIsEmpty,
            textAlign: TextAlign.center,
            style: kit.text(context).quiet,
          ),
        ],
      ),
    );
  }
}

/// The field, with the lists that open after an @ and a #.
class Writing extends StatelessWidget {
  const Writing({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSend,
    this.onVoice,
  });

  final RawMentionsController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    return kit.field(
      context,
      controller: controller,
      focusNode: focusNode,
      hint: hint,
      onSend: onSend,
      onVoice: onVoice,
      triggers: [
        RawMentionTrigger(
          '@',
          label: w.agentsAndPeople,
          options: [
            for (final id in everybodyElse)
              RawMentionOption(
                '@${crew.shortName(id)}',
                title: c.personName(id),
                subtitle: c.roleOf(id),
                leading: kit.quietFace(context, id, size: 28),
                value: id,
              ),
          ],
        ),
        RawMentionTrigger(
          '#',
          label: w.tasks,
          options: [
            for (final task in c.data.tasks)
              if (!task.done)
                RawMentionOption(
                  w.text(task.title),
                  title: w.text(task.title),
                  subtitle: c.projectName(task.project),
                  value: task,
                ),
          ],
        ),
      ],
    );
  }
}

/// The field while Maya speaks.
class _Speaking extends StatefulWidget {
  const _Speaking({required this.onCancel, required this.onSend});

  final VoidCallback onCancel;
  final ValueChanged<Duration> onSend;

  @override
  State<_Speaking> createState() => _SpeakingState();
}

class _SpeakingState extends State<_Speaking>
    with SingleTickerProviderStateMixin {
  late final Ticker ticker;
  Duration length = Duration.zero;

  @override
  void initState() {
    super.initState();
    ticker = createTicker((elapsed) => setState(() => length = elapsed))
      ..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  // The study listens to nothing: a voice's rise and fall, reckoned.
  double get level {
    final t = length.inMilliseconds / 1000;
    final phrase = math.max(0.0, math.sin(t * 1.9)) * .5 + .35;
    return (phrase * (.55 + .45 * math.sin(t * 11.3).abs())).clamp(.08, 1);
  }

  @override
  Widget build(BuildContext context) => context.kit.speaking(
    context,
    level: level,
    length: context.words.playLength(length),
    onCancel: widget.onCancel,
    onSend: () => widget.onSend(
      length < const Duration(seconds: 1) ? const Duration(seconds: 1) : length,
    ),
  );
}

/// A spoken message: play it, or read what was heard.
class VoiceBars extends StatefulWidget {
  const VoiceBars(this.length, {super.key});

  final Duration length;

  @override
  State<VoiceBars> createState() => _VoiceBarsState();
}

class _VoiceBarsState extends State<VoiceBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController play =
      AnimationController(
          vsync: this,
          duration: widget.length,
          // With animations off it would play twenty times too fast.
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addListener(() => setState(() {}))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) play.value = 0;
        });

  static final _levels = [
    for (var i = 0; i < 36; i++)
      .2 + .75 * (math.sin(i * .7).abs() * (.5 + .5 * math.cos(i * 1.7).abs())),
  ];

  @override
  void dispose() {
    play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => context.kit.voice(
    context,
    levels: _levels,
    position: widget.length * play.value,
    length: widget.length,
    playing: play.isAnimating,
    onPlay: () {
      play.isAnimating ? play.stop() : play.forward();
      setState(() {});
    },
    onSeek: (at) => play.value =
        at.inMilliseconds / math.max(1, widget.length.inMilliseconds),
  );
}

/// One message: who, when, the words, and what came with them.
class MessageLine extends StatelessWidget {
  const MessageLine(
    this.message, {
    super.key,
    required this.sides,
    required this.follows,
    required this.followed,
    this.startsDay = false,
  });

  final Message message;

  /// Whether Maya's words stand on her side of the talk.
  final bool sides;

  /// Whether the message before is from the same teammate, and the one after.
  final bool follows, followed;

  /// Whether it is the first of its day, for a look that parts the days.
  final bool startsDay;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    final crew = context.crew, m = message;
    final words = context.words.text(m.text);
    if (sides && m.who == 'maya') {
      return Padding(
        padding: EdgeInsets.only(top: kit.down(follows ? 3 : 18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: kit.down(8),
          children: [
            if (m.voice case final length?) VoiceBars(length),
            SizedBox(
              width: double.infinity,
              child: kit.bubble(
                context,
                words,
                own: true,
                position: switch ((follows, followed)) {
                  (false, false) => RawChatRunPosition.single,
                  (false, true) => RawChatRunPosition.first,
                  (true, true) => RawChatRunPosition.middle,
                  (true, false) => RawChatRunPosition.last,
                },
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: kit.down(follows ? 8 : 20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kit.along(context.isPhone ? 10 : 14),
        children: [
          SizedBox(
            width: kit.along(36) * kit.faceGrowth(context),
            // The name stands beside it.
            child: follows ? null : kit.quietFace(context, m.who),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!follows) _NameAndStamp(m.who, crew.stamp(m.at)),
                MessageBody(m, follows: follows),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Who says it, and when: the time under the name where it is so long that it
/// would leave the name no room.
class _NameAndStamp extends StatelessWidget {
  const _NameAndStamp(this.who, this.stamp);

  final String who, stamp;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final said = kit.wrote(
      context,
      who,
      KitText(context.crew.shortName(who), style: text.name),
    );
    final at = KitText(stamp, style: text.small);
    return LayoutBuilder(
      builder: (context, box) =>
          widthOfAll(context, [TextSpan(text: stamp)], text.small) >
              box.maxWidth * .7
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [said, at],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: kit.along(8),
              children: [
                Flexible(child: said),
                at,
              ],
            ),
    );
  }
}

/// What a message says: the work before it, the voice, the words and the card.
class MessageBody extends StatelessWidget {
  const MessageBody(this.message, {super.key, this.follows = false});

  final Message message;

  /// Whether the message before is from the same teammate.
  final bool follows;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, m = message;
    final style = kit.open(kit.text(context).body, 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (m.work != null) _WorkLine(m),
        if (m.voice case final length?)
          Padding(
            padding: EdgeInsets.symmetric(vertical: kit.down(6)),
            child: VoiceBars(length),
          ),
        if (m.arrived) ...[
          SizedBox(height: kit.down(2)),
          kit.says(
            context,
            m,
            kit.arriving(
              namedIn(
                context.words.text(m.text),
                style: style,
                colorOf: (who) => kit.nameColor(context, who),
              ),
              isNew: m.isNew && m.work != null,
              style: style,
            ),
            follows: follows,
          ),
          if (m.card != null)
            Padding(
              padding: EdgeInsets.only(top: kit.down(10)),
              child: kit.appear(isNew: m.isNew, child: MessageCard(m)),
            ),
        ],
      ],
    );
  }
}

/// What the agent did for its answer: live while it works, then one line that
/// unfolds.
class _WorkLine extends StatefulWidget {
  const _WorkLine(this.message);

  final Message message;

  @override
  State<_WorkLine> createState() => _WorkLineState();
}

class _WorkLineState extends State<_WorkLine> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final work = widget.message.work!;
    final steps = work.stopped
        ? const <TeamText>[]
        : work.finished
        ? (open ? work.steps : const <TeamText>[])
        : work.steps.take(work.done).toList();
    Widget act(String label, VoidCallback onPressed) => kit.button(
      context,
      label,
      onPressed,
      act: StudioAct.quiet,
      small: true,
    );
    // The words are quiet on what they stand on, which may be a balloon.
    TextStyle small(BuildContext context) {
      final text = kit.text(context);
      return text.quiet.copyWith(color: text.faint);
    }

    final line = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        kit.swap<(bool, bool)>((work.finished, work.stopped), (context, state) {
          final (finished, stopped) = state;
          if (finished && !stopped) {
            return kit.unfolds(
              context,
              w.workedFor(work.seconds),
              open: open,
              onPressed: () => setState(() => open = !open),
            );
          }
          // No wider than its words: what stops it stands close behind them.
          return IntrinsicWidth(
            child: EndsInAction(
              mark: stopped ? null : kit.state(RawWorkState.working, size: 18),
              gap: kit.along(16),
              spacing: kit.along(8),
              frame: kit.actionFrame,
              action: stopped
                  ? act(w.tryAgain, () => crew.start(widget.message))
                  : act(w.stopTimer, () => crew.stop(widget.message)),
              child: KitText(
                stopped ? w.stopped : w.atWork,
                style: small(context),
              ),
            ),
          );
        }),
        kit.rows<TeamText>(
          steps,
          keyOf: (s) => s,
          builder: (context, step) => Padding(
            padding: EdgeInsets.symmetric(vertical: kit.down(3)),
            child: StepLine(w.text(step), style: small(context)),
          ),
        ),
      ],
    );
    return kit.thinks(context, line, working: !work.finished && !work.stopped);
  }
}
