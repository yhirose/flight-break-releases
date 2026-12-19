# Sourced by dev/heavy.sh and dev/integrate.sh: given $lock, the path of a lock
# file, it defines
#
#   try            succeeds if the lock is free (and takes nothing)
#   hold cmd...    runs cmd holding the lock, waiting its turn
#
# The lock is the kernel's (flock on Linux, lockf on macOS), so it goes with
# the process that held it, however that process ends.

if command -v flock > /dev/null; then
  try() { flock -n "$lock" true; }
  hold() { flock "$lock" "$@"; }
elif command -v lockf > /dev/null; then
  try() { lockf -k -t 0 "$lock" true 2> /dev/null; }
  hold() { lockf -k "$lock" "$@"; }
else
  echo "$(basename "$0"): needs flock (Linux) or lockf (macOS)" >&2
  exit 2
fi
