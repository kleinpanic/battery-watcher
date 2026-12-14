#!/bin/sh
# Regression check: a discharge reading that rebounds just above a threshold
# (fuel-gauge noise) must not re-fire that threshold's notification, while a
# charging reset must re-arm it. Exactly two notifications are expected for
# the sequence below: the first 25% crossing and the post-reset crossing.
# Run from the repository root: sh tests/test_hysteresis.sh
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

gcc -Wall -Wextra -O2 -I./include -c -Dmain=bw_main src/main.c -o bw-main.o
gcc -Wall -Wextra -O2 -I./include -o bw-hysteresis-test \
    tests/test_hysteresis.c bw-main.o

OUT=$(BATTERY_NOTIFY_CMD=/bin/echo ./bw-hysteresis-test 2>/dev/null || true)
rm -f bw-hysteresis-test bw-main.o

NOTICES=$(printf '%s\n' "$OUT" | grep -c 'Battery at' || true)
if [ "$NOTICES" -eq 2 ]; then
    echo "PASS (2 notifications: crossing + post-reset re-arm)"
    exit 0
fi

echo "FAIL (expected 2 notifications, got $NOTICES)"
exit 1
