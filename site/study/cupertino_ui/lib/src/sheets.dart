part of '../stint_cupertino.dart';

/// Presents [builder] the way iOS does at this width: a sheet from the foot on a
/// phone, as tall as what it holds; on an iPad a form sheet in the middle of the
/// dimmed app, at most [width] wide.
Future<T?> _present<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
  double width = 540,
  bool cancels = true,
}) => showCupertinoModalPopup<T>(
  context: context,
  builder: (context) => _Sheet(
    title: title,
    width: width,
    cancels: cancels,
    child: Builder(builder: builder),
  ),
);

class _Sheet extends StatefulWidget {
  const _Sheet({
    required this.title,
    required this.width,
    required this.cancels,
    required this.child,
  });

  final Widget title;
  final double width;
  final bool cancels;
  final Widget child;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> with SingleTickerProviderStateMixin {
  /// How far a finger has pulled a phone's sheet below its place.
  late final drop = AnimationController.unbounded(vsync: this);

  @override
  void dispose() {
    drop.dispose();
    super.dispose();
  }

  void _move(DragUpdateDetails d) =>
      drop.value = math.max(0, drop.value + d.primaryDelta!);

  /// It closes past half its height, or flicked down at two of its heights a
  /// second, as Flutter's own Cupertino sheet does.
  void _let(DragEndDetails d) {
    final height = context.size?.height ?? 0;
    if (height <= 0) return;
    final speed = (d.primaryVelocity ?? 0) / height;
    final close = speed.abs() >= 2 ? speed > 0 : drop.value > height / 2;
    close ? Navigator.maybePop(context) : _settle();
  }

  void _settle() => drop.animateTo(
    0,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context), phone = context.isPhone;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);
    final edge = MediaQuery.paddingOf(context);
    final head = Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: widget.cancels
                ? _Plain(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    least: const Size.square(44),
                    onPressed: () => Navigator.maybePop(context),
                    child: Icon(
                      CupertinoIcons.xmark_circle_fill,
                      size: 28,
                      color: context.quiet,
                      semanticLabel: context.words.close,
                    ),
                  )
                : const SizedBox(height: 44),
          ),
        ),
        Expanded(
          flex: 3,
          child: Semantics(
            header: true,
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: context.type(17, FontWeight.w600),
              child: widget.title,
            ),
          ),
        ),
        const Expanded(child: SizedBox.shrink()),
      ],
    );
    Widget sheet = Container(
      width: phone
          ? double.infinity
          : math.min(widget.width * scale, size.width - 48),
      constraints: BoxConstraints(
        maxHeight:
            size.height -
            keyboard -
            (phone ? math.max(edge.top, size.height * .07) : 80),
      ),
      decoration: BoxDecoration(
        color: context.ios(stintCupertinoGround),
        borderRadius: phone
            ? const BorderRadius.vertical(top: Radius.circular(16))
            : BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: CupertinoUserInterfaceLevel(
        data: CupertinoUserInterfaceLevelData.elevated,
        child: DefaultTextStyle(
          style: context.type(17),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: head,
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    20 + (phone && keyboard == 0 ? edge.bottom : 0),
                  ),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (phone) {
      sheet = GestureDetector(
        onVerticalDragUpdate: _move,
        onVerticalDragEnd: _let,
        onVerticalDragCancel: _settle,
        child: AnimatedBuilder(
          animation: drop,
          builder: (_, child) =>
              Transform.translate(offset: Offset(0, drop.value), child: child),
          child: sheet,
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      // The route lays its page on the window's foot; a press beside the sheet
      // reaches the barrier.
      child: phone
          ? sheet
          : SizedBox(
              width: size.width,
              height: size.height - keyboard,
              child: Center(child: sheet),
            ),
    );
  }
}

/// A day or a time, chosen on iOS's wheels.
Future<DateTime?> _wheel(
  BuildContext context, {
  required String title,
  required DateTime value,
  required CupertinoDatePickerMode mode,
  DateTime? first,
  DateTime? last,
}) {
  var chosen = value;
  return _present<DateTime>(
    context,
    title: Text(title),
    width: 400,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SizedBox(
          height: 216,
          child: CupertinoDatePicker(
            mode: mode,
            use24hFormat: true,
            initialDateTime: value,
            minimumDate: first,
            maximumDate: last,
            onDateTimeChanged: (value) => chosen = value,
          ),
        ),
        context.kit.button(
          sheet,
          RawWidgetsLocalizations.of(sheet).doneButtonLabel,
          () => Navigator.pop(sheet, chosen),
          act: StudioAct.main,
          wide: true,
        ),
      ],
    ),
  );
}

/// A menu of [choices] at [anchor]. iOS's own opens from a widget: this one
/// stands where the anchor is, for as long as the menu does.
Future<T?> _openMenu<T>(
  BuildContext anchor, {
  required String label,
  required List<StudioChoice<T>> choices,
}) {
  final overlay = Overlay.of(anchor, rootOverlay: true);
  final box = anchor.findRenderObject()! as RenderBox;
  final over = overlay.context.findRenderObject()! as RenderBox;
  var at = box.localToGlobal(Offset.zero, ancestor: over) & box.size;
  if (box.size.isEmpty) {
    // It stands over the middle of its anchor: one as wide as itself has it begin
    // or end at the pointer.
    const width = 262.0;
    final rtl = Directionality.of(anchor) == TextDirection.rtl;
    final before = standsAtEnd(anchor) != rtl;
    at = Rect.fromLTWH(before ? at.left - width : at.left, at.top, width, 1);
  }
  final focused = FocusManager.instance.primaryFocus;
  final done = Completer<T?>();
  final menu = MenuController();
  T? chosen;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => InheritedTheme.captureAll(
      anchor,
      Stack(
        children: [
          Positioned.fromRect(
            rect: at,
            child: CupertinoMenuAnchor(
              controller: menu,
              consumeOutsideTaps: true,
              useRootOverlay: true,
              onClose: () {
                entry
                  ..remove()
                  ..dispose();
                focused?.requestFocus();
                done.complete(chosen);
              },
              menuChildren: [
                for (final choice in choices)
                  MergeSemantics(
                    child: Semantics(
                      checked: choice.chosen ? true : null,
                      child: CupertinoMenuItem(
                        isDestructiveAction: choice.danger,
                        // iOS sets what is chosen at the start, and an item's sign
                        // at the end.
                        leading: choices.any((c) => c.chosen)
                            ? SizedBox(
                                width: 20,
                                child: choice.chosen
                                    ? const Icon(
                                        CupertinoIcons.check_mark,
                                        size: 18,
                                      )
                                    : null,
                              )
                            : null,
                        trailing: switch (choice.leading) {
                          final sign? => ExcludeSemantics(child: sign),
                          null => null,
                        },
                        onPressed: () => chosen = choice.value,
                        child: Text(choice.label),
                      ),
                    ),
                  ),
              ],
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
      to: overlay.context,
    ),
  );
  overlay.insert(entry);
  WidgetsBinding.instance.addPostFrameCallback((_) => menu.open());
  return done.future;
}

/// Where Stint says what it did: a capsule at the foot of the page, over the tabs
/// and over the field of a talk.
class _Notices extends StatelessWidget {
  const _Notices({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RawToaster(
    maxVisible: 1,
    alignment: AlignmentDirectional.bottomCenter,
    constraints: const BoxConstraints(maxWidth: 480),
    padding: const EdgeInsets.all(16),
    toastBuilder: (context, details) {
      final toast = details.toast;
      return FadeTransition(
        opacity: details.animation.drive(_unit),
        child: ScaleTransition(
          scale: details.animation.drive(Tween(begin: .9, end: 1)),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: _Raised(
              radius: 24,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 6, 4),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Flexible(
                        child: Text(toast.message, style: context.type(15)),
                      ),
                      if (toast.actionLabel case final label?)
                        _Plain(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          least: const Size.square(40),
                          onPressed: details.runAction,
                          child: Text(
                            label,
                            style: context
                                .type(15, FontWeight.w600)
                                .copyWith(color: context.accentInk),
                          ),
                        )
                      else
                        const SizedBox(width: 14),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    child: child,
  );

  static final _unit = Animatable<double>.fromCallback(
    (v) => v.clamp(0.0, 1.0),
  );
}
