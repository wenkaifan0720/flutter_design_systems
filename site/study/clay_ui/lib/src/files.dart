part of '../stint_clay.dart';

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
  late final tree = ClayTreeController<String>(
    roots: [...folders.keys],
    expanded: {...folders.keys},
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in byPath.entries)
        if (file.folder.$1 == node) path,
    ],
  );

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return ClayTree<String>(
      controller: tree,
      semanticLabel: w.files,
      labelOf: (node) => w.text(byPath[node]?.name ?? folders[node]!),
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
    width: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (file.picture case final picture?)
          ClayMedia(
            image: picture,
            radius: context.cornerOf(ClaySpacing.small),
            semanticLabel: context.words.text(file.name),
          )
        else
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClayWell(
              radius: context.cornerOf(ClaySpacing.small),
              child: Center(
                child: Icon(
                  file.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: context.clayTheme.colors.textSecondary,
                ),
              ),
            ),
          ),
        if (file.uploading)
          ClayProgressRing(value: file.sent, size: 24, thickness: 4),
      ],
    ),
  );
}

/// A sheet: from the foot of a phone, in the middle of a wider window.
Future<T?> _raise<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  Widget parts() => _On(_Ground.card, child: Builder(builder: builder));
  return context.isPhone
      ? showClayBottomSheet<T>(
          context: context,
          title: title,
          builder: (_) => parts(),
        )
      : showClayDialog<T>(
          context: context,
          builder: (_) => ClayDialog(
            style: ClayStyle.from(fixedSize: const Size.fromWidth(480)),
            title: Text(title),
            content: Padding(
              padding: const EdgeInsets.only(top: ClaySpacing.small),
              child: parts(),
            ),
          ),
        );
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.first,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int first;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.first);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = ClayTheme.of(context);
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
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 40,
                color: theme.colors.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.caption.copyWith(
                  color: theme.colors.textSecondary,
                ),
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
    final theme = ClayTheme.of(context);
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
          final removeKey = ClayButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = ClayButton.filled(
            onPressed: shut,
            child: Text(w.close),
          );
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              LayoutBuilder(
                // The look's carousel on every screen: its well frames the
                // picture, its arrows stand either side of the dots.
                builder: (_, box) => Center(
                  child: ConstrainedBox(
                    // A phone's picture as wide as the title and the keys.
                    constraints: BoxConstraints(
                      maxWidth: phone
                          ? box.maxWidth
                          : math.min(box.maxWidth, width),
                    ),
                    child: ClayCarousel(
                      controller: pager,
                      itemCount: files.length,
                      aspectRatio: 4 / 3,
                      semanticLabel: w.attachments,
                      itemBuilder: (_, i) => _slide(files[i]),
                    ),
                  ),
                ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.caption.copyWith(
                  color: theme.colors.textSecondary,
                ),
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StintPair(first: removeKey, second: closeKey),
                ),
            ],
          );
          return ClayDialog(
            // A desktop's viewer is the look's large dialog: the picture as
            // wide as the window gives it, its 24 of room either side.
            style: phone
                ? null
                : ClayStyle(
                    fixedSize: WidgetStatePropertyAll(
                      Size.fromWidth(width + 48),
                    ),
                  ),
            title: Text(w.text(a.name)),
            content: body,
            actions: phone
                ? const []
                : [
                    ClayDialogAction(
                      isDestructiveAction: true,
                      onPressed: remove,
                      label: Text(w.removeFile),
                    ),
                    ClayDialogAction(
                      isDefaultAction: true,
                      onPressed: shut,
                      label: Text(w.close),
                    ),
                  ],
          );
        },
      ),
    );
  }
}
