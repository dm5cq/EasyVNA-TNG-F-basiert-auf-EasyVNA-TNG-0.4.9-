#!/bin/sh
# EasyVNA-TNG-F: builds size-test images for the NanoVNA-F bootloader (see SIZETEST_KB in main.c).
# Each file is exactly N KB and shows "OK" if the bootloader wrote all of it, "CUT OFF" if not.
# If the stock firmware starts instead, the bootloader refused the file as too large.
#   sh tools/sizetest.sh 152 156 160 168 176      -> build/sizetest/SIZETEST-<N>KB.bin
# GPL v3 or later.
set -e
CC=arm-none-eabi-gcc
CFLAGS="-mcpu=cortex-m3 -mthumb -mfloat-abi=soft -Os -ffunction-sections -fdata-sections -fno-strict-aliasing -std=gnu11 -I. -Iboard -DDT_FV2_REVC -DDT_F1"
SRCS="main.c core.c gfx.c ui.c usb.c shell.c fonts.c board/hw.c board/rf_f1.c board/si5351_f.c board/aic3204_f.c board/fastmath_f1.c board/startup.c"
LD="-T board/link_f1_sizetest.ld -nostartfiles -Wl,--gc-sections -specs=nano.specs -specs=nosys.specs"
mkdir -p build/sizetest
for KB in "$@"; do
  T=$((KB * 1024))
  PAD=4
  for try in 1 2 3; do
    $CC $CFLAGS -DSIZETEST_KB=$KB -DSIZETEST_PAD=$PAD $LD -o build/sizetest/t.elf $SRCS -lm
    arm-none-eabi-objcopy -O binary build/sizetest/t.elf build/sizetest/t.bin
    N=$(stat -c %s build/sizetest/t.bin)
    [ $((N + 4)) -eq $T ] && break
    PAD=$((PAD + T - 4 - N))
  done
  [ $((N + 4)) -eq $T ] || { echo "could not hit $T bytes"; exit 1; }
  python3 - build/sizetest/t.bin build/sizetest/SIZETEST-${KB}KB.bin <<'PY'
import struct, sys
d = open(sys.argv[1], 'rb').read()
s = 0x5A5A5A5A
for (w,) in struct.iter_unpack('<I', d):
    s = ((s << 5 | s >> 27) & 0xFFFFFFFF) ^ w
open(sys.argv[2], 'wb').write(d + struct.pack('<I', s))
PY
  echo "SIZETEST-${KB}KB.bin  $(stat -c %s build/sizetest/SIZETEST-${KB}KB.bin) bytes"
done
rm -f build/sizetest/t.elf build/sizetest/t.bin
