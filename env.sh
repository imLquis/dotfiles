#!/bin/bash
# Keeps the monitor names and ids in .env out of git. OmniWM writes them into
# omniwm/settings.luau itself, so git swaps them on the way in and out:
#   env.sh setup    turn the swap on for this clone (once, after creating .env)
#   env.sh clean    real values -> placeholders, when git stores the file
#   env.sh smudge   placeholders -> real values, when git writes the file
# Placeholders: "Monitor 1" and 00000000-0000-4000-8000-000000000001, and so on.
cd "$(dirname "$0")" || exit 1

case "$1" in
  setup)
    [ -r .env ] || { echo "env.sh: create .env first (see .env.example)" >&2; exit 1; }
    git config filter.env.clean "./env.sh clean"
    git config filter.env.smudge "./env.sh smudge"
    git config filter.env.required true   # refuse to add the file if the swap fails
    exit ;;
  clean|smudge) ;;
  *) echo "usage: env.sh setup|clean|smudge" >&2; exit 2 ;;
esac

if [ ! -r .env ]; then
  [ "$1" = smudge ] && exec cat
  echo "env.sh: no .env, so private values can't be removed" >&2; exit 1
fi
set -a; . ./.env; set +a

exec perl -pe '
  BEGIN {
    $mode = shift @ARGV;
    for my $n (1 .. 9) {
      my ($name, $id) = @ENV{"MONITOR_${n}_NAME", "MONITOR_${n}_ID"};
      push @pairs, ["\"$name\"", "\"Monitor $n\""] if length $name;
      push @pairs, ["\"$id\"", sprintf("\"00000000-0000-4000-8000-%012d\"", $n)] if length $id;
    }
    @pairs = map { [reverse @$_] } @pairs if $mode eq "smudge";
    %to = map { @$_ } @pairs;
    $from = @pairs ? join("|", map { quotemeta $_->[0] } @pairs) : "(?!)";
  }
  s/($from)/$to{$1}/g;
' "$1"
