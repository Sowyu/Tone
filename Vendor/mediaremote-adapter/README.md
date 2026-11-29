Vendored from https://github.com/ungive/mediaremote-adapter at tag v0.7.7 (commit e3ff5021eb0875858bd05f48d2e9ba2e962d1cf6).
Only the framework sources, the public header and `bin/mediaremote-adapter.pl` are included.
One local change: `stream --no-diff` writes stdout from its own thread and keeps only the newest line (`printOutLatest` in `src/utility/helpers.m`), so a stalled reader can't back up the MediaRemote queue. `scripts/check-adapter.sh` tests it.
Licensed under the BSD 3-Clause License in `mediaremote-adapter-LICENSE.txt`, which ships inside Tone.app.
