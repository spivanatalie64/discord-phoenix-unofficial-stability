#!/bin/sh
# Launcher for discord-phoenix-unofficial-stability.
#
# The Phoenix host resolves its libraries and CEF runtime relative to its own
# path (RUNPATH $ORIGIN/../lib/discord-phoenix), so this has to exec the real
# binary in /opt instead of being a symlink to it. Every argument is forwarded
# untouched: discord:// URLs, --share-text/--share-files from Send To, and the
# hand-off to an already-running instance all rely on it.
#
# Variables are only defaulted, never forced, so a user export still wins.

# Cap the glibc arena count. The host is a ~50-thread Rust process (CEF,
# media engine, voice); its own diagnostics dump showed malloc_os_bytes 88 MB
# with malloc_free_bytes 74 MB, i.e. glibc was keeping ~84% of the host heap
# as free-but-retained arenas. That feeds the app's memory-pressure pruning
# and perf-run.json has an oom_kills entry. Two arenas is enough for the
# allocator to stay lock-free between the UI and libdiscord threads.
: "${MALLOC_ARENA_MAX:=2}"
export MALLOC_ARENA_MAX

exec /opt/discord-phoenix/bin/discord-phoenix "$@"
