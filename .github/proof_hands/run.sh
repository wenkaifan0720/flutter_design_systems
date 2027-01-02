#!/bin/bash
# run.sh <menus|menukeys|over|one|bar|lists|drags|front|ring|behind|search|ask|rows|pages|moves|looks> [rehearse]: one part, which ends by itself after three minutes whatever happens. What was done
# is in out/<part>/events.txt, what the controls did in acts.txt, both by the same clock. It takes the mouse and the keyboard, so it runs on
# GitHub's machine alone; a rehearsal posts nothing and runs anywhere. AS names the folder, where a part runs more than once.
cd "$(dirname "$0")" || exit 9
if [[ "${2:-}" != rehearse && "${GITHUB_ACTIONS:-}" != true ]]; then
  echo "only on GitHub's machine, or as a rehearsal"
  exit 9
fi
case "${1:-}" in check | menus | menukeys | over | one | bar | lists | drags | front | ring | behind | search | ask | rows | pages | moves | looks) ;; *)
  echo "no such part"
  exit 9
  ;;
esac
o="$PWD/out/${2:+rehearsed_}${AS:-$1}"
mkdir -p "$o"
./driver "$1" "$o" ${2:+rehearse} >"$o/said.txt" 2>&1 &
d=$!
for _ in $(seq 1 900); do
  sleep 0.2
  kill -0 $d 2>/dev/null || break
done
if kill -0 $d 2>/dev/null; then
  echo "ENDED BY THE CLOCK" >>"$o/said.txt"
  kill -TERM $d
fi
wait $d
rc=$?
echo "$1 ended with $rc" >>"$o/said.txt"
tail -3 "$o/said.txt"
exit $rc
