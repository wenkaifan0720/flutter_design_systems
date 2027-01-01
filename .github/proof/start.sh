#!/bin/bash
# The same on Linux, on a screen of its own: each kind of start three times, then films of what is opened at once.
out="$GITHUB_WORKSPACE/pictures"; mkdir -p "$out"; log="$out/log.txt"; touch "$log"; export PROOF_LOG="$log"
export DISPLAY=:99; Xvfb :99 -screen 0 1400x900x24 & sleep 2
. /etc/os-release; echo "== $PRETTY_NAME" | tee -a "$log"
glxinfo -B 2>/dev/null | grep -iE "renderer|version string|OpenGL ES" | sed 's/^/== /' | tee -a "$log"
g="$GITHUB_WORKSPACE/packages/liquid_glass_design_ui/example/build/linux/x64/release/bundle/liquid_glass_design_ui_example"
look() { # scene, name, first, at, film
  export PROOF="$1" PROOF_NAME="$2" PROOF_AT="$4"; if [ -n "$3" ]; then export PROOF_FIRST="$3"; else unset PROOF_FIRST; fi
  local f=''; if [ -n "$5" ]; then ffmpeg -loglevel error -f x11grab -framerate 25 -video_size 900x740 -i :99 -t 7 -vf mpdecimate=hi=1:lo=1:frac=0 -fps_mode vfr -q:v 3 "$out/$5_%04d.jpg" & f=$!; fi
  echo "$(date +%s%3N) $2: START" >> "$log"; "$g" 2> "$out/stderr.txt" > /dev/null & local p=$!
  sleep 7; if kill -0 $p 2>/dev/null; then echo "0 $2: CPU $(ps -o cputimes= -p $p) s" >> "$log"; else echo "0 $2: ENDED" >> "$log"; fi
  kill $p 2>/dev/null; wait $p 2>/dev/null; [ -n "$f" ] && wait $f; sleep 1
}
look empty,light,desktop warm '' 2500 ''
for _ in 1 2 3; do
  look empty,light,desktop empty '' 2500 ''
  look buttons,light,desktop 'page, all first' '' 2500 ''
  look buttons,light,desktop 'page, as on a Mac' blur 2500 ''
  look words,light,desktop 'words, all first' '' 2500 ''
  look words,light,desktop 'words, as on a Mac' blur 2500 ''
done
for scene in menu popover switch; do look $scene,light,desktop "$scene at once, as on a Mac" blur 100 "${scene}_light"; done
look menu,light,desktop 'menu at once, all first' '' 100 menu_before
cat "$log"; exit 0
