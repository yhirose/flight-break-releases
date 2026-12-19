#!/usr/bin/env bash
# Run a heavy job (T2, T3, an AOT build) with no other heavy job on this
# machine at the same time, at low priority.
#
#   dev/heavy.sh [--quiet] <command> [args...]
#   dev/heavy.sh culebra dev/land.cul --sweep
#   dev/heavy.sh --want [note]    ask for the next turn (below)
#   dev/heavy.sh --unwant         take the request back
#   dev/heavy.sh --wanted         exit 0 and say who, if another worktree asked
#
# Every worktree and session shares one lock file, in the cache outside
# the repository (FLIGHT_HEAVY_LOCK overrides it). A job that finds the
# lock held says who holds it and waits its turn. The lock is the kernel's
# (flock on Linux, lockf on macOS), so it goes with the process that held
# it, however that process ends.
#
# The job also takes culebra's own heavy-lane lock (misc/one_at_a_time.sh in
# the culebra checkout, CULEBRA_DIR, default ~/Projects/culebra), so a culebra
# build and a heavy job of this repository never run together and spoil each
# other's timings. The order is fixed: this repository's lock, then culebra's.
# culebra's scripts never take this one, so a job that holds culebra's lock and
# then runs this script would invert the order and may wait forever. A machine
# without the culebra checkout skips that lock.
#
# A session that wants the lock next puts a mark ($lock.want, this worktree's
# top and a note) with --want and then runs its job. Every other job
# started through this script waits, before it queues for the lock, while a
# mark of another worktree is there, so the holder's next job (and anyone
# else's) lets the one that asked go first; the mark goes when the one that
# asked takes the lock. A holder that runs several jobs in a row under one
# lock can ask --wanted between them. A mark older than FLIGHT_HEAVY_WANT_MIN
# minutes (default 120) is stale and ignored. A job that already queued for
# the lock before the mark checks once more when it holds the locks, and lets
# the one that asked go first.
#
# A culebra build waiting for culebra's lock (one_at_a_time.sh --waiters) is
# let go first in the same way: a chain of this repository's jobs would hold it
# off for hours, and a build is minutes.
#
# A job that has to wait says who holds the lock, since when, and how long
# jobs like it took (the median of $lock.log, with the views of --only and the
# keys of a bake set aside).
#
# --quiet also waits until little of the CPU is in use (dev/quiet.sh): what a
# timing needs, as work outside the locks (a build that did not ask for them)
# spoils it. The job measures once it holds both locks (a few seconds), and asks
# too whether another worktree has put a mark since; either way it lets them
# go, waits FLIGHT_HEAVY_POLL seconds (default 5, also the poll of the wait
# above) and queues again. So the wait holds the locks only while it measures,
# the jobs of other sessions run meanwhile, and their marks go first. It gives
# up with status 75, naming the busiest processes, once the CPU in use has kept
# it from starting for FLIGHT_HEAVY_QUIET_WAIT seconds (default 900). The time
# starts again when it has let a mark go first, or when a job has run while it
# queued for the locks (an acquire line in $lock.log), as that use was the
# job's. Another --quiet job measuring under the locks writes no line, so two
# such jobs do not start each other's time again. A culebra build holding
# culebra's lock writes none either, so the time spent waiting for it counts.
# FLIGHT_HEAVY_CLOCK_FILE, when set, names a file that holds the seconds to
# count that time by instead of the clock (the tests set it this way, so that
# how slow their machine is does not make a job give up).
#
# Stop a job by its process group (Ctrl-C does). The pid in $who is the job's,
# under the lockf (or flock) processes that hold the locks.
#
# Every job leaves a line in $lock.log, shared by every worktree, when it takes
# the lock (and who runs it) and another when it lets go (run= pairs the two);
# the second is missing if this script itself was killed.
#
# A job under the lock may run another through this script (just boxes bakes
# this way, and may itself be run through it): the lock is the outer
# job's, so the inner one would wait for it forever. FLIGHT_HEAVY_HELD, set
# for the job, is the job's pid: while the lock is held and its holder is that
# pid, the inner one just runs. A process the job leaves behind, once the job
# has ended, takes the lock as any other.

set -euo pipefail
[ $# -gt 0 ] || { sed -n '2,10p' "$0" >&2; exit 2; }

# shellcheck source=lib/cache.sh
. "$(dirname "$0")/lib/cache.sh"
lock=${FLIGHT_HEAVY_LOCK:-$FLIGHT_CACHE/heavy.lock}
who="$lock.who"
want="$lock.want"
mkdir -p "$(dirname "$lock")"
touch "$lock"

# The mark's first line is the worktree that asked (its top, so a job run from
# a subdirectory is the same asker), the rest its note.
top=$(git rev-parse --show-toplevel 2> /dev/null || pwd -P)
mark_fresh() { [ -n "$(find "$want" -mmin "-${FLIGHT_HEAVY_WANT_MIN:-120}" 2> /dev/null)" ]; }
mark_is_mine() { [ "$(sed -n 1p "$want" 2> /dev/null)" = "$top" ]; }
other_wants() { mark_fresh && ! mark_is_mine; }
culebra_lock=${CULEBRA_DIR:-$HOME/Projects/culebra}/misc/one_at_a_time.sh
[ -x "$culebra_lock" ] || culebra_lock=
# an older culebra checkout's script takes --waiters for a command, under its lock
if [ -n "$culebra_lock" ] && grep -q -- '--waiters' "$culebra_lock"; then waiters=$culebra_lock; else waiters=; fi
build_waits() { [ -n "$waiters" ] && "$waiters" --waiters > /dev/null 2>&1; }
case "$1" in
  --want) printf '%s\n%s\n' "$top" "${2:-}" > "$want"; exit 0 ;;
  --unwant) mark_is_mine && rm -f "$want"; exit 0 ;;
  --wanted)
    if other_wants; then echo "heavy.sh: $(sed -n 1p "$want") asks for the next turn ($(sed -n 2p "$want"))"; exit 0; fi
    if build_waits; then echo "heavy.sh: a culebra build waits: $("$waiters" --waiters | head -1)"; exit 0; fi
    exit 1 ;;
esac
# A job draws at the level of detail and the frame FLIGHT_DETAIL and
# FLIGHT_FRAME name, empty when not set (render/profile.cul: the machine's
# own level, the standard's 960 x 540), as the justfile has them for its
# recipes: one started by hand would otherwise draw at the player's settings
# or the machine's screen (the fine's 1920 x 1080, at another supersample),
# and its numbers would not be what the same job gives through `just`.
export FLIGHT_DETAIL="${FLIGHT_DETAIL-}" FLIGHT_FRAME="${FLIGHT_FRAME-}"
quiet=
here=$(cd "$(dirname "$0")" && pwd)
if [ "$1" = --quiet ]; then quiet=$here/quiet.sh; shift; fi

# shellcheck source=lib/lock.sh
. "$(dirname "$0")/lib/lock.sh"

if [ -n "${FLIGHT_HEAVY_HELD:-}" ] && ! try &&
  [ "$(sed -n 's/.*(pid \([0-9]*\), since .*/\1/p' "$who" 2> /dev/null)" = "$FLIGHT_HEAVY_HELD" ]; then
  exec "$@"
fi

poll=${FLIGHT_HEAVY_POLL:-5}
quiet_wait=${FLIGHT_HEAVY_QUIET_WAIT:-900}

# How long jobs like the one in $who took: "usually N min (K runs)", or nothing.
usual() {
  awk -v who="$(cat "$who" 2> /dev/null)" '
    function norm(l) {
      sub(/ \(pid [0-9]+, since [^)]*\)$/, "", l)
      sub(/^[^:]*: /, "", l)
      gsub(/--only [^ ]+/, "--only V", l)
      gsub(/[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]+/, "K", l)
      return l
    }
    function secs(t,  d, y, m, era, yoe, doy) {
      split(substr(t, 1, 10), d, "-"); y = d[1] - (d[2] <= 2); m = d[2] + 0
      era = int(y / 400); yoe = y - era * 400
      doy = int((153 * (m + (m > 2 ? -3 : 9)) + 2) / 5) + d[3] - 1
      return (era * 146097 + yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy) * 86400 + \
        substr(t, 12, 2) * 3600 + substr(t, 15, 2) * 60 + substr(t, 18, 2)
    }
    BEGIN { want = norm(who) }
    $2 == "acquire" { l = $0; sub(/^[^ ]+ [^ ]+ [^ ]+ /, "", l); key[$3] = norm(l); at[$3] = secs($1) }
    $2 == "release" && ($3 in key) {
      if (key[$3] == want) d[++n] = secs($1) - at[$3]
      delete key[$3]
    }
    END {
      if (n < 2) exit
      for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (d[j] < d[i]) { t = d[i]; d[i] = d[j]; d[j] = t }
      printf "usually %d min (%d runs)", (d[int((n + 1) / 2)] + 30) / 60, n
    }' "$lock.log" 2> /dev/null || true
}
# A --quiet job that cannot start once it holds both locks writes here when it
# took them (seconds since the epoch) and why (busy and what dev/quiet.sh said,
# or want: another worktree's mark), and lets them go, so that the loop below
# waits and tries again.
busy="$lock.busy.$$"
trap 'rm -f "$busy"' EXIT
busy_since=
ran=
while :; do
  if other_wants; then
    busy_since=
    echo "heavy.sh: letting $(sed -n 1p "$want") go first ($(sed -n 2p "$want"))" >&2
    while other_wants; do sleep "$poll"; done
  fi
  if build_waits; then
    busy_since=
    echo "heavy.sh: letting a culebra build go first: $("$waiters" --waiters | head -1)" >&2
    while build_waits; do sleep "$poll"; done
  fi
  if ! try; then
    eta=$(usual)
    echo "heavy.sh: waiting for $(cat "$who" 2> /dev/null || echo 'another job')${eta:+; $eta}" >&2
  fi
  # Holding both locks (this repository's, then culebra's): with --quiet,
  # measure the CPU in use and check the marks once more; then note who has the
  # locks and run the job in this shell's place (exec, so the pid in $who is
  # the job's and a signal to it reaches the job). This script, which waits
  # outside the locks, notes when they were let go.
  rm -f "$busy"
  status=0
  CULEBRA_LOCK_LABEL="flight-break, $PWD: $*" \
    hold ${culebra_lock:+"$culebra_lock"} /bin/sh -c '
    who=$1 log=$2 run=$3 label=$4 want=$5 quiet=$6 dir=$7 busy=$8 heavy=$9
    shift 9
    held=$(if [ -n "${FLIGHT_HEAVY_CLOCK_FILE:-}" ]; then cat "$FLIGHT_HEAVY_CLOCK_FILE"; else date +%s; fi)
    # with the jobs the log has seen started, counted while no other can start
    ran=$(grep -c " acquire " "$log" 2> /dev/null || :)
    if [ -n "$quiet" ] && ! said=$("$quiet"); then echo "$held ${ran:-0} busy $said" > "$busy"; exit 75; fi
    # the marks last, just before the job: a mark put while the CPU was busy is
    # then always seen, since the CPU was measured first
    if "$heavy" --wanted > /dev/null; then echo "$held ${ran:-0} want" > "$busy"; exit 75; fi
    printf "%s (pid %s, since %s)\n" "$label" "$$" "$(date +%H:%M:%S)" > "$who"
    printf "%s acquire run=%s %s\n" "$(date "+%Y-%m-%dT%H:%M:%S")" "$run" "$label" >> "$log"
    [ "$(sed -n 1p "$want" 2> /dev/null)" = "$dir" ] && rm -f "$want"
    FLIGHT_HEAVY_HELD=$$ exec nice -n 10 "$@"
  ' heavy "$who" "$lock.log" "$$" "$PWD: $*" "$want" "$quiet" "$top" "$busy" "$here/heavy.sh" "$@" || status=$?
  [ -e "$busy" ] || break
  read -r held count why said < "$busy"
  rm -f "$busy"
  # A job that started since this one began to wait starts the time given up
  # again (a mark does at the top of the loop): the CPU it used was its own.
  # Both counts are taken under the locks, so a job that started before this
  # one queued for them is told from one it then waited for.
  if [ "$count" != "$ran" ]; then busy_since=; fi
  if [ "$why" = busy ]; then
    if [ -z "$busy_since" ]; then
      busy_since=$held
      ran=$count
      echo "heavy.sh: waiting, without the locks, for the machine to be quiet ($said)" >&2
    fi
    if [ $((held - busy_since)) -ge "$quiet_wait" ]; then
      printf 'heavy.sh: busy for %s s (%s); the busiest:\n%s\n' "$quiet_wait" "$said" "$("$quiet" --busiest)" >&2
      # a mark of this worktree would hold the others back for nothing
      mark_is_mine && rm -f "$want"
      exit 75
    fi
    sleep "$poll"
  fi
done
printf "%s release run=%s status=%s\n" "$(date "+%Y-%m-%dT%H:%M:%S")" "$$" "$status" >> "$lock.log"
exit "$status"
