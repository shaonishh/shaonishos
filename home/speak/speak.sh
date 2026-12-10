set -u
RT="${XDG_RUNTIME_DIR:-/tmp}/speak"
SOCK="$RT/mpv.sock"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/speak"

mode="${1:-clipboard}"
case "$mode" in
  clipboard) text="$(wl-paste -n -t text 2>/dev/null || true)" ;;
  primary)   text="$(wl-paste -p -n -t text 2>/dev/null || true)" ;;
  file)
    [ -r "${2:-}" ] || { notify-send "Speak" "Cannot read file"; exit 1; }
    text="$(cat -- "$2")" ;;
  *) echo "usage: speak [clipboard|primary|file PATH]" >&2; exit 2 ;;
esac

if [ -z "${text//[[:space:]]/}" ]; then
  notify-send "Speak" "Nothing to read"
  exit 0
fi

speak-ctl stop
mkdir -p "$RT" "$STATE"
echo $$ > "$RT/producer.pid"
speed="$(cat "$STATE/speed" 2>/dev/null || echo 1.0)"

mpv --no-config --load-scripts=no --no-video --no-terminal --idle=yes \
    --force-window=no --audio-display=no \
    --input-ipc-server="$SOCK" --speed="$speed" &
mpv_pid=$!
echo "$mpv_pid" > "$RT/mpv.pid"
for _ in $(seq 1 50); do [ -S "$SOCK" ] && break; sleep 0.1; done

send() { printf '%s\n' "$1" | socat -t0.3 - "UNIX-CONNECT:$SOCK" 2>/dev/null; }
getprop() {
  send "{\"command\":[\"get_property\",\"$1\"]}" |
    jq -r 'select(.error=="success") | .data' 2>/dev/null | head -n1
}

chunks() {
  sed -E 's#https?://[^[:space:]]+# link #g; s/[`*#>|]+//g' |
  awk '
    BEGIN { RS = ""; ORS = "\0"; n = 0 }
    {
      gsub(/[ \t]*\n[ \t]*/, " ")
      m = split($0, w, / +/)
      buf = ""
      for (i = 1; i <= m; i++) {
        if (w[i] == "") continue
        buf = (buf == "") ? w[i] : buf " " w[i]
        min = (n == 0) ? 80 : 220
        if ((length(buf) >= min && w[i] ~ /[.!?][")\]]*$/) || length(buf) >= 600) {
          print buf; buf = ""; n++
        }
      }
      if (buf != "") { print buf; n++ }
    }'
}

q=0
while IFS= read -r -d '' chunk; do
  while :; do
    kill -0 "$mpv_pid" 2>/dev/null || exit 0
    pos="$(getprop playlist-pos)"
    case "$pos" in ''|*[!0-9-]*) pos=0 ;; esac
    [ "$pos" -lt 0 ] && pos=0
    [ $((q - pos)) -le 3 ] && break
    sleep 1
  done
  j=1
  while [ "$j" -le "$pos" ]; do rm -f "$RT/$(printf 'c%05d.wav' "$j")"; j=$((j + 1)); done

  f="$RT/$(printf 'c%05d.wav' $((q + 1)))"
  if printf '%s' "$chunk" | piper -m "$SPEAK_VOICE" -c "$SPEAK_VOICE.json" -f "$f" >/dev/null 2>&1; then
    q=$((q + 1))
    send "{\"command\":[\"loadfile\",\"$f\",\"append-play\"]}" >/dev/null
  fi
done < <(printf '%s\n' "$text" | chunks)

if [ "$q" -eq 0 ]; then
  notify-send "Speak" "Synthesis failed"
  speak-ctl stop
  exit 1
fi

# wait for playback to finish, then clean up
while sleep 1; do
  kill -0 "$mpv_pid" 2>/dev/null || exit 0
  [ "$(getprop idle-active)" = "true" ] && break
done
send '{"command":["quit"]}' >/dev/null
rm -rf "$RT"
