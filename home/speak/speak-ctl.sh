set -u
RT="${XDG_RUNTIME_DIR:-/tmp}/speak"
SOCK="$RT/mpv.sock"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/speak"
mkdir -p "$STATE"

send() {
  [ -S "$SOCK" ] && printf '%s\n' "$1" | socat -t0.2 - "UNIX-CONNECT:$SOCK" >/dev/null 2>&1
  return 0
}
clamp() { awk -v v="$1" 'BEGIN { if (v+0 < 0.5) v = 0.5; if (v+0 > 3) v = 3; printf "%.2f", v }'; }
current() { cat "$STATE/speed" 2>/dev/null || echo 1.0; }
setspeed() {
  v="$(clamp "$1")"
  echo "$v" > "$STATE/speed"
  send "{\"command\":[\"set_property\",\"speed\",$v]}"
  notify-send -t 1500 "Speak speed" "${v}x"
}
killpid() {
  [ -r "/proc/$1/cmdline" ] || return 0
  tr '\0' ' ' < "/proc/$1/cmdline" | grep -q "$2" || return 0
  pkill -P "$1" 2>/dev/null
  kill "$1" 2>/dev/null
  return 0
}

case "${1:-}" in
  toggle) send '{"command":["cycle","pause"]}' ;;
  next) send '{"command":["playlist-next"]}' ;;
  stop)
    [ -f "$RT/producer.pid" ] && killpid "$(cat "$RT/producer.pid")" speak
    [ -f "$RT/mpv.pid" ] && killpid "$(cat "$RT/mpv.pid")" mpv
    rm -rf "$RT"
    exit 0 ;;
  speed)  setspeed "${2:-1.0}" ;;
  faster) setspeed "$(awk -v c="$(current)" 'BEGIN { print c + 0.1 }')" ;;
  slower) setspeed "$(awk -v c="$(current)" 'BEGIN { print c - 0.1 }')" ;;
  panel)
    exec yad --title="Speak" --width=620 --buttons-layout=spread \
      --text="Read-aloud controls" \
      --button="Pause / Resume:speak-ctl toggle" \
      --button="Stop:speak-ctl stop" \
      --button="Skip:speak-ctl next" \
      --button="Slower:speak-ctl slower" \
      --button="Faster:speak-ctl faster" \
      --button="0.75x:speak-ctl speed 0.75" \
      --button="1x:speak-ctl speed 1.0" \
      --button="1.25x:speak-ctl speed 1.25" \
      --button="1.5x:speak-ctl speed 1.5" \
      --button="2x:speak-ctl speed 2.0" \
      --button="Close:0" ;;
  *) echo "usage: speak-ctl toggle|stop|next|speed N|faster|slower|panel" >&2; exit 2 ;;
esac
