import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'faces.dart';
import 'menu_at_pointer.dart';
import 'studio.dart';
import 'talk.dart';
import 'tasks.dart' show taskAt;

/// A small picture, by what it means. Each look draws its own.
enum StudioSign {
  add,
  back,
  close,
  check,
  again,
  more,
  edit,
  delete,
  move,
  complete,
  selectSeveral,
  picked,
  notPicked,
  filters,
  play,
  pause,
  printer,
  tour,
  chat,
  project,
  task,
  entry,
  write,
  talks,
  folder,
  text,
  map,
  picture,
  sheet,

  // The places, and an open task.
  today,
  tasks,
  projects,
  time,
  chats,
  settings,
  open,

  // The two sides of the appearance.
  light,
  dark,
}

/// The sign of a place.
StudioSign signOfPlace(Place place) => switch (place) {
  Place.today => StudioSign.today,
  Place.tasks => StudioSign.tasks,
  Place.projects => StudioSign.projects,
  Place.time => StudioSign.time,
  Place.settings => StudioSign.settings,
  _ => StudioSign.chats,
};

/// Something Search finds: a page to open or a thing to do.
class StudioCommand {
  const StudioCommand(
    this.label,
    this.run, {
    required this.group,
    required this.leading,
    this.keywords = const [],
  });

  final String label, group;
  final Widget leading;
  final List<String> keywords;
  final VoidCallback run;
}

/// What a card holds.
enum StudioCard {
  /// What an agent put under a message.
  message,

  /// What a project is about.
  facts,

  /// A task's words, its facts, its files.
  form,

  /// A file: what it shows, and whose it is.
  file,

  /// An agent at its task, with its question if it has one.
  agent,

  /// An agent, and what to ask it for.
  offer,

  /// The commands on the tasks that are picked.
  picked,
}

/// How much a button weighs.
enum StudioAct { main, plain, quiet, danger }

/// A notice on the screen, in a look with toasts of its own.
class StudioNotice {
  const StudioNotice(this.closed, this.dismiss, {this.id});

  /// Ends when it is gone.
  final Future<void> closed;

  /// Takes it away.
  final VoidCallback dismiss;

  /// The same for a notice that comes in the place of another.
  final Object? id;
}

/// One of the things a menu or a field offers.
class StudioChoice<T> {
  const StudioChoice(
    this.value,
    this.label, {
    this.leading,
    this.chosen = false,
    this.danger = false,
    this.group,
  });

  final T value;
  final String label;
  final Widget? leading;

  /// Whether it is the one in force.
  final bool chosen;
  final bool danger;

  /// Where it begins a group of a menu's choices, what the group is called, for
  /// a look whose menus have headings.
  final String? group;
}

/// The views of a page, and the one that is open.
class StudioViews {
  const StudioViews({
    required this.label,
    required this.names,
    required this.open,
    required this.onChanged,
    this.counts,
    this.badges = const {},
  });

  /// What they are views of.
  final String label;
  final List<String> names;
  final int open;
  final ValueChanged<int> onChanged;

  /// How much is in each. They stand where all of them have room.
  final List<String>? counts;

  /// How much is new in a view, and the same in words.
  final Map<int, (int, String)> badges;
}

/// A part of a bar: a teammate's or a project's minutes.
class StudioShare {
  const StudioShare(this.name, this.minutes, {this.who, this.project});

  final String name;
  final int minutes;

  /// Whose colour it has.
  final String? who, project;
}

/// What a look sets the words of [StudioKit.hoursTable] in.
class HoursTableWords {
  const HoursTableWords({
    required this.head,
    required this.body,
    required this.strong,
    required this.cell,
    this.around = 0,
    this.wraps = false,
    this.even = false,
  });

  /// The columns' names, the cells, and the sums.
  final TextStyle head, body, strong;

  /// The room beside the words of a cell, both sides together.
  final double cell;

  /// The room beside the table that is not its own, such as a card's edges.
  final double around;

  /// Whether a column's name may stand on two lines.
  final bool wraps;

  /// Whether the columns are of one width, that of the people twice as wide.
  final bool even;
}

/// A figure of the report: what it counts, and its [value] or its [minutes].
class StudioFigure {
  const StudioFigure(
    this.label, {
    this.minutes,
    this.value,
    this.change = 0,
    this.beside,
    this.note,
  });

  final String label;
  final int? minutes;
  final String? value;

  /// How many minutes more or fewer than before, and what that is beside.
  final int change;
  final String? beside;

  /// What the value is about.
  final String? note;
}

/// The words of a page, by what they are.
class StudioText {
  const StudioText({
    required this.title,
    required this.name,
    required this.row,
    required this.body,
    required this.reading,
    required this.quiet,
    required this.small,
    required this.heading,
    required this.faint,
    required this.good,
    required this.goodGround,
    required this.bad,
    this.lateForm,
  });

  /// A section's title, and a figure as large.
  final TextStyle title;

  /// A teammate's name, a card's.
  final TextStyle name;

  /// A row: a task, a file, a rule.
  final TextStyle row;

  /// What somebody says.
  final TextStyle body;

  /// A text in a file.
  final TextStyle reading;

  /// What is said beside something.
  final TextStyle quiet;

  /// A time, a count.
  final TextStyle small;

  /// A small heading: how many tasks are picked.
  final TextStyle heading;

  /// What is gone, what is new, the ground under it, and what is late.
  final Color faint, good, goodGround, bad;

  /// The weight and the line of what is late, where a style has no colour that
  /// says it.
  final TextStyle? lateForm;

  /// [style] for what is late, or over what was planned.
  TextStyle late(TextStyle style) => style.copyWith(color: bad).merge(lateForm);
}

/// The [minutes] of a total's parts in whole hours that come to the total's own
/// whole hours: the hours left after rounding down go to the parts that lost
/// most.
List<int> wholeParts(List<int> minutes) {
  final whole = [for (final part in minutes) part ~/ 60];
  final all = (minutes.fold<int>(0, (sum, part) => sum + part) / 60).round();
  final lost = [for (final (i, _) in minutes.indexed) i]
    ..sort((a, b) => (minutes[b] % 60).compareTo(minutes[a] % 60));
  final left = all - whole.fold<int>(0, (sum, part) => sum + part);
  for (final i in lost.take(left)) {
    whole[i]++;
  }
  return [for (final part in whole) part * 60];
}

/// Words on a shared page, a [Text] as the look sets it ([StudioKit.set]).
class KitText extends StatelessWidget {
  /// [data] in the style around it, or in [style].
  const KitText(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
  }) : span = null;

  /// Words in several styles.
  const KitText.rich(
    InlineSpan this.span, {
    super.key,
    this.style,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
  }) : data = null;

  final String? data;
  final InlineSpan? span;
  final TextStyle? style;
  final TextAlign? textAlign;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => context.kit.set(
    span == null
        ? Text(
            data!,
            style: style,
            textAlign: textAlign,
            softWrap: softWrap,
            overflow: overflow,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
          )
        : Text.rich(
            span!,
            style: style,
            textAlign: textAlign,
            softWrap: softWrap,
            overflow: overflow,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
          ),
  );
}

/// What a choice of several is where it isn't asked to show all it has: chips,
/// which show it all the same, a field that opens, or a row of a list's card.
enum StudioSeveral { chips, field, row }

/// What Stint's pages ask of a look, in the words of the app: a page, a card, a
/// row, a section, a question's buttons. The pages say what stands where; a look
/// says how it looks.
///
/// What a look has no better idea for stands here already. What it does have a
/// better idea for, it draws itself: a whole message, a card, a task.
abstract class StudioKit {
  const StudioKit();

  /// Every text the shared pages write, for a look that sets its letters itself.
  Widget set(Text text) => text;

  // Room. A look on a grid rounds what a page asks for.

  /// The room between two things under each other.
  double down(double gap) => gap;

  /// The room between two things that have an edge of their own: cards, fields,
  /// a row and the line under it. A look whose edges keep room themselves gives
  /// none.
  double between(double gap) => down(gap);

  /// The room between two parts of a page, each in a card or a list of its own,
  /// and under a board. A look whose parts share an edge gives none.
  double apart(double gap) => between(gap);

  /// The room between two things side by side.
  double along(double gap) => gap;

  /// The least room between two columns of a small table.
  double get columnGap => 12;

  /// The room between two columns of a wide page.
  double get gutter => 20;

  /// How far words without a card stand in from the edge of the cards round
  /// them.
  double get bare => 4;

  /// How wide the fields beside a task's words are.
  double get fieldsWidth => 340;

  /// Whether [page] gets the button of a new task as its footer in every window,
  /// as it does on a phone, rather than under the task's fields.
  bool get createIsFooter => false;

  // Words and marks.

  StudioText text(BuildContext context);

  /// A longer text, its lines [height] apart.
  TextStyle open(TextStyle style, double height) =>
      style.copyWith(height: height);
  Widget sign(StudioSign sign, {double? size, Color? color});

  /// A sign on a tile of its own, in [who]'s colour or a quiet one.
  Widget signMark(BuildContext context, StudioSign sign, {String? who});

  /// A teammate's picture. An agent's is never taken for a person's.
  Widget face(BuildContext context, String who, {double size = 36});

  /// How much a [face] grows with the text. An agent's sign does in some looks: what
  /// it stands on grows along, as a count's ground does.
  double faceGrowth(BuildContext context) => 1;

  /// [face] where the name stands beside it: a screen reader hears the name once.
  /// A look whose rows read a picture's size overrides it, so that they still can.
  Widget quietFace(BuildContext context, String who, {double size = 36}) =>
      ExcludeSemantics(child: face(context, who, size: size));

  /// The picture of several at once: two of them, one over the other.
  Widget faces(
    BuildContext context,
    List<String> members, {
    double size = 36,
  }) => SizedBox.square(
    dimension: size * faceGrowth(context),
    child: Stack(
      children: [
        Positioned.directional(
          textDirection: Directionality.of(context),
          top: 0,
          end: 0,
          child: face(context, members[1], size: size * .68),
        ),
        Positioned.directional(
          textDirection: Directionality.of(context),
          bottom: 0,
          start: 0,
          child: face(context, members[0], size: size * .68),
        ),
      ],
    ),
  );

  /// How large a face is in a list that stands over one with small
  /// [projectMark]s, as in the report. A look that gives both one width has the
  /// words of the two lists on one line.
  double get faceOverMarks => 36;

  /// A project's sign in its colour.
  Widget projectMark(
    BuildContext context,
    String project, {
    bool small = false,
  });

  /// The colour of a teammate's name in a message; null for the words' own.
  Color? nameColor(BuildContext context, String who);

  /// The [name] of [who] wrote a message, over its words: for a look that marks
  /// what an agent has written.
  Widget wrote(BuildContext context, String who, Widget name) => name;

  /// The colour a teammate has in a bar, as a dot beside the name.
  Widget dot(BuildContext context, String who);

  /// How the bar's [at]th part is known beside its name: for a look that can tell
  /// the parts apart without a colour.
  Widget share(BuildContext context, String who, int at) => dot(context, who);

  /// What goes on: at work, a question, done.
  Widget state(RawWorkState state, {double? size, String? label});

  /// How much is new, and the same in words.
  Widget badge(int count, String label);

  /// A count that rolls when it changes.
  Widget count(BuildContext context, int value);

  // A page.

  /// A page of the app under its head. [back] leads out of a page that stands
  /// over another.
  Widget page(
    BuildContext context, {
    required String title,
    VoidCallback? back,
    List<Widget> acts = const [],

    /// Whether it takes the whole window; otherwise its lines keep to a width
    /// that is easy to read.
    bool whole = false,
    bool scroll = true,
    Widget? footer,
    required Widget body,
  });

  /// The page of a talk: whose it is, its [views], and the one that is open.
  Widget talkPage(
    BuildContext context, {
    required Widget mark,
    required String title,
    required List<String> facts,
    required StudioViews views,
    Widget? act,
    VoidCallback? back,
    required bool scroll,
    required Widget body,
  });

  /// How a page comes in over another.
  Route<void> route(WidgetBuilder builder);

  /// A place's list, which those pages come in over. It stands there by itself, and stays where it is under them.
  Route<void> listRoute(WidgetBuilder builder) => PageRouteBuilder<void>(
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => builder(context),
  );

  /// What a page leaves free at its sides on a phone.
  EdgeInsets margins(BuildContext context);

  /// The views of a page or of a place, [wide] over the whole line.
  Widget views(BuildContext context, StudioViews views, {bool wide = false});

  // What a page is made of.

  /// A card. A [project]'s may have its colour.
  Widget card(
    BuildContext context,
    StudioCard kind,
    Widget child, {
    String? project,
  });

  /// A card under a title.
  Widget section(
    BuildContext context, {
    required String title,
    Widget? trailing,
    required Widget child,
  });

  /// Rows under each other, under a title and beside how many there are.
  Widget list(
    BuildContext context, {
    String? title,
    String? aside,
    required List<Widget> rows,
  });

  /// The head of a part of a project's facts, with an [act] at the end of its
  /// line. The [next] part is set off from the one over it.
  Widget factsHead(
    BuildContext context,
    String title, {
    Widget? act,
    bool next = false,
  }) {
    final name = KitText(title, style: text(context).name);
    return next
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              line(context),
              SizedBox(height: between(16)),
              name,
            ],
          )
        : Row(
            children: [
              Expanded(child: Semantics(header: true, child: name)),
              if (act != null) _ending(context, act),
            ],
          );
  }

  /// A line over lists: what is in them, and a button at its end.
  Widget over(Widget words, Widget act) => Row(
    spacing: along(12),
    children: [
      Expanded(child: words),
      act,
    ],
  );

  /// [child], a list of which several rows can be picked: the [ids] of its rows
  /// from the top, the ones that are [picked], and whether they are being picked.
  /// A look whose lists are drawn over to pick rows begins it with [onPicking]
  /// and tells with [onPicked] which they are now. Each row is a [listedRow].
  /// One that chooses several without that, as a desktop's do, tells [onMarked].
  ///
  /// Where its rows open beside it, [onOpen] opens one, [open] is the one that is,
  /// and a system's arrow keys and letters may go from row to row ([nameOf]).
  Widget pickingList(
    BuildContext context, {
    required List<String> ids,
    required Set<String> picked,
    required bool picking,
    required ValueChanged<bool> onPicking,
    required ValueChanged<Set<String>> onPicked,
    required ValueChanged<Set<String>> onMarked,
    String? open,
    ValueChanged<String>? onOpen,
    required String Function(String id) nameOf,
    required Widget child,
  }) => child;

  /// Whether the rows of a [pickingList] show by themselves that they are picked,
  /// rather than with a sign in the place of their mark.
  bool get rowsShowPicked => false;

  /// The [row] of [id] in a [pickingList], and [row] itself anywhere else.
  Widget listedRow(BuildContext context, String id, Widget row) => row;

  /// The open [task] beside its list, in which [marked] tasks are marked: for a
  /// look that says there how many, in the place of the one.
  Widget besideMarked(
    BuildContext context, {
    required int marked,
    required Widget task,
  }) => task;

  /// A list of what is done, for a look that tells it apart from what is still
  /// to do.
  Widget settled(Widget list) => list;

  /// A row of a list: a task, a chat, a file, a teammate.
  Widget row(
    BuildContext context, {
    Key? key,
    Widget? leading,
    required String title,
    int titleLines = 2,
    String? facts,
    int? factLines,
    Widget? trailing,

    /// A control at its end.
    Widget? act,
    bool selected = false,

    /// Whether what it opens stands over the page rather than being one.
    bool opensHere = false,
    VoidCallback? onPressed,

    /// What a long press does for a screen reader, whose finger can't carry the
    /// row.
    VoidCallback? onHold,
  });

  /// What stands at a row's end when it is more than one thing.
  Widget ends(List<Widget> parts) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: down(4),
    children: parts,
  );

  /// The line between two parts of a card.
  Widget line(BuildContext context);

  /// The line between two rows of a card; null in a look whose rows stand under
  /// each other without one.
  Widget? rule(BuildContext context) => line(context);

  /// Fields that belong together, under each other in a form: from when to when.
  Widget fields(BuildContext context, List<Widget> fields) => Lines(fields);

  /// The parts of one form under each other, [gap] apart. A look whose forms are
  /// lists sets them as rows.
  Widget form(BuildContext context, List<Widget> parts, {double gap = 14}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: between(gap),
        children: parts,
      );

  /// How much of what scrolls to the foot of a page stands under something
  /// there: the home bar, and nothing with a [footer], which stands over that. A
  /// look whose footer floats over the page gives its height too.
  double atFoot(BuildContext context, {required bool footer}) =>
      footer ? 0 : MediaQuery.paddingOf(context).bottom;

  /// What scrolls to the foot of a page under its views, the [child] with [padding]
  /// round it. A look whose page runs on under the keyboard ends it there, so that
  /// a field in it is brought over the keyboard.
  Widget scroller(
    BuildContext context, {
    required EdgeInsets padding,
    required Widget child,
  }) => SingleChildScrollView(padding: padding, child: child);

  /// A [list] that scrolls under something that stays over it: a phone's tasks
  /// under their stages.
  Widget under(BuildContext context, Widget list) => list;

  /// Two parts of a wide page beside each other, their widths as [shares]. The
  /// first is heard, and gone through with Tab, before the second.
  Widget beside(Widget first, Widget second, {(int, int) shares = (1, 1)}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gutter,
        children: [
          Expanded(
            flex: shares.$1,
            child: PagePart(child: first),
          ),
          Expanded(
            flex: shares.$2,
            child: PagePart(child: second),
          ),
        ],
      );

  /// A page with what belongs to it: what a project is about, a task's fields.
  /// [page] lays a page out round one body, [together] sets [body] and [side]
  /// beside each other in it; without a [side] the page is the [body]'s alone. A
  /// look whose pages are sheets may give the [side] a sheet of its own
  /// ([StintPane.side]).
  Widget sided(
    BuildContext context, {
    required Widget Function(Widget body) page,
    required Widget Function(Widget body, Widget side) together,
    required Widget body,
    required Widget? side,
  }) => page(side == null ? body : together(body, side));

  /// Whether what belongs to a page stands beside it. The page has [room] for it
  /// when it [fits]; a look may want more, or none of it on a tablet.
  bool hasRoomBeside(BuildContext context, double room, {required bool fits}) =>
      fits;

  /// Whether what a project is about stays beside its tasks and its files, as it is
  /// beside its talk. Where it has a window of its own, the page would else change
  /// its width from view to view.
  bool get sideStays => false;

  /// Whether a phone has the button for what can be begun beside its bar, on every
  /// page. The head of a page then has none of its own.
  bool get newBesideBar => false;

  /// Whether what a chat is about stands beside its talk where there is room, as
  /// a project's does, rather than in a view of its own.
  bool get chatsHaveSide => false;

  /// What [chooseSeveral] draws where it isn't open.
  StudioSeveral get several => StudioSeveral.field;

  /// One of the questions that wait for Maya, among the others.
  Widget need(
    BuildContext context,
    Widget child, {
    required bool first,
    required bool last,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) line(context),
      Padding(
        padding: EdgeInsets.only(
          top: between(first ? 10 : 16),
          bottom: between(last ? 2 : 16),
        ),
        child: child,
      ),
    ],
  );

  /// How far before the end of a small [signButton] its drawing ends. At the end
  /// of a line the button reaches over the edge by as much, so that the sign
  /// itself ends there with everything else.
  double get signInset => 0;

  Widget _ending(BuildContext context, Widget button) =>
      toEdge(context, signInset, button);

  /// How far the slot of a face that is pressed runs past the face ([press]). At
  /// the foot of a board's card the face itself ends where the words do.
  double get faceInset => 0;

  /// [child] moved to the end by what it keeps free there round what is drawn.
  Widget toEdge(BuildContext context, double by, Widget child) => by == 0
      ? child
      : Transform.translate(
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl ? -by : by,
            0,
          ),
          child: child,
        );

  /// Where what stands under a question begins: after the mark of who asks it
  /// and the room behind that, as the question does.
  double underMark(BuildContext context) => along(36 + markGap);

  /// The room between a mark and its words in a question: as much as the look's
  /// own rows have, so that the words of a page stand on one line.
  double get markGap => 12;

  /// Whether what stands under a question begins at the edge, under the mark of
  /// who asks it, and not under the question. On a phone there is no room to
  /// set it in.
  bool bodyAtEdge(BuildContext context) => context.isPhone;

  /// Whether a plant, its old name and its new one may stand beside each other,
  /// where each word has its room, and not the names under the plant.
  bool namesInColumns(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 900;

  /// [markGap] by the width of the window, for a look whose own rows change.
  double afterMark(BuildContext context) => along(markGap);

  /// What stands in a question that waits: [who] asks it, the [question] itself,
  /// its [facts], the way [open] to its talk, and under them its [body] with the
  /// answers. For a look whose teammates speak in their own way.
  Widget asks(
    BuildContext context, {
    required String who,
    required String question,
    required List<String> facts,
    required Widget open,
    required Widget body,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: afterMark(context),
        children: [
          face(context, who),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: down(1),
              children: [
                KitText(question, style: text(context).name),
                Facts(facts),
              ],
            ),
          ),
          _ending(context, open),
        ],
      ),
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: bodyAtEdge(context) ? 0 : underMark(context),
          top: down(14),
        ),
        child: body,
      ),
    ],
  );

  /// A teammate at work right now, among the others: [who] is at the task
  /// [title], for as long as [time] says.
  Widget atWork(
    BuildContext context, {
    required String who,
    required String title,
    required String facts,
    required Widget time,
    required VoidCallback onPressed,
  }) => row(
    context,
    leading: face(context, who),
    title: title,
    facts: facts,
    // Large type wraps the line rather than lose how far it is.
    factLines: 5,
    trailing: time,
    onPressed: onPressed,
  );

  /// The account in Settings: whose it is by its [name] and its [facts], with the
  /// way to [signOut]. [card] is all of it for a look that sets it on a card of its
  /// own; one whose lists are cards may make a row of it instead.
  Widget account(
    BuildContext context, {
    required String name,
    required List<String> facts,
    required Widget signOut,
    required Widget card,
  }) => card;

  /// Whether two lists stand beside each other, each on half of the page.
  bool halves(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 900 && !largeText(context);

  /// What a file shows, set into its card.
  Widget well(
    BuildContext context,
    Widget child, {
    required EdgeInsets padding,
  });

  /// Names and what they are, to look up.
  Widget terms(
    BuildContext context,
    List<(String name, String value, VoidCallback? onPressed)> terms,
  );

  /// Lines that unfold, one under the other.
  Widget folds(
    BuildContext context,
    List<({String title, String facts, Widget child})> folds,
  );

  /// Where nothing is.
  Widget empty(
    BuildContext context, {
    required String title,
    String? body,
    String? act,
    StudioSign? sign,
    VoidCallback? onAct,
  });

  /// While the studio's work is fetched, and when that failed.
  Widget loading(BuildContext context, String label);
  Widget failed(
    BuildContext context, {
    required String title,
    required String help,
    required VoidCallback onRetry,
  });

  // What a person presses.

  /// A button in words, [wide] over the whole line.
  Widget button(
    BuildContext context,
    String label,
    VoidCallback? onPressed, {
    StudioAct act = StudioAct.plain,
    Widget? sign,
    bool small = false,
    bool wide = false,
  });

  /// How far what belongs to the word of a quiet button reaches past its letters
  /// on each side. A row it ends ends there.
  double get actionFrame => 0;

  /// A button with a sign for its words. [badge] counts what it stands for.
  Widget signButton(
    BuildContext context,
    StudioSign sign,
    String label,
    VoidCallback? onPressed, {

    /// What stands beside it under a pointer, where that is not [label].
    String? hint,
    bool small = false,
    (int, String)? badge,
  });

  /// The dots on a page's bar, whose menu [choices] are; [onChosen] hears the one
  /// that is taken.
  Widget moreButton<T>(
    BuildContext context,
    String label, {
    required List<StudioChoice<T>> choices,
    required ValueChanged<T> onChosen,
  }) => Builder(
    builder: (anchor) => signButton(context, StudioSign.more, label, () async {
      final chosen = await menu<T>(anchor, label: label, choices: choices);
      if (chosen != null) onChosen(chosen);
    }),
  );

  /// The key of a row's menu, which [open] opens at it: its dots alone, and the
  /// look's own button under a pointer, with the keyboard's focus and while the
  /// menu is open.
  Widget rowMenu(
    BuildContext context,
    String label, {
    required Future<void> Function(BuildContext anchor) open,
  }) => StintRowMenu(
    open: open,
    builder: (context, isOpen, open) => StintRowDots(
      open: isOpen,
      dots: sign(StudioSign.more, size: 18, color: text(context).row.color),
      child: signButton(context, StudioSign.more, label, open),
    ),
  );

  /// Small buttons beside each other, as many to a line as there is room for.
  Widget run(List<Widget> buttons) =>
      Wrap(spacing: along(8), runSpacing: down(8), children: buttons);

  /// The answers to a question, the first the one an agent would give.
  Widget answers(BuildContext context, List<(String, VoidCallback)> answers) =>
      run([
        for (final (i, (label, answer)) in answers.indexed)
          button(
            context,
            label,
            answer,
            act: i == 0 ? StudioAct.main : StudioAct.plain,
            small: true,
          ),
      ]);

  /// The two ways out of a form.
  Widget ways(
    BuildContext context, {
    required (String, VoidCallback) other,
    required (String, VoidCallback) main,
  });

  /// Whether the [ways] out of a form stand in the head of its sheet, in sight
  /// whatever scrolls under it.
  bool get waysInHead => false;

  /// The [ways] out of a form, which is [ready] once it has what it can't do
  /// without. Pressed before, its button says what is missing, unless a look
  /// lets it sleep until then.
  Widget until(Widget ways, {required bool ready}) => ways;

  /// A quiet line that unfolds what is under it.
  Widget unfolds(
    BuildContext context,
    String label, {
    required bool open,
    required VoidCallback onPressed,
  });

  /// [child] itself, to be pressed: a teammate's picture on a task.
  Widget press(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    required Widget child,
  });

  /// A value that opens a small menu.
  Widget pick<T>(
    BuildContext context, {
    required String label,
    required T value,
    required List<(T, String)> options,
    required ValueChanged<T> onChanged,
  });

  /// One of a few, all in sight, [wide] over the whole line. Where [clears],
  /// none may be chosen.
  Widget choice<T extends Object>(
    BuildContext context, {
    required String label,
    required T? value,
    required List<(T, String)> options,
    bool wide = false,
    bool clears = false,
    required ValueChanged<T?> onChanged,
  });
  Widget toggle(
    BuildContext context, {
    required String label,
    String? note,
    required bool value,
    required ValueChanged<bool> onChanged,
  });
  Widget slider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    required String Function(double value) say,
    required ValueChanged<double> onChanged,
  });

  /// A small thing that is on or off, or that can be taken away.
  Widget chip(
    BuildContext context,
    String label, {
    bool? on,
    VoidCallback? onPressed,
    (String, VoidCallback)? remove,
  });

  // What a person fills in.

  /// Words: a line, or [lines] of them and at most [most]. [wraps] is a line
  /// that may be long.
  Widget write(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,

    /// What a number counts.
    String? unit,
    TextEditingController? controller,
    String? value,
    int lines = 1,
    int? most,
    bool wraps = false,
    bool autofocus = false,
    required ValueChanged<String> onChanged,
  });

  /// One of several. With [open] they all stand on the page; where one can
  /// [type], a long list narrows down.
  Widget choose<T extends Object>(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    required T? value,
    required List<(T, String)> options,
    bool open = false,
    bool type = false,
    required ValueChanged<T> onChanged,
  });

  /// Several of them.
  Widget chooseSeveral<T extends Object>(
    BuildContext context, {
    required String label,
    String? hint,
    String? error,
    required List<T> values,
    required List<(T, String)> options,
    bool open = false,
    required ValueChanged<List<T>> onChanged,
  });
  Widget date(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  });
  Widget dates(
    BuildContext context, {
    required String label,
    required RawDateRange value,
    required DateTime first,
    required DateTime last,
    required ValueChanged<RawDateRange> onChanged,
  });

  /// A time of day in minutes, as a row that opens the look's clock.
  Widget time(
    BuildContext context, {
    required String label,
    required int minute,
    required ValueChanged<int> onChanged,
  });

  /// [child] under a label, as a field stands. Several [parts] are heard one by
  /// one.
  Widget labelled(
    BuildContext context,
    String label,
    Widget child, {
    bool parts = false,
  });

  /// What narrows a page's tasks down, over them: its search, its filters and
  /// the ones that are on.
  Widget controls(BuildContext context, Widget child) => child;

  Widget search(
    BuildContext context, {
    required String label,
    required String hint,
    required String clear,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  });

  /// A button at the end of a page, and the panel it opens under itself, which ends
  /// where the button does.
  Widget panel(
    BuildContext context, {
    required String label,
    required String button,
    required StudioSign sign,
    required WidgetBuilder builder,
  });

  /// The same out of a key that is a [sign] alone, where the window has no room for
  /// words, with a [badge] as [signButton] has it; null: a sheet comes instead.
  Widget? signPanel(
    BuildContext context,
    StudioSign sign,
    String label, {
    (int, String)? badge,
    required WidgetBuilder builder,
  }) => null;

  // A talk.

  /// How wide a talk's column is.
  double get talkWidth => 800;

  /// Whether the bar of a chat runs over the whole page. A chat with nothing
  /// beside its talk is one column, as wide as the talk, from the name of the chat
  /// to the field. A page whose bar runs on keeps its room, and holds the bar's
  /// words and the talk to [PageColumn.widthOf] itself.
  bool get talkBarRunsOn => false;

  /// Whether a project's tasks have the key for a new one in the bar of its page, and no
  /// line of their own over them.
  bool get newTaskInBar => false;

  /// The groups of the filters as the look lays them out where there is room for two
  /// columns, the board's without [status] and [sort]. Null leaves them to [FilterFields].
  Widget? filterGroups(
    BuildContext context, {
    Widget? status,
    Widget? sort,
    required Widget project,
    required Widget assignee,
    required Widget labels,
  }) => null;

  /// The [talk] over its [field]. [beside] something it stops short at its end.
  Widget talkFrame(
    BuildContext context, {
    required bool beside,
    required Widget talk,
    required Widget field,
  });

  /// What the talk leaves free round it inside [talkFrame].
  EdgeInsets talkPadding(BuildContext context, {required bool beside});

  /// A [form] that scrolls over the [field] of a talk that begins.
  Widget formOverField(
    BuildContext context, {
    required Widget form,
    required Widget field,
  });

  /// The talk, which follows its end, and the way to it when it is out of sight.
  Widget follow(
    BuildContext context, {
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  });

  /// The field of a talk, with the lists its [triggers] open.
  Widget field(
    BuildContext context, {
    required TextEditingController controller,
    FocusNode? focusNode,
    required String hint,
    List<RawMentionTrigger> triggers = const [],
    required ValueChanged<String> onSend,
    VoidCallback? onVoice,
  });

  /// The field's place while a message is spoken: how loud it is, how long, and
  /// the two ways out.
  Widget speaking(
    BuildContext context, {
    required double level,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  });

  /// A spoken message, to be played.
  Widget voice(
    BuildContext context, {
    required List<double> levels,
    required Duration position,
    required Duration length,
    required bool playing,
    required VoidCallback onPlay,
    required ValueChanged<Duration> onSeek,
  });

  /// What was written about a task, where it stands alone on its page under the
  /// page's views and is no part of a section. A look whose pages keep no margin
  /// gives it one.
  Widget threadAlone(BuildContext context, Widget thread) => thread;

  /// A message in its bubble: the reader's own in a talk, and a comment.
  Widget bubble(
    BuildContext context,
    String text, {
    required bool own,
    required RawChatRunPosition position,
    String? sender,
    DateTime? time,
    RawChatStatus? status,
  });

  /// An agent's words as they come.
  Widget arriving(
    InlineSpan span, {
    required bool isNew,
    required TextStyle style,
  });

  /// The [words] of a message, for a look whose teammates speak in balloons. It
  /// [follows] one of the same teammate, whose picture stands over both.
  Widget says(
    BuildContext context,
    Message message,
    Widget words, {
    required bool follows,
  }) => words;

  /// What an agent does for its answer: the [line] that says so and its steps.
  /// While it is [working] nothing is said yet.
  Widget thinks(BuildContext context, Widget line, {required bool working}) =>
      line;

  /// Comes in softly when it [isNew].
  Widget appear({required bool isNew, required Widget child});

  /// A message of a talk, for a look that sets it another way.
  Widget message(BuildContext context, MessageLine line) => line;

  // What a card shows.

  /// A change to a text, line by line.
  Widget change(BuildContext context, List<RawCodeLine> lines);

  /// The [minutes] of a total's parts as a page lists them, in whole hours each
  /// that come to the total's own.
  List<int> partsOf(List<int> minutes) => wholeParts(minutes);

  /// Whose minutes went into something, in one bar, and what is [left] of it.
  /// The [label] is heard: over the bar the page says it in its own words.
  Widget hours(
    BuildContext context, {
    required String label,
    required String Function(int minutes) say,
    required List<StudioShare> shares,
    (int, String)? left,

    /// Whether each part is named under it.
    bool legend = false,
  });

  /// The report's figures, side by side.
  Widget figures(BuildContext context, List<StudioFigure> figures);

  /// What [hoursTable] is set in. The report measures the table by it: where a
  /// figure would break or lie out of sight, it is the list a phone has.
  HoursTableWords hoursTableWords(BuildContext context) {
    final row = text(context).row;
    return HoursTableWords(
      head: row,
      body: row,
      strong: row.copyWith(fontWeight: FontWeight.w700),
      cell: 32,
      around: 40,
      wraps: true,
      even: true,
    );
  }

  /// A line for each teammate, a column for each of the [projects] with the
  /// minutes on it, and what all of it comes to at the end and at the foot.
  Widget hoursTable(
    BuildContext context, {
    required String label,
    required List<String> projects,
    required List<(String who, List<int> minutes)> rows,
  });

  /// The minutes of a few days, [today]'s the strongest.
  Widget days(
    BuildContext context, {
    required String label,
    required List<String> names,
    required List<int> minutes,
    required int today,
  });

  /// How far a project is: [now] of its steps, by their [names].
  Widget steps(
    BuildContext context, {
    required List<String> names,
    required int now,
  });

  /// One of [pictures], small; a press opens them all.
  Widget picture(BuildContext context, List<RawViewerImage> pictures, int i);

  /// A step that can't be taken back: slid, not pressed.
  Widget slide(
    BuildContext context, {
    required String label,
    required String working,
    required String done,
    required StudioSign sign,
    required Future<void> Function() onConfirm,
  });

  // Files.

  /// The place to add files, [over] while some are held over it.
  Widget upload(
    BuildContext context, {
    required String label,
    required String hint,
    required bool takesDrops,
    required bool over,
    required VoidCallback onPressed,
  });

  /// A file's picture, or its kind; on its way, how far it has got.
  Widget fileMark(BuildContext context, Attachment file);

  // Tasks.

  /// The tasks by their stage.
  Widget board(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    required Widget Function(Task task) card,
  });

  /// [board] with a menu of [choices] for the card under the pointer
  /// ([MenuAtPointer]).
  Widget boardWithMenus(
    BuildContext context, {
    required String label,
    required List<RawBoardColumn<Task>> columns,
    required bool Function(RawBoardMove<Task> move) canMove,
    required ValueChanged<RawBoardMove<Task>> onMove,
    required ValueChanged<Task> onOpen,
    required List<StudioChoice<VoidCallback>> Function(Task task) choices,
    required Widget Function(Task task) card,
  }) => MenuAtPointer(
    open: (anchor, at) {
      if (taskAt(context, at) case final task?) {
        offer(
          anchor,
          label: context.words.text(task.title),
          choices: choices(task),
        );
      }
    },
    child: board(
      context,
      label: label,
      columns: columns,
      canMove: canMove,
      onMove: onMove,
      onOpen: onOpen,
      card: card,
    ),
  );

  /// A task under the finger that carries it.
  Widget lifted(BuildContext context, Widget child);

  /// [child] with a menu of [choices] that opens as it is held; as the finger
  /// goes on, the menu closes and [child] goes along, to a place that takes
  /// [data]. Null where a hold carries it off at once, and its menu opens when
  /// it is let go on the spot.
  ///
  /// While it is [still], as rows are being picked, its menu opens and it stays
  /// where it is, and what [child] shows can go on from what it was.
  Widget? held<T extends Object>(
    BuildContext context, {
    required T data,
    required String label,
    bool still = false,
    required List<StudioChoice<VoidCallback>> choices,
    required VoidCallback onLifted,
    required VoidCallback onLetGo,
    required Widget child,
  }) => null;

  /// [child], a row of a list, with a menu of [choices] at the pointer
  /// ([MenuAtPointer]), which opens as a finger holds the row, too.
  Widget heldInList(
    BuildContext context, {
    required String label,
    required List<StudioChoice<VoidCallback>> choices,
    required Widget child,
  }) => MenuAtPointer(
    open: choices.isEmpty
        ? null
        : (anchor, _) => offer(anchor, label: label, choices: choices),
    held: true,
    child: child,
  );

  /// Whether a menu shows what a group of its choices is called
  /// ([StudioChoice.group]).
  bool get menusHaveHeadings => false;

  /// A stage as the place to let go of a task, which is [over] it. A [shut] one
  /// takes nothing.
  Widget dropPlace(
    BuildContext context,
    String label, {
    required bool over,
    required bool shut,
  });

  /// [child], a row that a swipe takes away.
  Widget swipe(
    BuildContext context, {
    Key? key,
    required String label,
    required VoidCallback onDelete,
    required Widget child,
  }) => KeyedSubtree(key: key, child: child);

  // What moves.

  Widget swap<T>(T value, RawSwapBuilder<T> builder);
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
  });

  // What opens.

  /// Says what was done, with a way back ([StudioHost.say]). It gives back the
  /// look's [RawToastController] or a [StudioNotice].
  Object? notice(
    BuildContext context,
    String text, {
    (String, VoidCallback)? act,
  });

  /// A menu at [anchor].
  Future<T?> menu<T>(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<T>> choices,
  });

  /// Opens a [menu] at [anchor] and does what is chosen.
  Future<void> offer(
    BuildContext anchor, {
    required String label,
    required List<StudioChoice<VoidCallback>> choices,
  }) async {
    final host = anchor.host;
    final chosen = await menu(anchor, label: label, choices: choices);
    if (host.mounted) chosen?.call();
  }

  /// A sheet under [title]; [builder]'s parts stand under each other.
  Future<T?> sheet<T>(
    BuildContext context, {
    required String title,
    required List<Widget> Function(BuildContext context) builder,
  });

  /// A question the app itself asks. Null is no answer.
  Future<T?> ask<T>(
    BuildContext context, {
    required String title,
    String? message,
    required List<(T?, String, StudioAct)> answers,
  });
  void showPictures(
    BuildContext context,
    List<RawViewerImage> pictures,
    int first,
  );

  /// A project's [files] in their folders, the [chosen] one marked.
  Widget files(
    BuildContext context,
    List<ProjectFile> files, {
    required ProjectFile chosen,
    required ValueChanged<ProjectFile> onChosen,
  });

  /// A task's files, one at a time.
  void showFiles(
    BuildContext context,
    List<Attachment> files,
    int first, {
    required ValueChanged<Attachment> onRemove,
  });
}
