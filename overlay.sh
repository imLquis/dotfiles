# Shared by grain/grain.sh and veil/veil.sh, which set:
#   DIR, NAME (binary), CMD (shell alias), OPT2 (second option), DEF1, DEF2 (defaults),
#   and valid2 (checks the second value; HINT2 says what is allowed).
# The last values are remembered in ~/.local/state/dotfiles/<name>.
BIN="$DIR/bin/$NAME"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/$NAME"
[ -x "$BIN" ] || "$DIR/build.sh" >/dev/null || exit 1

v1="" v2=""
[ -r "$STATE" ] && read -r v1 v2 < "$STATE"
v1=${v1:-$DEF1} v2=${v2:-$DEF2}

number() { [[ $1 =~ ^([0-9]+\.?[0-9]*|\.[0-9]+)$ ]]; }
fail() {
  echo "$CMD: $1" >&2
  echo "usage: $CMD [<value 0..1>|X] [<$OPT2>|X]   X = keep; also: on, off; nothing = toggle" >&2
  exit 2
}

# Start the new overlay before stopping the old one, so the screen doesn't flash.
start() {
  local old new
  old=$(pgrep -x "$NAME")
  nohup "$BIN" --opacity "$v1" "--$OPT2" "$v2" >/dev/null 2>&1 &
  new=$!
  sleep 0.4
  kill -0 "$new" 2>/dev/null || { echo "$CMD: overlay did not start" >&2; exit 1; }
  [ -z "$old" ] || kill $old 2>/dev/null
  echo "$CMD $v1, $OPT2 $v2"
}
stop() { pkill -x "$NAME"; echo "$CMD off"; }

[ $# -le 2 ] || fail "too many values"
case "$1" in
  "")  if pgrep -xq "$NAME"; then stop; else start; fi ;;
  on)  start ;;
  autostart) pgrep -xq "$NAME" || start ;;   # for the window manager: leaves a running one alone
  off) stop ;;
  *)
    a=${1/,/.} b=${2/,/.}          # 0,08 works too
    case "$a" in [xX]) a=$v1 ;; esac
    case "$b" in ""|[xX]) b=$v2 ;; esac
    number "$a" && awk "BEGIN { exit !($a <= 1) }" || fail "value must be 0..1"
    valid2 "$b" || fail "$OPT2 must be $HINT2"
    v1=$a v2=$b
    start
    mkdir -p "$(dirname "$STATE")" && echo "$v1 $v2" > "$STATE" ;;
esac
