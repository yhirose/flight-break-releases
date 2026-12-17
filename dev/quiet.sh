#!/usr/bin/env bash
# Say whether the machine is quiet: the CPU time used over the next
# FLIGHT_HEAVY_QUIET_SECS seconds (default 3; 1 or more for macOS's iostat) is
# under FLIGHT_HEAVY_QUIET_BUSY percent (default 30) of all the cores. A timing
# (fps, the cost of a step, the --jit translation) is spoiled by work the locks
# do not see, such as a build that did not ask for them. dev/heavy.sh --quiet
# asks this with both locks held, just before the job.
#
#   dev/quiet.sh             print "N% busy, the limit L%"; exit 0 if quiet, 1 if not
#   dev/quiet.sh --busiest   print the busiest processes
#
# The share of the CPU, not the load average: the load counts the threads that
# wait, and a desktop's many threads keep a Mac's near 5 while its CPU is 80%
# idle; it also lags a finished job by about a minute. Linux's comes
# from /proc/stat, macOS's from iostat (its second line, the interval's).
#
# FLIGHT_HEAVY_BUSY_FILE, when set, names a file whose first word is the
# percent to use instead of measuring, read once the seconds have passed (the
# tests set it this way).

set -euo pipefail

limit=${FLIGHT_HEAVY_QUIET_BUSY:-30}
secs=${FLIGHT_HEAVY_QUIET_SECS:-3}

busy() {
  if [ -n "${FLIGHT_HEAVY_BUSY_FILE:-}" ]; then
    sleep "$secs"
    awk '{ print $1; exit }' "$FLIGHT_HEAVY_BUSY_FILE"
  elif [ -r /proc/stat ]; then
    # its first line, "cpu user nice system idle iowait irq softirq steal ...",
    # twice: idle and iowait are the time not used (guest is in user already).
    # Only the differences are printed, since an awk such as mawk may print a
    # count past 2^31 in its exponent form.
    { head -1 /proc/stat; sleep "$secs"; head -1 /proc/stat; } | awk '
      { t[NR] = $2 + $3 + $4 + $5 + $6 + $7 + $8 + $9; i[NR] = $5 + $6 }
      END { d = t[2] - t[1]; printf "%d\n", (d > 0 ? 100 * (d - (i[2] - i[1])) / d + 0.5 : 0) }'
  else
    # " us sy id  1m  5m 15m": the idle percent is the third
    iostat -n 0 -c 2 -w "$secs" | awk 'END { print 100 - $3 }'
  fi
}

case "${1:-}" in
  '') ;;
  --busiest)
    # head closes the pipe early, which pipefail would turn into sort's 141
    ps -Ao pcpu=,pid=,comm= | sort -rn | head -5 || true
    exit 0
    ;;
  *) sed -n '9,10p' "$0" >&2; exit 2 ;;
esac
b=$(busy)
echo "$b% busy, the limit $limit%"
awk -v b="$b" -v max="$limit" 'BEGIN { exit !(b < max) }'
