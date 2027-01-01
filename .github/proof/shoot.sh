#!/bin/bash
# Starts an app for one scene after the other on a screen of its own and photographs it.
out="$GITHUB_WORKSPACE/pictures"; mkdir -p "$out"; log="$out/log.txt"; touch "$log"; export PROOF_LOG="$log"
export DISPLAY=:99; Xvfb :99 -screen 0 1400x900x24 & sleep 2
. /etc/os-release; echo "== $PRETTY_NAME" | tee -a "$log"
glxinfo -B 2>/dev/null | grep -iE "renderer|version string|OpenGL ES" | sed 's/^/== /' | tee -a "$log"
shot() { # app, scene, name
  local n; n=$(grep -c READY "$log"); PROOF="$2" "$1" 2> "$out/stderr.txt" > /dev/null & local p=$!
  for _ in $(seq 1 180); do [ "$(grep -c READY "$log")" -gt "$n" ] && break; kill -0 $p 2>/dev/null || { echo "== it ended" | tee -a "$log"; break; }; sleep .5; done
  head -12 "$out/stderr.txt" | sed 's/^/stderr /' | tee -a "$log"
  import -window root "$out/$3.png"; kill $p 2>/dev/null; wait $p 2>/dev/null; sleep 1
}
g="$GITHUB_WORKSPACE/packages/liquid_glass_design_ui/example/build/linux/x64/release/bundle/liquid_glass_design_ui_example"
s="$GITHUB_WORKSPACE/site/study/liquid_glass_design_ui/build/linux/x64/release/bundle/stint_liquid_glass_design"
for scene in buttons menu context sheet bar scroll; do for b in light dark; do shot "$g" "$scene,$b,desktop" "linux_${scene}_$b"; done; done
shot "$g" buttons,light,mobile linux_mobile_light
shot "$s" "page=today&theme=light" linux_stint_today_light
shot "$s" "page=tasks&theme=dark" linux_stint_tasks_dark
shot "$s" "page=chat&theme=light" linux_stint_chat_light
exit 0
