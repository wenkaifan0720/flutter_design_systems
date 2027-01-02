part of '../stint_mac_os_9.dart';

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
  late final tree = MacOs9TreeController<String>(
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
    return MacOs9Tree<String>(
      semanticLabel: w.files,
      controller: tree,
      labelOf: nameOf,
      iconOf: (node) => switch (byPath[node]) {
        final file? => context.kit.sign(fileSign(file.kind)),
        null => const _Picture(_folder),
      },
      onActivate: (node) {
        if (byPath[node] case final file?) widget.onChosen(file);
      },
    );
  }
}

/// A file's picture, and while it is on its way, how far it has got under it.
class _FileMark extends StatelessWidget {
  const _FileMark(this.file);

  final Attachment file;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.px(48),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: context.px(3),
      children: [
        if (file.picture case final picture?)
          MacOs9Media(
            aspectRatio: 4 / 3,
            child: Image(image: picture, fit: BoxFit.cover),
          )
        else
          _Tile(
            file.kind == AttachmentKind.document
                ? MacOs9Icons.file
                : _Drawn.picture,
          ),
        if (file.uploading) MacOs9ProgressBar(value: file.sent),
      ],
    ),
  );
}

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
    final w = widget.c.words, text = context.look.textTheme;
    final quiet = context.look.colors.secondaryText;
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
              _Tile(
                a.kind == AttachmentKind.document
                    ? MacOs9Icons.file
                    : _Drawn.picture,
              ),
              MacOs9Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: text.caption.copyWith(color: quiet),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final width = viewerWidth(context, chrome: 300, inset: 64, widest: 680);
    final quiet = context.look.textTheme.caption.copyWith(
      color: context.look.colors.secondaryText,
    );
    return ViewerKeys(
      pager: pager,
      count: files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (context, _) {
          final file = files[pager.page.clamp(0, files.length - 1)];
          return MacOs9Dialog(
            title: Text(w.text(file.name)),
            width: context.grid.round(width),
            leadingActions: [
              MacOs9Button(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onRemove(file);
                },
                child: Text(w.removeFile),
              ),
            ],
            actions: [
              MacOs9Button(
                isDefault: true,
                isCancel: true,
                onPressed: () => Navigator.pop(context),
                child: Text(w.close),
              ),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.px(8),
              children: [
                RawCarousel(
                  controller: pager,
                  itemCount: files.length,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                  layoutBuilder: (_, viewport, controls) => Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: context.px(8),
                    children: [
                      MacOs9Media(aspectRatio: 4 / 3, child: viewport),
                      Row(
                        children: [
                          MacOs9IconButton(
                            icon: const MacOs9Icon(MacOs9Icons.previous),
                            semanticLabel: w.previousFile,
                            onPressed: controls.page > 0
                                ? controls.previous
                                : null,
                          ),
                          Expanded(
                            child: KitText(
                              w.fileOf(controls.page + 1, controls.count),
                              textAlign: TextAlign.center,
                              style: quiet,
                            ),
                          ),
                          MacOs9IconButton(
                            icon: const MacOs9Icon(MacOs9Icons.next),
                            semanticLabel: w.nextFile,
                            onPressed: controls.page < controls.count - 1
                                ? controls.next
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                KitText(
                  '${w.fileSize(file.size)}${w.dot}'
                  '${w.addedBy(c.personName(file.person), file.at, c.repository.now())}',
                  style: quiet,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
