# Drawn in pixels

## `PixelIcon`

A pixel icon, in whole steps of its size.

`PixelIcon(icon, …)`

- `PixelIconData icon`: The icon.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `int scale = 1`: How many art pixels wide each pixel of the drawing is.
- `String? semanticLabel`: The name for a screen reader; null hides the icon from it.

Has to be true: `scale > 0`.

## `PixelIconData`

A pixel icon of your own, from rows of # and dots.

`PixelIconData(name, rows, …)`

- `String name`: The name.
- `List<String> rows`: The rows, from top to bottom.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

## `PixelText`

Text in the pixel typeface, kept on the grid where it moves or is scaled.

`PixelText(data, …)`

- `String data`: The text; null with `PixelText.rich`.
- `TextAlign? textAlign`: How the lines are aligned.
- `TextDirection? textDirection`: The direction of the text; when null, that of the text around it.
- `bool? softWrap`: Whether long lines wrap.
- `TextOverflow? overflow`: What happens to text that doesn't fit.
- `int? maxLines`: The most lines; null for no limit.
- `String? semanticsLabel`: What a screen reader reads instead of the text.
- `bool fit = false`: Whether the text becomes smaller until it fits on one line, such as a timer with large text.

`PixelText.rich(…)`: A text in several styles, as `Text.rich` is. Also takes `InlineSpan textSpan`. Without `data`.

## `PixelGrid`

How large one pixel is, to size a drawing of your own.

`PixelGrid(…)`

- `double artPixel = PixelGrid.defaultArtPixel`: The size of an art pixel in logical pixels, before it is rounded to whole device pixels.
- `required double devicePixelRatio`: The device pixels in a logical pixel.

## `PixelPaint`

A drawing of your own in whole pixels.

`PixelPaint(…)`

- `PixelPainterCallback? painter`: Draws behind the child.
- `PixelPainterCallback? foregroundPainter`: Draws over the child.
- `(int, int)? size`: The width and height in art pixels; null takes the size of the child.
- `(int, int)? minSize`: The smallest width and height in art pixels, when `size` is null.
- `Listenable? repaint`: Draws again when this notifies, such as an animation.
- `Widget? child`: The widget below this widget in the tree.

## `PixelFrames`

Something of your own that moves in whole frames.

`PixelFrames(…)`

- `required bool value`: The end it goes to: `frames` when true, 0 when false.
- `required int frames`: The number of steps.
- `required Widget Function(BuildContext, int) builder`: Builds the content for a step, from 0 to `frames`.
- `PixelMotion motion = PixelMotion.standard`: The timing.
- `double? heldAt`: Where a finger or a mouse holds it, from 0 to 1.

## `PixelReveal`

Shows and hides something row by row.

`PixelReveal(…)`

- `required double fraction`: How much shows, from 0 to 1.
- `Axis axis = Axis.vertical`: The direction it opens in.
- `Widget? child`: The widget below this widget in the tree.

## Its pieces

`PixelCanvas(canvas, origin, grid, …)`: Draws rectangles, shapes, dot patterns and pictures in art pixels, with sharp edges.

- `Canvas canvas`: The canvas it draws on.
- `Offset origin`: The position of art pixel (0, 0).
- `PixelGrid grid`: The grid.
- `required int width`: The width in art pixels.
- `required int height`: The height in art pixels.
- `TextDirection textDirection = TextDirection.ltr`: The text direction, which says where the start side is.
- `int gridX = 0`: The column of `origin` on the grid of the whole window, so that dot patterns beside each other fit together.
- `int gridY = 0`: The row of `origin` on the grid of the whole window.

`PixelMotion(…)`: The timing of Pixel's animations: they change in steps, `framesPerSecond` of them in a second.

- `double framesPerSecond = 12`: The steps in a second.

Has to be true: `framesPerSecond > 0`.
