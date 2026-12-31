# Panels

## `ComicPanel`

A panel in ink, with a caption in its corner.

`ComicPanel(…)`

- `Widget? child`: The content.
- `Widget? caption`: A caption in the corner; null for none.
- `Widget? captionIcon`: An icon in the caption.
- `ComicSpeaker captionTone = ComicSpeaker.narrator`: The colour of the caption.
- `ComicPanelFill fill = ComicPanelFill.plain`: The background.
- `bool bleed = false`: Whether `child` fills the panel up to its outline, such as a picture.
- `EdgeInsetsGeometry? padding`: The space inside; when null, `comicPanelInset`.
- `bool compact = false`: Whether a picture chart inside has its short form on a phone.
- `bool shrinkWrap = false`: Whether it is only as large as `child`, for a panel without a caption.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader, when the panel can be pressed.
- `bool? selected`: Whether it is selected; null when it can't be.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ComicSplash`

A page's opening panel: picture, title, burst and facts.

`ComicSplash(…)`

- `required String title`: The title.
- `Widget? art`: The picture behind the title, such as a `ComicMedia` or a `ComicArtBand`.
- `String? caption`: The caption in the corner.
- `Widget? captionIcon`: An icon in the caption.
- `String? note`: A second caption below the first, in `ComicSplashLayout.titleLow`.
- `ComicCoverBurst? burst`: The text of its star; null for none.
- `List<(String, String)> facts = const []`: A few numbers at the bottom, each with a short text.
- `bool factsCentred = false`: Whether the texts of `facts` are in the middle.
- `ComicSplashLayout layout = ComicSplashLayout.titleLow`: Where the title is.
- `Widget? figure`: What is beside the title in `ComicSplashLayout.titleHigh`, such as a person.
- `String? sfx`: A sound such as "Boom!" beside the figure, in `ComicSplashLayout.titleHigh`.
- `Widget? balloon`: A balloon below the title in `ComicSplashLayout.titleHigh`.
- `bool compact = false`: Whether it is less high, for a page with other content.
- `double? heroSize`: The text size of the title; the theme's when null.

## `ComicTier`

Panels side by side that become one column on a phone.

`ComicTier(…)`

- `required List<Widget> children`: The panels, usually `ComicPanel`s.
- `List<int>? spans`: The share of the width for each panel.
- `ComicTierLayout phone = ComicTierLayout.pairs`: How the panels are arranged on a phone.
- `bool slanted = false`: Whether the gap between two panels is slanted.

## `ComicArtBand`

A drawn ground for a splash.

`ComicArtBand(…)`

- `int background = 1`: Which of the theme's four picture colours the background has, from 1 to 4.
- `Widget? leading`: Something in the middle, such as an icon or a small drawing.
- `double markSize = 104`: The height of `leading`, in logical pixels.
- `String? sfx`: A sound such as "Boom!", at the bottom.
- `double sfxSize = 22`: The text size of `sfx`, in logical pixels.
- `String? caption`: The caption in the corner.
- `Widget? child`: A picture that fills the band.
- `EdgeInsetsGeometry markInset = EdgeInsets.zero`: The space around `leading`.

## Its pieces

`ComicCoverBurst(number, …)`: The text of the star on a `ComicCover` or a `ComicSplash`.

- `String number`: The number, or another very short text.
- `String? over`: A text above the number.
- `String? under`: A text below the number.

`ComicPanelFill`: `plain`, `inset`, `dots`, `currentUserDots`, `lamp`

`ComicSpeaker`: `narrator`, `fact`, `currentUser`, `group`, `plain`

`ComicSplashLayout`: `titleLow`, `titleHigh`

`ComicTierLayout`: `pairs`, `strip`, `stack`
