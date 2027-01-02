# Player controls in Northern Lights

Player controls are what people press to play a video or a sound: play and pause, a line to move along, steps back and on, speed, loudness, subtitles, chapters and the whole window. They play nothing themselves. Your app gives them the position of its player, such as video_player, media_kit or just_audio, and does what people ask for.

**Use them** over a film, a lecture or a recorded meeting, and for a podcast or a song.

**Use instead:**

- [Sound bars](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/northern_lights.md) for a short voice message, whose loudness shows where somebody speaks.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/northern_lights.md) for a picture.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Watch a recording

Not in Northern Lights: only Minimal has them so far. Put a button that plays beside sound bars or a slider.

## Shared behaviour

- **Mouse and touch.** A click on the picture plays or pauses, and a double click fills the window. A tap shows or hides the controls, and two taps at the left or right go ten seconds back or on.
- **Keyboard and focus.** After a click, or with Tab, the keys are those of players in a browser: Space or K plays, the left and right arrows go five seconds and J and L ten, the up and down arrows change the loudness, M mutes, C shows subtitles, F fills the window, and 0 to 9 go to a tenth of the film. What a key did is shown for a moment.
- **Screen readers.** The player has a name, the line says the position and the length, and what a key did is said. The controls stay while a screen reader is on.
- **Motion.** With Reduce Motion the controls come and go at once.
- **Direction and type.** The line runs from left to right in every language, as in other players. Large text moves what has no room into one menu. Subtitles grow with the text.
