#!/bin/bash
# View full screen of pictures remapped with a palette for every line (the VIEW3200 test
# command, 600 frames each): no line's colour table late, and what MAME shows (its
# snapshots, taken during the views) each line in its own colours, as the "3200 color"
# file saved from the same picture holds them.
cd "$(dirname "$0")/.."
[ -f build/fixtures/S320.c1 ] || ./test/fixtures.sh > /dev/null
[ -f build/fixtures/true/PHOTO.PNG ] || python3 -I test/make_true.py build/fixtures/true > /dev/null
COMMANDS=test/view3200.test RUN_SECONDS=900 DUMP_EVERY=3 ./test/run.sh > /dev/null
python3 -I test/check_view3200.py
