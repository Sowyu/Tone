#!/bin/sh
# Fails if the Now Playing adapter's memory grows while its stdout reader is stalled.
# The adapter used to block its MediaRemote queue on stdout, and MediaRemote then
# queued notifications onto it without limit. Needs a logged-in session (MediaRemote).
#   scripts/check-adapter.sh
set -eu
cd "$(dirname "$0")/.."
OUT=build/check-adapter
VENDOR=Vendor/mediaremote-adapter
FW=$OUT/MediaRemoteAdapter.framework
mkdir -p "$FW"
clang -fobjc-arc -dynamiclib -O2 -w -I$VENDOR/src -I$VENDOR/include $(find $VENDOR/src -name '*.m') \
    -framework Foundation -framework AppKit -framework UniformTypeIdentifiers -framework ImageIO \
    -o "$FW/MediaRemoteAdapter"
swiftc -O scripts/check-adapter-player.swift -o $OUT/player

ADAPTER=
PLAYER=
SINK=
cleanup() { kill $ADAPTER $PLAYER $SINK 2>/dev/null || true; }
trap cleanup EXIT

# The adapter writes into a pipe that is never read, so stdout fills after a few lines.
/usr/bin/perl $VENDOR/bin/mediaremote-adapter.pl "$PWD/$FW" stream --no-diff --debounce=50 2>/dev/null \
    | sleep 60 &
SINK=$!
sleep 1
ADAPTER=$(pgrep -n -f "mediaremote-adapter.pl $PWD/$FW")
$OUT/player 30 &
PLAYER=$!
sleep 30
# Each queued MediaRemote message holds an MRPlayerPath. A draining queue keeps a handful;
# the stalled queue had 2,600 after 40 seconds.
PATHS=$(heap "$ADAPTER" 2>/dev/null | awk '$4 == "MRPlayerPath" { print $1; exit }')
PATHS=${PATHS:-0}
echo "MRPlayerPath objects after 30 s with a stalled reader: $PATHS"
[ "$PATHS" -lt 200 ] || { echo "Adapter queue is backing up behind stdout." >&2; exit 1; }

# The adapter still reports the player when stdout is read.
kill $ADAPTER; ADAPTER=
/usr/bin/perl $VENDOR/bin/mediaremote-adapter.pl "$PWD/$FW" stream --no-diff --debounce=50 2>/dev/null \
    > $OUT/stream.txt &
ADAPTER=$!
$OUT/player 3
sleep 1
grep -q '"title":"Track ' $OUT/stream.txt || { echo "Adapter printed no Now Playing updates." >&2; exit 1; }
echo "check-adapter passed"
