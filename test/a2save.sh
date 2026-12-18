#!/bin/bash
# The Apple II save formats (HiRes and Double HiRes, colour and black & white, LoRes, Print
# Shop graphics and Print Shop IIgs full panels): screens
# saved in the emulator, each file compared byte for byte with test/check_a2save.py's
# model of them, made from the same screen saved as $C1.
cd "$(dirname "$0")/.."
[ -f build/fixtures/S320.c1 ] || ./test/fixtures.sh > /dev/null
python3 -I test/make_apple.py build/fixtures/apple build/fixtures > /dev/null
python3 -I test/make_newfmt.py build/fixtures > /dev/null
python3 -I test/check_a2save.py commands > build/a2save.test
COMMANDS=build/a2save.test RUN_SECONDS="${RUN_SECONDS:-9000}" DUMP_EVERY=100 ./test/run.sh > /dev/null
python3 -I test/check_a2save.py
