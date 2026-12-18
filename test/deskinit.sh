#!/bin/bash
# Save as Desktop background image INIT (docs/superconvert-formats-extra.md 2): a 320 and a
# 640 mode screen saved, each file checked as an OMF load file holding MegaconvertGS's own
# INIT code and the packed desktop message. And the one-step desktop background in the
# standard 640 colours (save 41) with each dithering and size, its message compared byte for
# byte with test/check_a2save.py's model.
cd "$(dirname "$0")/.."
[ -f build/fixtures/S320.c1 ] || ./test/fixtures.sh > /dev/null
python3 -I test/make_apple.py build/fixtures/apple build/fixtures > /dev/null
COMMANDS=test/deskinit.test RUN_SECONDS=900 DUMP_EVERY=50 ./test/run.sh > /dev/null
python3 -I test/check_deskinit.py
