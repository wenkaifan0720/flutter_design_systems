# Player controls

Player controls are what people press to play a video or a sound: play and pause, a line to move along, steps back and on, speed, loudness, subtitles, chapters and the whole window. They play nothing themselves. Your app gives them the position of its player, such as video_player, media_kit or just_audio, and does what people ask for.

**Use them** over a film, a lecture or a recorded meeting, and for a podcast or a song.

**Use instead:**

- [Sound bars](../sound-bars/) for a short voice message, whose loudness shows where somebody speaks.
- [Media with fallback](../media/) for a picture.

## Watch a recording

Play it and wait three seconds: the controls go away. Move the mouse, or tap, and they are back. Point at the line to see the time and the chapter there. Then press F: the picture fills the window of your app, here the preview. Escape leads back. This example runs a clock and plays nothing.

## Hear an episode

Go 30 seconds on, then make it faster. Press the length to see the time that is left. In a narrow place the line stands above the buttons.

## Shared behaviour

- **Mouse and touch.** A click on the picture plays or pauses, and a double click fills the window. A tap shows or hides the controls, and two taps at the left or right go ten seconds back or on.
- **Keyboard and focus.** After a click, or with Tab, the keys are those of players in a browser: Space or K plays, the left and right arrows go five seconds and J and L ten, the up and down arrows change the loudness, M mutes, C shows subtitles, F fills the window, and 0 to 9 go to a tenth of the film. What a key did is shown for a moment.
- **Screen readers.** The player has a name, the line says the position and the length, and what a key did is said. The controls stay while a screen reader is on.
- **Motion.** With Reduce Motion the controls come and go at once.
- **Direction and type.** The line runs from left to right in every language, as in other players. Large text moves what has no room into one menu. Subtitles grow with the text.
