part of '../stint_terminal.dart';

/// A project's files in their folders.
class _FileTree extends StatefulWidget {
  const _FileTree(this.files, {required this.chosen, required this.onChosen});

  final List<ProjectFile> files;
  final ProjectFile chosen;
  final ValueChanged<ProjectFile> onChosen;

  @override
  State<_FileTree> createState() => _FileTreeState();
}

class _FileTreeState extends State<_FileTree> {
  static String _pathOf(ProjectFile file) =>
      '${file.folder.$1}/${file.name.$1}';

  late final byPath = {for (final file in widget.files) _pathOf(file): file};
  late final folders = {
    for (final file in widget.files) file.folder.$1: file.folder,
  };
  late final tree = RawTreeController<String>(
    roots: [...folders.keys],
    expanded: folders.keys,
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in byPath.entries)
        if (file.folder.$1 == node) path,
    ],
  )..select(_pathOf(widget.chosen));

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return TermPane(
      title: Text(w.files),
      padding: EdgeInsets.zero,
      child: TermTree<String>(
        semanticLabel: w.files,
        controller: tree,
        labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
        onActivate: (node) {
          if (byPath[node] case final file?) widget.onChosen(file);
        },
      ),
    );
  }
}

/// A file's thumbnail; on its way, the spinner over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => Container(
    height: context.termGrid.lineHeight,
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        if (file.picture != null)
          AttachmentPicture(
            file,
            fit: BoxFit.cover,
            fallback: const SizedBox.shrink(),
          )
        else
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(fileType(file), style: context.termTheme.dimStyle),
            ),
          ),
        if (file.uploading)
          ColoredBox(
            color: context.termTheme.background,
            child: const Center(child: TermSpinner()),
          ),
      ],
    ),
  );
}

/// The place to add files: what they are for and the key that browses. Under
/// files that are carried over it, it is lit.
class _Upload extends StatelessWidget {
  const _Upload({
    required this.label,
    required this.hint,
    required this.over,
    required this.onPressed,
  });

  final String label, hint;
  final bool over;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TermPane(
    title: Text(label),
    focused: over ? true : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hint, style: context.termTheme.dimStyle),
        _Key(
          TermButton(label: Text(context.words.addFiles), onPressed: onPressed),
        ),
      ],
    ),
  );
}

/// A sheet along a phone's foot; on a wider screen a dialog in its middle.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required String label,
  bool isAlert = false,
  List<Widget> Function(BuildContext context)? actions,
  required WidgetBuilder? builder,
}) => context.isPhone
    ? showTermSheet<T>(
        context: context,
        semanticLabel: label,
        isAlert: isAlert,
        barrierDismissible: true,
        builder: (context) => TermSheet(
          title: title,
          footer: null,
          actions: actions?.call(context) ?? const [],
          child: builder == null
              ? const SizedBox.shrink()
              : _WholeCells(child: Builder(builder: builder)),
        ),
      )
    : showTermDialog<T>(
        context: context,
        semanticLabel: label,
        isAlert: isAlert,
        barrierDismissible: true,
        builder: (context) => TermDialog(
          title: title,
          actions: actions?.call(context) ?? const [],
          content: builder == null ? null : Builder(builder: builder),
        ),
      );

/// [child] as wide as the whole cells there is room for, so that all frames in
/// a sheet end on one edge.
class _WholeCells extends StatelessWidget {
  const _WholeCells({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final grid = context.termGrid;
      return Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: SizedBox(
          width: grid.cols(grid.colsIn(box.maxWidth)),
          child: child,
        ),
      );
    },
  );
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = TermTheme.of(context);
    final w = widget.c.words;
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textStyle.copyWith(color: theme.dim),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final w = c.words;
    final files = widget.files;
    final phone = MediaQuery.sizeOf(context).width < 600;
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = TermTheme.of(context);
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          void remove() {
            Navigator.pop(ctx);
            widget.onRemove(a);
          }

          void shut() => Navigator.pop(ctx);
          final removeKey = _Key(
            TermButton(
              label: Text(w.removeFile),
              isDestructiveAction: true,
              onPressed: remove,
            ),
          );
          final closeKey = _Key(
            TermButton.filled(label: Text(w.close), onPressed: shut),
          );
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              LayoutBuilder(
                builder: (_, box) => phone
                    ? RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                        // A phone swipes; the look's dots say where it is, or, when
                        // they cannot all fit, the words do.
                        layoutBuilder: (_, viewport, controls) => Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: viewport,
                            ),
                            // Each of Terminal's dots is a touch target 54 wide, or two
                            // cells where large text makes those wider.
                            if (controls.count *
                                    math.max(54.0, context.termGrid.cols(2)) <=
                                box.maxWidth)
                              TermPageDots(
                                count: controls.count,
                                index: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textStyle.copyWith(
                                  color: theme.dim,
                                ),
                              ),
                          ],
                        ),
                      )
                    : RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                        // Keys either side of the marks turn the files; the arrow
                        // keys and a swipe do too.
                        layoutBuilder: (_, viewport, controls) {
                          final rtl =
                              Directionality.of(context) == TextDirection.rtl;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              SizedBox(
                                height: math.min(box.maxWidth, width) * 3 / 4,
                                child: viewport,
                              ),
                              Row(
                                children: [
                                  TermIconButton(
                                    glyph: Text(rtl ? '→' : '←'),
                                    semanticLabel: w.previousFile,
                                    onPressed: controls.page > 0
                                        ? controls.previous
                                        : null,
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: TermPageDots(
                                        count: controls.count,
                                        index: controls.page,
                                        onChanged: controls.goToPage,
                                      ),
                                    ),
                                  ),
                                  TermIconButton(
                                    glyph: Text(rtl ? '←' : '→'),
                                    semanticLabel: w.nextFile,
                                    onPressed:
                                        controls.page < controls.count - 1
                                        ? controls.next
                                        : null,
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
              ),
              Text(
                w.metaLine([
                  w.fileSize(a.size),
                  c.personName(a.person),
                  w.stampInLine(a.at, c.repository.now()),
                ]),
                style: theme.textStyle.copyWith(color: theme.dim),
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  // Each key as wide as its label, at the row's end; they stack
                  // only when the two don't fit side by side.
                  child: RawActionBar(children: [removeKey, closeKey]),
                ),
            ],
          );
          return TermDialog(
            // As many cells as the picture and the frame's take.
            cols: (width / context.termGrid.cellWidth).ceil() + 4,
            title: Text(w.text(a.name)),
            content: body,
            actions: phone
                ? const <Widget>[]
                : [
                    _Key(
                      TermButton(
                        label: Text(w.removeFile),
                        isDestructiveAction: true,
                        onPressed: remove,
                      ),
                    ),
                    _Key(
                      TermButton.filled(label: Text(w.close), onPressed: shut),
                    ),
                  ],
          );
        },
      ),
    );
  }
}
