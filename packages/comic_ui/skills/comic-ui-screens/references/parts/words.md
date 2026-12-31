# Words

## `ComicSpeech`

A person and what they say.

`ComicSpeech(…)`

- `required ComicPerson person`: The picture of the person.
- `String? text`: What the person says.
- `String? author`: The name of the person.
- `bool fill = false`: Whether the balloon is as wide as the row, and not only as its text.
- `Widget? child`: Something below the text in the balloon.
- `int? rating`: The stars of a review, from 0 to 5.
- `String? when`: The date of a review.

Has to be true: `rating == null || (rating >= 0 && rating <= 5)`.

## `ComicBalloon`

A balloon alone.

`ComicBalloon(words, …)`

- `Widget? words`: The text.
- `Widget? by`: Who says it, in a small text below.
- `ComicTail tail = ComicTail.bottomStart`: Where the tail is.
- `double? tailAt`: The tail's place along its edge, from 0 to 1; the usual one when null.
- `bool? reserveTailSpace`: Whether the tail counts in the balloon's size.
- `bool fill = false`: Whether it is as wide as its column.
- `bool small = false`: Whether it is smaller.
- `ComicBalloonForm? form`: The form.
- `Widget? child`: Something below the text, such as stars.

## `ComicCaption`

The narrator's box.

`ComicCaption(words, …)`

- `Widget words`: The text.
- `Widget? icon`: An icon before the text.
- `ComicSpeaker tone = ComicSpeaker.narrator`: Its colour.
- `bool free = false`: Whether it has an outline on all sides.
- `bool tight = false`: Whether it is smaller, for a small panel.
- `double? textStart`: The distance from the start of the caption to its text, to align it with something; that of its padding when null.

## `ComicBurst`

A figure that shouts.

`ComicBurst(…)`

- `required String number`: The number, or another very short text.
- `String? over`: A text above the number.
- `String? under`: A text below the number.
- `bool large = false`: Whether the text is larger, for the top of a page.
- `double? width`: The width; when null, it depends on `large` and the window.
- `double? height`: The height; when null, it depends on `large` and the window.
- `double? wordSize`: The text size of `over` and `under`, in logical pixels.
- `double? numberSize`: The text size of the number, in logical pixels.
- `double tilt = -8`: How far it is turned, in degrees.
- `int seed = 3`: Changes the random shape.
- `int points = 14`: The number of points.
- `double spikiness = .28`: How deep the gaps between the points are, as a share of the radius. 0 makes it round.

## `ComicPerson`

A person's picture or letters in a ring.

`ComicPerson(…)`

- `String? initials`: The initials, without a picture.
- `Widget? portrait`: A drawing of the person, when there is no `image`.
- `ImageProvider<Object>? image`: The picture.
- `bool isCurrentUser = false`: Whether it is the current user.
- `bool out = false`: Whether the person isn't there, such as somebody who declined.
- `double size = 36`: The width and height, before the user's text size.
- `String? semanticLabel`: The person's name for a screen reader.
- `int fillIndex = 0`: Which of three backgrounds the initials have, from 0.

`ComicPerson.seeded(…)`: The initials of `name`, which is also the name for a screen reader. Also takes `String name`. Without `initials`, `portrait`, `image`, `semanticLabel`, `fillIndex`.

## Its pieces

`ComicBalloonForm`: `rounded`, `oval`, `cloud`, `jagged`

`ComicSpeaker`: `narrator`, `fact`, `currentUser`, `group`, `plain`

`ComicTail`: `bottomStart`, `bottomEnd`, `side`, `top`, `none`
