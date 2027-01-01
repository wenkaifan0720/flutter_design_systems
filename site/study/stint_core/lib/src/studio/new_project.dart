import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'faces.dart';
import 'places.dart' show UpAndDown;
import 'studio.dart';

/// How many signs a look has for new projects.
const projectSigns = 8;

/// The form of a project. It comes back with the project's id.
class ProjectForm extends StatefulWidget {
  const ProjectForm(this.crew, {super.key, this.project});
  final StintCrew crew;

  /// The project to change; null for a new one.
  final String? project;

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  StintController get c => widget.crew.c;

  bool get isNew => widget.project == null;
  late final ProjectPlan? old = isNew ? null : c.planOf(widget.project!);

  String name = '', newClient = '';
  late String brief = old == null ? '' : c.briefOf(old!.project);
  late final briefText = TextEditingController(text: brief);
  String? client;
  bool otherClient = false, plan = true, sent = false;
  late RawDateRange dates = RawDateRange(
    old?.start ?? DateTime(2026, 11, 23),
    old?.end ?? DateTime(2026, 12, 18),
  );
  late final budgetText = TextEditingController(
    text: old == null ? '' : c.words.number(old!.budget ~/ 60),
  );
  int? get hours {
    final hours = c.words.parseMinutes(budgetText.text.trim());
    return hours == null || hours < 1 || hours > 9999 ? null : hours;
  }

  /// A new project takes the next sign nobody has yet.
  late final sign = (c.projects.length - projects.length) % projectSigns;
  late List<String> members = old == null
      ? ['maya']
      : [...old!.members, ...widget.crew.agentsOn(old!.project)];

  @override
  void dispose() {
    briefText.dispose();
    budgetText.dispose();
    super.dispose();
  }

  /// The hues the studio's own projects leave free, one for each new one.
  late final hue = 3 + (c.projects.length - projects.length) % 5;

  String? get _nameError =>
      name.trim().isEmpty ? c.words.projectNameMissing : null;
  String? get _budgetError => hours == null ? c.words.budgetError : null;
  String? get _clientError => otherClient
      ? (newClient.trim().isEmpty ? c.words.newClientMissing : null)
      : (client == null ? c.words.clientMissing : null);

  void _save() {
    if (_budgetError != null) {
      setState(() => sent = true);
      return;
    }
    final old = this.old!;
    c.setPlan(
      old.copyWith(
        start: dates.start,
        end: dates.end ?? dates.start,
        budget: hours! * 60,
        // Untouched, it keeps its four languages.
        brief: brief == c.briefOf(old.project)
            ? null
            : TranslatedText.asEntered(brief.trim()),
      ),
    );
    widget.crew.setMembers(old.project, members);
    Navigator.pop(context, old.project);
  }

  void _create() {
    if (_nameError != null || _clientError != null || _budgetError != null) {
      setState(() => sent = true);
      return;
    }
    final id = widget.crew.addProject(
      name: name,
      client: otherClient ? null : client,
      newClient: newClient,
      start: dates.start,
      end: dates.end ?? dates.start,
      budget: hours! * 60,
      members: members,
      brief: brief,
      sign: sign,
      hue: hue,
      plan: plan,
    );
    Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, w = c.words, crew = widget.crew;
    const other = 'other';
    final fields = [
      if (isNew) ...[
        kit.write(
          context,
          label: w.name,
          hint: w.projectNameHint,
          autofocus: true,
          error: sent ? _nameError : null,
          onChanged: (v) => setState(() => name = v),
        ),
        kit.choose<String>(
          context,
          label: w.client,
          hint: w.choose,
          value: otherClient ? other : client,
          error: sent && !otherClient ? _clientError : null,
          options: [
            for (final own in c.clients) (own.id, c.clientName(own.id)),
            (other, w.newClient),
          ],
          onChanged: (v) => setState(() {
            otherClient = v == other;
            client = otherClient ? null : v;
          }),
        ),
        if (otherClient)
          kit.write(
            context,
            label: w.newClientName,
            error: sent ? _clientError : null,
            onChanged: (v) => setState(() => newClient = v),
          ),
      ],
      kit.dates(
        context,
        label: w.dates,
        value: dates,
        first: isNew ? DateTime(2026, 11) : DateTime(2026),
        last: DateTime(2027, 12, 31),
        onChanged: (v) => setState(() => dates = v),
      ),
      kit.write(
        context,
        label: w.budget,
        controller: budgetText,
        unit: w.hoursUnit,
        error: sent ? _budgetError : null,
        onChanged: (_) => setState(() {}),
      ),
      kit.chooseSeveral<String>(
        context,
        label: w.whoIsOnIt,
        hint: w.whoIsOnItHint,
        values: members,
        options: [for (final id in everybody) (id, c.personName(id))],
        onChanged: (v) => setState(() => members = v),
      ),
      kit.write(
        context,
        label: w.brief,
        controller: briefText,
        hint: w.briefHint,
        lines: 2,
        most: 5,
        onChanged: (v) => brief = v,
      ),
      if (isNew)
        kit.toggle(
          context,
          label: w.letDraft(crew.shortName('pin')),
          note: w.letDraftHelp,
          value: plan,
          onChanged: (v) => setState(() => plan = v),
        ),
    ];
    final ways = kit.until(
      kit.ways(
        context,
        other: (w.cancel, () => Navigator.pop(context)),
        main: isNew ? (w.createProject, _create) : (w.save, _save),
      ),
      ready: !isNew || name.trim().isNotEmpty,
    );
    return context.isPhone || kit.waysInHead
        ? kit.form(context, [...fields, ways])
        : _WaysInSight(
            fields: kit.form(context, fields),
            ways: ways,
            line: kit.line(context),
            gap: kit.between(14),
          );
  }
}

/// A form in a dialog whose [ways] out stand in sight under its [fields]: where the
/// dialog has no room for both, the fields scroll by themselves.
class _WaysInSight extends StatefulWidget {
  const _WaysInSight({
    required this.fields,
    required this.ways,
    required this.line,
    required this.gap,
  });

  final Widget fields, ways;

  /// What the fields scroll under: it says that there are more of them.
  final Widget line;
  final double gap;

  @override
  State<_WaysInSight> createState() => _WaysInSightState();
}

class _WaysInSightState extends State<_WaysInSight> {
  /// How high both may be together; null while they have the room they want.
  double? room;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another window or another size of text: it is measured again.
    MediaQuery.sizeOf(context);
    MediaQuery.textScalerOf(context);
    room = null;
  }

  // Every look has its own dialog, and each scrolls what is too high for it: what
  // it would scroll by is what the fields have to give.
  void _measure(Duration _) {
    if (!mounted) return;
    var over = 0.0;
    context.visitAncestorElements((element) {
      if (element case StatefulElement(state: ScrollableState(:final position))
          when position.axis == Axis.vertical &&
              position.hasContentDimensions) {
        over += position.maxScrollExtent;
      }
      return true;
    });
    if (over < .5) return;
    setState(() => room = math.max(0, context.size!.height - over));
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_measure);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: room ?? double.infinity),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ClipRect(
              clipper: const UpAndDown(),
              child: SingleChildScrollView(
                clipBehavior: Clip.none,
                child: widget.fields,
              ),
            ),
          ),
          if (room != null) widget.line,
          SizedBox(height: widget.gap),
          widget.ways,
        ],
      ),
    );
  }
}
