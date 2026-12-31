part of '../stint_sketch.dart';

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
  late final tree = SketchTreeController<String>(
    roots: [...folders.keys],
    expanded: folders.keys,
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in byPath.entries)
        if (file.folder.$1 == node) path,
    ],
  )..select(_pathOf(widget.chosen));

  @override
  void didUpdateWidget(_FileTree old) {
    super.didUpdateWidget(old);
    final path = _pathOf(widget.chosen);
    if (!tree.isSelected(path)) tree.select(path);
  }

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    String nameOf(String node) => w.text(byPath[node]?.name ?? folders[node]!);
    return SketchTree<String>(
      semanticLabel: w.files,
      controller: tree,
      labelOf: nameOf,
      iconOf: (node) => context.kit.sign(switch (byPath[node]) {
        final file? => fileSign(file.kind),
        null => StudioSign.folder,
      }),
      onActivate: (node) {
        if (byPath[node] case final file?) widget.onChosen(file);
      },
    );
  }
}

/// A file's thumbnail, and while it is on its way, how far it has got over it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (file.picture case final picture?)
          SketchMedia(
            image: picture,
            semanticLabel: context.words.text(file.name),
          )
        else
          AspectRatio(
            aspectRatio: 4 / 3,
            child: FittedBox(
              child: _Box(
                file.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
              ),
            ),
          ),
        if (file.uploading) SketchSpinner(value: file.sent, size: 28),
      ],
    ),
  );
}

/// A sheet: on a phone it rises from the foot; on a wider window it stands in
/// the middle.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => context.isPhone
    ? showSketchBottomSheet<T>(
        context: context,
        title: Text(title),
        builder: (_) =>
            _Ground(_GroundKind.margin, child: Builder(builder: builder)),
      )
    : showSketchDialog<T>(
        context: context,
        builder: (context) => SketchDialog(
          title: Text(title),
          content: SizedBox(
            width: 440,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .72,
              ),
              child: SingleChildScrollView(
                child: _Ground(
                  _GroundKind.margin,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      );

/// A task's files, one at a time.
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
    final theme = context.sketchTheme;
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
              SketchIcon(
                a.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 40,
                color: theme.colors.textMuted,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.bodySmall,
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
    final theme = context.sketchTheme;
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
          final removeKey = SketchButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = SketchButton.primary(
            onPressed: shut,
            child: Text(w.close),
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
                            // As wide as the title and the keys.
                            SizedBox(
                              height: box.maxWidth * 3 / 4,
                              child: viewport,
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              SketchPageDots(
                                page: controls.page,
                                pageCount: controls.count,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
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
                                  SketchIconButton(
                                    icon: const SketchIcon(
                                      LucideIcons.chevronLeftDir,
                                    ),
                                    semanticLabel: w.previousFile,
                                    onPressed: controls.page > 0
                                        ? controls.previous
                                        : null,
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: SketchPageDots(
                                        page: controls.page,
                                        pageCount: controls.count,
                                        onPageChanged: controls.goToPage,
                                      ),
                                    ),
                                  ),
                                  SketchIconButton(
                                    icon: const SketchIcon(
                                      LucideIcons.chevronRightDir,
                                    ),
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
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.bodySmall,
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StintPair(first: removeKey, second: closeKey),
                ),
            ],
          );
          return SketchDialog(
            title: Text(w.text(a.name)),
            content: SizedBox(width: phone ? null : width, child: body),
            actions: phone ? const [] : [removeKey, closeKey],
          );
        },
      ),
    );
  }
}
