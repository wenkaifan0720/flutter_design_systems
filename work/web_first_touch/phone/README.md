# The page for a phone

It asks one thing: how many programs an iPhone can make at a time before it takes the page's graphics away or throws the page out. Until that is known the
layer makes 4 at a time on a phone, 8 elsewhere.

1. Build case d and serve it (see the README above), then `node tools/record.mjs 'http://127.0.0.1:9011/d/?stint=liquid_glass&theme=day' phone/www/programs.json`.
   The list holds the engine's own texts, so it is not in the repository.
2. `python3 phone/serve.py 9371` shows `phone/www` to every device on the same network. Stop it when the test is over.
3. On the phone open `http://<this machine's address>:9371/` in Safari and press the button. It takes about three minutes and installs nothing. If the page
   reloads, press the button again: it goes on where it was. The result comes back by itself into `phone/results.txt`; it is on the page as well.

It makes 40 programs in fifteen rounds: 1, 2, 4, 8 and 19 at a time, three times over. How to read a line:

- `PAGE RELOADED` or `CONTEXT LOST` at a number: that many is too many. Take half of the largest number that never did either.
- `longest stop` is how long the page stood still. With programs made beside the page it should stay near 20 ms at every number. If it doesn't, the phone
  makes them on the page's own thread and the layer has less to give there.
- `first drawings` is what the graphics card itself makes of each program at its first use, all together, and the longest. That part no layer can move away:
  the warm-up does it one a frame while nobody touches the page.
- On a Mac's WebKit it took 4.3 to 8.9 s one at a time, 1.6 to 2.6 by fours and .9 to 1.6 by eights.
