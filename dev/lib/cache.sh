# The folder outside the repository that every worktree and session of this
# machine shares: the downloads, the store of bakes, the locks, the --jit
# cache and the records of the measures. FLIGHT_CACHE, by default
# ~/Projects/.cache/flight-break; tools/lib/common.cul's CACHE for the
# culebra side, the same (tests/dev/test_cache.cul). Sourced by the shell
# scripts and the justfile.
FLIGHT_CACHE=${FLIGHT_CACHE:-$HOME/Projects/.cache/flight-break}
