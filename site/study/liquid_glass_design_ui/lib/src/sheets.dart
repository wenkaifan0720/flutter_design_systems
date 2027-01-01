part of '../stint_liquid_glass_design.dart';

/// Where a form on a sheet hands over its two ways out.
class _SheetBar extends InheritedWidget {
  const _SheetBar({required this.ways, required super.child});

  final ValueNotifier<_Ways?> ways;

  static ValueNotifier<_Ways?>? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_SheetBar>()?.ways;

  @override
  bool updateShouldNotify(_SheetBar old) => ways != old.ways;
}

/// Raises a sheet of glass under [title] with what [builder] makes, out of what has the key [from], and hears what it was closed with.
Future<T?> _raise<T>(BuildContext context, {Key? from, required String title, required List<Widget> Function(BuildContext context) builder}) => showGlassSheet<T>(
  context,
  from: from,
  cardSize: _cardSize(context),
  grouped: true,
  semanticLabel: title,
  builder: (_) => _SheetBody(title: title, builder: builder),
);

Size _cardSize(BuildContext context) => GlassDevice.of(context) == GlassDevice.desktop ? const Size(440, 640) : const Size(580, 660);

/// The same for a new task, which goes with its task and asks before it closes.
class _SheetRoute<T> extends PopupRoute<T> {
  _SheetRoute({required this.title, required this.builder, this.leave});

  final String title;
  final List<Widget> Function(BuildContext context) builder;

  /// Asked in place of closing, where something could be lost.
  final VoidCallback? leave;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, _) => _Sheet(animation: animation, title: title, leave: leave, builder: builder);
}

/// A sheet while its route is there: it comes up as that comes and goes down as it goes.
class _Sheet extends StatefulWidget {
  const _Sheet({required this.animation, required this.title, this.leave, required this.builder});

  final Animation<double> animation;
  final String title;
  final VoidCallback? leave;
  final List<Widget> Function(BuildContext context) builder;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  bool _begun = false;

  /// How high what lies on it is: a window with the room for that shows it whole.
  double _high = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _begun = true);
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.animation,
    builder: (context, _) => GlassSheet(
      open: _begun && widget.animation.status.isForwardOrCompleted,
      onOpenChanged: (open) {
        // Not once more while it goes already: that would close the page under it. And at once, without asking: the sheet itself holds back a
        // question, and would ask again.
        if (!open && widget.animation.status.isForwardOrCompleted) widget.leave != null ? widget.leave!() : Navigator.pop(context);
      },
      cardSize: Size(_cardSize(context).width, math.max(_cardSize(context).height, _high)),
      grouped: true,
      semanticLabel: widget.title,
      content: (_) => _SheetBody(
        title: widget.title,
        builder: widget.builder,
        onHigh: (high) {
          if (mounted && high != _high) setState(() => _high = high);
        },
      ),
      child: const SizedBox.expand(),
    ),
  );
}

/// What lies on a sheet: its bar, and what [builder] makes under it.
class _SheetBody extends StatefulWidget {
  const _SheetBody({required this.title, required this.builder, this.onHigh});

  final String title;
  final List<Widget> Function(BuildContext context) builder;

  /// Hears how high all of it is.
  final ValueChanged<double>? onHigh;

  @override
  State<_SheetBody> createState() => _SheetBodyState();
}

class _SheetBodyState extends State<_SheetBody> {
  final _ways = ValueNotifier<_Ways?>(null);

  @override
  void dispose() {
    _ways.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SheetBar(
    ways: _ways,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bar(context),
        Flexible(
          child: GlassList(
            background: false,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              _Measured(
                onSize: (size) {
                  if (mounted) widget.onHigh?.call(_gap(context) + _barHigh(context) + size.height + (GlassDevice.of(context) == GlassDevice.desktop ? _footHigh : 0));
                },
                child: Padding(
                  padding: _sides(context).copyWith(bottom: math.max(MediaQuery.paddingOf(context).bottom, 12)),
                  child: Builder(builder: _parts),
                ),
              ),
            ],
          ),
        ),
        if (GlassDevice.of(context) == GlassDevice.desktop) _foot(context),
      ],
    ),
  );

  Widget _parts(BuildContext context) {
    final parts = widget.builder(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: parts.every((part) => part is _Row) ? [GlassListSection(margin: EdgeInsets.zero, children: parts)] : parts,
    );
  }

  /// The room round its bar, how high that is, and a Mac's foot: a line, and buttons of 24 with 20 round them.
  double _gap(BuildContext context) => GlassDevice.of(context) == GlassDevice.desktop ? 0 : 16;
  double _barHigh(BuildContext context) => GlassDevice.of(context) == GlassDevice.desktop ? 48 : 44;
  static const _footHigh = 64.5;

  /// A Mac's sheet has its ways out at its foot, by their names, the main one last.
  Widget _foot(BuildContext context) => ListenableBuilder(
    listenable: _ways,
    builder: (context, _) {
      final kit = context.kit, w = context.words, ways = _ways.value;
      final closes = ways != null && ways.other.$1 == w.cancel;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          kit.rule(context)!,
          Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                kit.button(context, ways == null ? w.close : w.cancel, closes ? ways.other.$2 : () => Navigator.pop(context)),
                if (ways != null) kit.button(context, ways.main.$1, ways.ready ? ways.main.$2 : null, act: StudioAct.main),
              ],
            ),
          ),
        ],
      );
    },
  );

  /// The cross at its start, the title in its middle, and the tinted check at its end where something is to be kept; on a Mac the title alone,
  /// over the words of the form.
  Widget _bar(BuildContext context) => ListenableBuilder(
    listenable: _ways,
    builder: (context, _) {
      final w = context.words, ways = _ways.value;
      if (GlassDevice.of(context) == GlassDevice.desktop) {
        return Container(
          height: _barHigh(context),
          alignment: AlignmentDirectional.centerStart,
          padding: EdgeInsets.symmetric(horizontal: _sides(context).left + _inset(context).left),
          child: Semantics(
            header: true,
            child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.kit.text(context).name),
          ),
        );
      }
      final closes = ways != null && ways.other.$1 == w.cancel;
      return Padding(
        padding: EdgeInsets.all(_gap(context)).copyWith(bottom: 0),
        child: SizedBox(
          height: _barHigh(context),
          child: NavigationToolbar(
            leading: GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const Icon(CupertinoIcons.xmark),
                  semanticLabel: ways == null ? w.close : w.cancel,
                  onPressed: closes ? ways.other.$2 : () => Navigator.pop(context),
                ),
              ],
            ),
            middle: Semantics(
              header: true,
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
            trailing: ways == null
                ? null
                : GlassButtonGroup(
                    tint: _Ink.accent(context),
                    items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: ways.main.$1, onPressed: ways.ready ? ways.main.$2 : null)],
                  ),
          ),
        ),
      );
    },
  );
}

/// A new task on its sheet: the sheet's cross and its tick are the ways out, and the tick wakes up with a title.
class _NewTask extends StatelessWidget {
  const _NewTask({required this.back, required this.create, required this.body});

  final VoidCallback? back;

  /// The button a page has for it at its foot.
  final Widget? create;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words, create = this.create;
    // While the sheet goes, the one it was.
    final draft = host.c.draftOf(context.findAncestorWidgetOfExactType<TaskPage>()!.id);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Ways(
          other: (w.cancel, back ?? host.leaveNew),
          main: (w.createTask, create is _Button ? create.onPressed ?? () {} : () {}),
          ready: draft != null && w.text(draft.task.title).trim().isNotEmpty,
        ),
        body,
      ],
    );
  }
}

/// Opens a menu of [choices] out of [anchor], for a button that isn't the menu's own.
Future<T?> _menuAt<T>(BuildContext anchor, {required String label, required List<StudioChoice<T>> choices}) async {
  T? chosen;
  await showGlassMenu(anchor, semanticLabel: label, items: _menuItems(choices, (value) => chosen = value));
  return chosen;
}

/// The rows of a menu of [choices]; [onChosen] hears the one that is taken.
List<GlassMenuItem> _menuItems<T>(List<StudioChoice<T>> choices, ValueChanged<T> onChosen) => [
  for (final choice in choices) ...[
    if (choice.group case final name?) GlassMenuItem.heading(name),
    GlassMenuItem(
      label: choice.label,
      // The words say it.
      icon: switch (choice.leading) {
        final sign? => ExcludeSemantics(child: sign),
        null => null,
      },
      checked: choice.chosen ? true : null,
      isDestructiveAction: choice.danger,
      onPressed: () => onChosen(choice.value),
    ),
  ],
];

/// Asks one of [answers] on an alert.
Future<T?> _ask<T>(BuildContext context, {required String title, String? message, required List<(T?, String, StudioAct)> answers}) async =>
    await showGlassAlert(
          context,
          title: title,
          message: message,
          actions: [
            for (final (value, label, act) in answers)
              GlassAlertAction(
                label: label,
                value: value,
                cancel: value == null,
                isDestructiveAction: act == StudioAct.danger,
                isDefaultAction: act == StudioAct.main,
                onPressed: () {},
              ),
          ],
        )
        as T?;
