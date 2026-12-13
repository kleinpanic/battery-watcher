#!/bin/sh
# Regression check: every tunable (thresholds, poll interval, paths) lives in
# include/config.h, so editing that header must make the next `make` rebuild
# the binary instead of reusing a stale one built from the old config.
# Run from the repository root: sh tests/test_makefile_deps.sh
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

# Make sure the binary exists and is up to date first.
make >/dev/null 2>&1

# Simulate a config edit.
touch include/config.h

OUT=$(make 2>&1)

if printf '%s\n' "$OUT" | grep -q -- '-o battery-watcher'; then
    echo "PASS (header change triggered a rebuild)"
    exit 0
fi

echo "FAIL (make reused a stale binary after include/config.h changed)"
exit 1
