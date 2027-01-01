/// Parts for one step of work: a step to confirm, people in a comment, pictures
/// to open, cards to move, rows that open and a meter of several parts.
library;

import 'dart:ui' show PictureRecorder;

import 'package:flutter/foundation.dart';
import 'package:minimal_ui/minimal_ui.dart';

import '../kit.dart';

Widget kitWorkDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Board, pictures, confirm',
  sections: [
    kitSection('Confirm', children: const [_PayInvoice()]),
    kitSection('Mentions', children: const [_WriteComment()]),
    kitSection('Image viewer', children: const [_OpenPictures()]),
    kitSection('Image cropper', children: const [_CropPicture()]),
    kitSection('Board', children: const [_MoveTasks()]),
    kitSection('Rows that open', children: const [_OpenOrders()]),
    kitSection('Storage by kind', children: const [_SplitStorage()]),
  ],
);

class _PayInvoice extends StatefulWidget {
  const _PayInvoice();

  @override
  State<_PayInvoice> createState() => _PayInvoiceState();
}

class _PayInvoiceState extends State<_PayInvoice> {
  bool deleted = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        MinimalSlideToConfirm(
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
        ),
        MinimalHoldToConfirm(
          label: 'Hold to delete the draft',
          isDestructiveAction: true,
          onConfirm: () => setState(() => deleted = true),
        ),
        Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
      ],
    ),
  );
}

class _WriteComment extends StatefulWidget {
  const _WriteComment();

  @override
  State<_WriteComment> createState() => _WriteCommentState();
}

class _WriteCommentState extends State<_WriteComment> {
  static const team = ['Ada Moreau', 'Ben Okafor', 'Chloe Park'];

  final comment = RawMentionsController();

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: MinimalMentions(
      triggers: [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [
            for (final name in team)
              RawMentionOption('@$name', title: name, value: name),
          ],
        ),
      ],
      child: MinimalTextArea(
        labelText: 'Comment',
        hintText: 'Write a comment. @ finds a person.',
        controller: comment,
      ),
    ),
  );
}

class _OpenPictures extends StatelessWidget {
  const _OpenPictures();

  static final pictures = [
    for (final (title, sky, hill) in const [
      ('Morning by the lake', Color(0xFFBFDDEE), Color(0xFF1F5C73)),
      ('Evening in the hills', Color(0xFFFFC9A3), Color(0xFF8A3B4F)),
      ('Meadow in May', Color(0xFFCFE8C6), Color(0xFF2F6B45)),
    ])
      RawViewerImage.builder(
        (context) => CustomPaint(painter: _Hill(sky, hill)),
        size: const Size(1200, 800),
        title: title,
      ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: Row(
      spacing: 12,
      children: [
        for (var i = 0; i < pictures.length; i++)
          Expanded(
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: MinimalThumbnail(images: pictures, index: i),
            ),
          ),
      ],
    ),
  );
}

class _CropPicture extends StatefulWidget {
  const _CropPicture();

  @override
  State<_CropPicture> createState() => _CropPictureState();
}

class _CropPictureState extends State<_CropPicture> {
  RawImageCrop? crop;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: MinimalImageCropper(
      image: const _HillImage(),
      value: crop,
      onChanged: (value) => setState(() => crop = value),
      shapes: const [
        RawImageCropShape.ratio(16, 9),
        RawImageCropShape.square(),
        RawImageCropShape.circle(),
        RawImageCropShape.free(),
      ],
    ),
  );
}

class _HillImage extends ImageProvider<_HillImage> {
  const _HillImage();

  @override
  Future<_HillImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_HillImage key, ImageDecoderCallback decode) {
    const size = Size(1200, 800);
    final recorder = PictureRecorder();
    const _Hill(
      Color(0xFFFFC9A3),
      Color(0xFF8A3B4F),
    ).paint(Canvas(recorder), size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(size.width.toInt(), size.height.toInt());
    picture.dispose();
    return OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image)),
    );
  }
}

class _Hill extends CustomPainter {
  const _Hill(this.sky, this.hill);

  final Color sky, hill;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawRect(Offset.zero & size, Paint()..color = sky)
    ..drawOval(
      Rect.fromLTWH(
        -size.width * .2,
        size.height * .55,
        size.width * 1.4,
        size.height,
      ),
      Paint()..color = hill,
    );

  @override
  bool shouldRepaint(_Hill old) => old.sky != sky || old.hill != hill;
}

class _MoveTasks extends StatefulWidget {
  const _MoveTasks();

  @override
  State<_MoveTasks> createState() => _MoveTasksState();
}

class _MoveTasksState extends State<_MoveTasks> {
  final columns = <String, List<String>>{
    'To do': ['Order the paper', 'Choose a cover'],
    'Doing': ['Check the proofs'],
    'Done': ['Ask the printer'],
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(280),
    child: MinimalBoard<String>(
      columns: [
        for (final MapEntry(:key, :value) in columns.entries)
          RawBoardColumn(id: key, label: key, items: value),
      ],
      labelOf: (task) => task,
      onMove: (move) => setState(() {
        columns[move.from.column]!.remove(move.item);
        columns[move.to.column]!.insert(move.to.index, move.item);
      }),
      itemBuilder: (context, task) => Text(task),
    ),
  );
}

class _OpenOrders extends StatelessWidget {
  const _OpenOrders();

  @override
  Widget build(BuildContext context) => MinimalDataTable<(String, String)>(
    rows: const [
      ('A-104', 'Two field guides and a tote bag'),
      ('A-105', 'One set of postcards'),
    ],
    columns: [MinimalDataColumn('Order', value: (order) => order.$1)],
    selectable: false,
    detailBuilder: (context, order) => Text(order.$2),
  );
}

class _SplitStorage extends StatelessWidget {
  const _SplitStorage();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const MinimalMeter.parts(
      [
        RawMeterPart('Photos', 84),
        RawMeterPart('Videos', 62),
        RawMeterPart('Documents', 23),
      ],
      label: Text('Storage'),
      total: 256,
      freeLabel: 'Free',
    ),
  );
}
