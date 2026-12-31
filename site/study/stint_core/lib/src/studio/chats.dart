import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'came_back.dart';
import 'edges.dart';
import 'faces.dart';
import 'kit.dart';
import 'places.dart';
import 'settings.dart';
import 'studio.dart';
import 'talk.dart';

/// The talks that belong to no project: with an agent, a teammate or a few.
Widget chatsPlace(StudioHost host) => PlaceThatOpens(
  key: const ValueKey(Place.chats),
  host: host,
  opened: () => host.c.openedChat,
  close: () => host.c.openChat(null),
  // Beside the look's own list, which has the chats, the place starts a new
  // one.
  list: () => host.beside ? const NewChat() : const ChatList(),
  page: (id, back) => switch (host.crew.chatOf(id)) {
    final talk? => ChatPage(talk, onBack: back),
    null => NewChat(onBack: back),
  },
);

class ChatList extends StatelessWidget {
  const ChatList({super.key});

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final host = context.host;
    final chats = [
      for (final talk in crew.chats)
        if (talk.messages.isNotEmpty) talk,
    ];
    return kit.page(
      context,
      title: w.nameOf(Place.chats),
      acts: [
        // What begins something new stands last, as on every page.
        ?host.searchAct,
        if (!(context.isPhone && kit.newBesideBar))
          kit.signButton(context, StudioSign.write, w.newChat, host.newChat),
      ],
      body: chats.isEmpty
          ? kit.empty(
              context,
              title: w.noChats,
              body: w.noChatsHelp,
              act: w.newChat,
              sign: StudioSign.write,
              onAct: host.newChat,
            )
          : kit.list(
              context,
              rows: [
                for (final talk in chats)
                  kit.swipe(
                    context,
                    key: ObjectKey(talk),
                    label: w.delete,
                    onDelete: () => host.deleteChat(talk),
                    child: _ChatRow(talk),
                  ),
              ],
            ),
    );
  }
}

/// A chat in the list: with whom, what was said last, and when.
class _ChatRow extends StatelessWidget {
  const _ChatRow(this.talk);

  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    final last = talk.last;
    final said = switch (last) {
      null => '',
      Message(who: 'maya', :final text) => w.said(w.you, w.text(text)),
      Message(:final who, :final text) when talk.members.length > 1 => w.said(
        crew.shortName(who),
        w.text(text),
      ),
      Message(:final text) => w.text(text),
    };
    return CameBack(
      talk.id,
      child: kit.heldInList(
        context,
        label: crew.titleOf(talk),
        choices: _talkChoices(context.host, talk),
        child: kit.row(
          context,
          leading: TalkFace(talk),
          title: crew.titleOf(talk),
          titleLines: 1,
          facts: said.replaceAll('\n', ' '),
          factLines: 1,
          trailing: kit.ends([
            if (last != null)
              KitText(crew.stamp(last.at), style: kit.text(context).small),
            if (talk.unread > 0)
              kit.badge(talk.unread, w.unreadCount(talk.unread))
            else if (talk.only case final who? when agentOf(who) != null)
              if (crew.stateOf(who) case final state
                  when state != RawWorkState.waiting)
                kit.state(state, size: 16, label: w.agentState(state)),
          ]),
          onPressed: () => crew.c.openChat(talk.id),
        ),
      ),
    );
  }
}

/// What can be done to a chat, on its page and in the list.
List<StudioChoice<VoidCallback>> _talkChoices(StudioHost host, Talk talk) {
  final kit = host.kit, w = host.w, crew = host.crew;
  final agent = talk.only == null ? null : agentOf(talk.only!);
  return [
    if (agent != null)
      StudioChoice(
        () => crew.pause(agent.id),
        crew.isPaused(agent.id)
            ? w.letWork(agent.name)
            : w.pauseAgent(agent.name),
        leading: kit.sign(
          crew.isPaused(agent.id) ? StudioSign.play : StudioSign.pause,
        ),
      ),
    StudioChoice(
      () => host.deleteChat(talk),
      w.deleteChat,
      leading: kit.sign(StudioSign.delete),
      danger: true,
    ),
  ];
}

/// A chat, and whom it is with.
class ChatPage extends StatefulWidget {
  const ChatPage(this.talk, {super.key, this.onBack});

  final Talk talk;
  final VoidCallback? onBack;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  bool about = false;

  @override
  void initState() {
    super.initState();
    final host = context.host;
    about = host.about != null && host.about == widget.talk.only;
    host.about = null;
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final talk = widget.talk, only = talk.only;
    final agent = only == null ? null : agentOf(only);
    final aboutIt = agent != null ? _AgentAbout(agent) : _PeopleAbout(talk);
    Widget page(Widget body, {bool beside = false}) => PageEdges(
      child: TalkRoom(
        alone: !beside,
        child: kit.talkPage(
          context,
          mark: TalkFace(talk, size: 40),
          title: crew.titleOf(talk),
          facts: [
            if (only != null)
              c.roleOf(only)
            else
              w.peopleCount(talk.members.length + 1),
            if (agent != null) w.agentState(crew.stateOf(agent.id)),
          ],
          back: widget.onBack,
          views: StudioViews(
            label: crew.titleOf(talk),
            names: [w.chat, if (!beside) w.aboutIt],
            open: about && !beside ? 1 : 0,
            onChanged: (i) => setState(() => about = i == 1),
          ),
          act: kit.moreButton(
            context,
            w.more,
            choices: _talkChoices(context.host, talk),
            onChosen: (act) {
              if (mounted) act();
            },
          ),
          scroll: about && !beside,
          body: body,
        ),
      ),
    );
    final view = TalkView(talk, key: ObjectKey(talk));
    if (!kit.chatsHaveSide) return page(about ? aboutIt : view);
    return LayoutBuilder(
      builder: (context, box) {
        final beside = kit.hasRoomBeside(
          context,
          box.maxWidth,
          fits: box.maxWidth >= 920 && !largeText(context),
        );
        return kit.sided(
          context,
          page: (body) => page(body, beside: beside),
          together: (talk, about) => kit.beside(talk, about),
          body: about && !beside ? aboutIt : view,
          side: beside ? aboutIt : null,
        );
      },
    );
  }
}

/// An agent as a teammate: what it may do by itself, when it starts on its own,
/// its week and what it did.
class _AgentAbout extends StatelessWidget {
  const _AgentAbout(this.agent);

  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, w = context.words;
    return TwoColumns(
      [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: kit.along(kit.bare)),
          child: KitText(w.text(agent.about), style: text.body),
        ),
        kit.section(
          context,
          title: w.mayDo(agent.name),
          child: PickColumn(
            names: [for (final r in Rule.values) w.rule(r)],
            child: Lines([
              for (final (i, (what, rule)) in crew.rules[agent.id]!.indexed)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: kit.down(8)),
                  child: NameAndControl(
                    w.text(what),
                    kit.pick<Rule>(
                      context,
                      label: w.text(what),
                      value: rule,
                      options: [for (final r in Rule.values) (r, w.rule(r))],
                      onChanged: (rule) => crew.setRule(agent.id, i, rule),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        kit.section(
          context,
          title: w.startsByItself,
          child: Lines([
            for (final (i, routine) in crew.routines[agent.id]!.indexed)
              kit.toggle(
                context,
                label: w.text(routine.name),
                note: w.text(routine.when),
                value: routine.on,
                onChanged: (on) => crew.setRoutine(agent.id, i, on: on),
              ),
          ]),
        ),
      ],
      [
        WeekOf(agent.id),
        kit.section(
          context,
          title: w.doneLately,
          child: kit.folds(context, [
            for (final past in crew.pastOf(agent.id))
              (
                title: w.text(past.title),
                facts: [
                  if (past.project case final id?) crew.c.projectName(id),
                  w.text(past.when),
                ].join(w.dot),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: kit.down(6),
                  children: [
                    for (final step in past.steps)
                      StepLine(w.text(step), style: text.quiet),
                  ],
                ),
              ),
          ]),
        ),
      ],
    );
  }
}

/// A teammate's week in one bar, each project a part of it.
class WeekOf extends StatelessWidget {
  const WeekOf(this.who, {super.key});

  final String who;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    return kit.section(
      context,
      title: w.thisWeek,
      trailing: KitText(
        w.duration(crew.weekOf(who)),
        style: kit.text(context).body,
      ),
      child: Padding(
        padding: EdgeInsets.only(top: kit.down(6)),
        child: kit.hours(
          context,
          label: '${c.personName(who)}, ${w.hoursThisWeek}',
          say: w.duration,
          legend: true,
          shares: [
            for (final (id, minutes) in crew.byProject(who))
              StudioShare(c.projectName(id), minutes, project: id),
          ],
        ),
      ),
    );
  }
}

/// The people of a chat: what they do, what they are on and their week.
class _PeopleAbout extends StatelessWidget {
  const _PeopleAbout(this.talk);

  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    if (talk.only case final only?) {
      final task = c.currentTask(only);
      return TwoColumns(
        [
          kit.section(
            context,
            title: c.personName(only),
            child: kit.terms(context, [
              (w.work, c.roleOf(only), null),
              (
                w.now,
                task == null ? w.noTimerRunning : w.text(task.title),
                task == null ? null : () => context.host.open(task),
              ),
              (
                w.openTasks,
                w.number(c.openTasks.where((t) => t.assignee == only).length),
                null,
              ),
            ]),
          ),
        ],
        [WeekOf(only)],
      );
    }
    return Measured(
      child: kit.list(
        context,
        title: w.inThisChat,
        rows: [
          for (final id in talk.members)
            kit.row(
              context,
              leading: kit.quietFace(context, id),
              title: c.personName(id),
              facts: c.roleOf(id),
              onPressed: () => context.host.message(id),
            ),
        ],
      ),
    );
  }
}

/// A new chat: whom it is for, what the agents are good at, and the first
/// message.
class NewChat extends StatefulWidget {
  const NewChat({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<NewChat> createState() => _NewChatState();
}

class _NewChatState extends State<NewChat> {
  RawMentionsController get field => context.host.wordsFor('new');
  final focus = FocusNode();
  List<String> to = [];
  bool missing = false;

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    // A name in the text says whom it is for, too. A look may have emptied the
    // field by now.
    final low = text.toLowerCase(), crew = context.host.crew;
    final named = [
      for (final id in everybodyElse)
        if (low.contains('@${crew.shortName(id)}'.toLowerCase())) id,
    ];
    final members = to.isEmpty ? named : to;
    if (members.isEmpty) {
      setState(() => missing = true);
      // Nothing is lost: the look empties the field, before or after this.
      scheduleMicrotask(() {
        if (!mounted || field.text.isNotEmpty) return;
        field.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      });
      return;
    }
    // The chat takes this page's place, and its field with it.
    final host = context.host, writing = focus.hasFocus;
    field.clear();
    final talk = crew.chatWith(members, text: text);
    if (writing) host.writesOn = talk.id;
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    return TalkRoom(
      child: kit.page(
        context,
        title: w.newChat,
        back: widget.onBack,
        whole: true,
        scroll: false,
        body: kit.formOverField(
          context,
          // Tab goes through it before the field: what the field covers would
          // come after it.
          form: StintGroup(
            child: TalkColumn(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: kit.between(20),
                children: [
                  kit.chooseSeveral<String>(
                    context,
                    label: w.to,
                    hint: w.toHint,
                    error: missing ? w.toMissing : null,
                    values: to,
                    options: [
                      for (final id in everybodyElse) (id, c.personName(id)),
                    ],
                    onChanged: (ids) => setState(() {
                      to = ids;
                      missing = false;
                    }),
                  ),
                  if (to.isEmpty)
                    for (final agent in agents) _AgentOffer(agent),
                  const SizedBox.shrink(),
                ],
              ),
            ),
          ),
          field: TalkColumn(
            child: Writing(
              controller: field,
              focusNode: focus,
              hint: to.isEmpty
                  ? w.writeAMessage
                  : w.messageTo(to.map(crew.shortName).join(w.listSeparator)),
              onSend: _send,
            ),
          ),
        ),
      ),
    );
  }
}

/// An agent, and three things to ask it for: a press starts the chat.
class _AgentOffer extends StatelessWidget {
  const _AgentOffer(this.agent);

  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context), w = context.words;
    return kit.card(
      context,
      StudioCard.offer,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kit.along(14),
        children: [
          kit.quietFace(context, agent.id, size: 40),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KitText(agent.name, style: text.name),
                KitText(w.text(agent.about), style: text.quiet),
                SizedBox(height: kit.down(12)),
                kit.run([
                  for (final thing in agent.good)
                    kit.button(
                      context,
                      w.text(thing.$2),
                      () => context.host.crew.askFor(agent, thing),
                      small: true,
                    ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The team, people and agents alike: what they do, what they are on now and
/// their week. A press opens the talk with them.
class TeamList extends StatelessWidget {
  const TeamList({super.key});

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final host = context.host;
    Widget list(String title, List<Widget> rows) =>
        kit.list(context, title: title, rows: rows);
    Widget row(
      String who, {
      required String now,
      Widget? trailing,
      VoidCallback? onPressed,
    }) => kit.row(
      context,
      leading: kit.quietFace(context, who),
      title: c.personName(who),
      facts: [
        w.metaLine([c.roleOf(who), w.weekHours(crew.weekOf(who))]),
        now,
      ].join('\n'),
      // Two, and each may need a second on a small phone in wide letters.
      factLines: 5,
      trailing: trailing,
      onPressed: onPressed,
    );
    final people = list(w.people, [
      for (final person in team)
        row(
          person.id,
          now: switch (c.currentTask(person.id)) {
            final task? => w.nowOn(w.text(task.title)),
            null => w.noTimerRunning,
          },
          onPressed: person.id == 'maya' ? null : () => host.message(person.id),
        ),
    ]);
    final helpers = list(w.agentsTitle, [
      for (final agent in agents)
        row(
          agent.id,
          now: switch (crew.atWork
              .where((run) => run.who == agent.id)
              .firstOrNull) {
            final run? => w.nowOn(
              w.text(c.data.tasks.firstWhere((t) => t.id == run.task).title),
            ),
            null => w.agentState(crew.stateOf(agent.id)),
          },
          trailing: crew.stateOf(agent.id) == RawWorkState.waiting
              ? null
              : kit.state(crew.stateOf(agent.id)),
          onPressed: () => host.message(agent.id),
        ),
    ]);
    if (!kit.halves(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.apart(24),
        children: [people, helpers],
      );
    }
    return kit.beside(people, helpers);
  }
}
