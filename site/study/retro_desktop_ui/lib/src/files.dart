part of '../stint_retro_desktop.dart';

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
    return RetroDesktopWell(
      padding: EdgeInsets.zero,
      child: RetroDesktopTreeView<String>(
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
      ),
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
        file.picture == null
            ? _Tile(
                file.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 40,
              )
            : RetroDesktopMedia(image: file.picture, width: 52),
        if (file.uploading)
          RetroDesktopCircularProgressIndicator(value: file.sent, size: 28),
      ],
    ),
  );
}

/// A sheet: on a phone it rises from the foot; on a wider window it stands in
/// the middle.
Future<T?> _raise<T>(
  BuildContext context, {
  required Widget title,
  required WidgetBuilder builder,
}) => context.inHand
    ? showRetroDesktopBottomSheet<T>(
        context,
        builder: (sheet) => RetroDesktopBottomSheet(
          title: title,
          onClose: () => Navigator.pop(sheet),
          child: _InWindow(child: Builder(builder: builder)),
        ),
      )
    : showRetroDesktopDialog<T>(
        context,
        builder: (_) => RetroDesktopDialog(
          title: title,
          content: [_InWindow(child: Builder(builder: builder))],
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
    final theme = RetroDesktopTheme.of(context);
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
              Icon(
                a.kind == AttachmentKind.document
                    ? RetroDesktopGlyphs.fileText
                    : RetroDesktopGlyphs.photos,
                size: 40,
                color: theme.colors.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.meta,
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
    final theme = RetroDesktopTheme.of(context);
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
          final removeKey = RetroDesktopButton(
            Text(w.removeFile),
            isDestructiveAction: true,
            wide: phone,
            onPressed: remove,
          );
          final closeKey = RetroDesktopButton(
            Text(w.close),
            isDefaultAction: true,
            wide: phone,
            onPressed: shut,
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
                              RetroDesktopPageDots(
                                semanticLabel: w.attachments,
                                count: controls.count,
                                selectedIndex: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.meta,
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
                                  RetroDesktopIconButton(
                                    Icon(
                                      rtl
                                          ? RetroDesktopGlyphs.chevronRight
                                          : RetroDesktopGlyphs.chevronLeft,
                                    ),
                                    semanticLabel: w.previousFile,
                                    onPressed: controls.page > 0
                                        ? controls.previous
                                        : null,
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: RetroDesktopPageDots(
                                        semanticLabel: w.attachments,
                                        count: controls.count,
                                        selectedIndex: controls.page,
                                        onChanged: controls.goToPage,
                                      ),
                                    ),
                                  ),
                                  RetroDesktopIconButton(
                                    Icon(
                                      rtl
                                          ? RetroDesktopGlyphs.chevronLeft
                                          : RetroDesktopGlyphs.chevronRight,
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
                style: theme.textTheme.meta,
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StintPair(first: removeKey, second: closeKey),
                ),
            ],
          );
          return RetroDesktopDialog(
            title: Text(w.text(a.name)),
            content: [
              // A window taller than the screen scrolls whole: on a desktop the
              // content scrolls alone, and its keys stay in view.
              if (phone)
                body
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: math.max(
                      160,
                      MediaQuery.sizeOf(context).height -
                          80 -
                          MediaQuery.textScalerOf(context).scale(184),
                    ),
                  ),
                  child: SingleChildScrollView(child: body),
                ),
            ],
            actions: phone
                ? const <Widget>[]
                : [
                    RetroDesktopButton(
                      Text(w.removeFile),
                      isDestructiveAction: true,
                      onPressed: remove,
                    ),
                    RetroDesktopButton(
                      Text(w.close),
                      isDefaultAction: true,
                      onPressed: shut,
                    ),
                  ],
          );
        },
      ),
    );
  }
}
