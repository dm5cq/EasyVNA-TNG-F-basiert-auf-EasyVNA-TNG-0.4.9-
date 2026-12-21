#!/bin/sh
# EasyVNA-TNG-F: size-test images for the NanoVNA-F bootloader (see SIZETEST_KB in main.c).
# Each file is exactly N KB. On the device it shows whether all of it arrived unchanged, and if
# not, where the first wrong word is and what it holds.
#   sh tools/sizetest.sh 145 150 176      -> build/sizetest/SIZETEST-<N>KB.bin
# GPL v3 or later.
set -e
CC=arm-none-eabi-gcc
CFLAGS="-mcpu=cortex-m3 -mthumb -mfloat-abi=soft -Os -ffunction-sections -fdata-sections -fno-strict-aliasing -std=gnu11 -I. -Iboard -DDT_FV2_REVC -DDT_F1"
SRCS="main.c core.c gfx.c ui.c usb.c shell.c fonts.c board/hw.c board/rf_f1.c board/si5351_f.c board/aic3204_f.c board/fastmath_f1.c board/startup.c"
LD="-T board/link_f1_sizetest.ld -nostartfiles -Wl,--gc-sections -specs=nano.specs -specs=nosys.specs"
mkdir -p build/sizetest
for KB in "$@"; do
  T=$((KB * 1024))
  PAD=8
  for try in 1 2 3 4; do
    $CC $CFLAGS -DSIZETEST_KB=$KB -DSIZETEST_PAD=$PAD $LD -o build/sizetest/t.elf $SRCS -lm
    arm-none-eabi-objcopy -O binary build/sizetest/t.elf build/sizetest/t.bin
    N=$(stat -c %s build/sizetest/t.bin)
    [ $N -eq $T ] && break
    PAD=$(( (PAD + T - N) / 4 * 4 ))
  done
  [ $N -eq $T ] || { echo "could not hit $T bytes"; exit 1; }
  PADADDR=$(arm-none-eabi-nm build/sizetest/t.elf | awk '/ sizetest_pad$/{print $1}')
  python3 - build/sizetest/t.bin build/sizetest/SIZETEST-${KB}KB.bin "$PADADDR" <<'PY'
import struct, sys
d = bytearray(open(sys.argv[1], 'rb').read())
base = 0x08010000
po = int(sys.argv[3], 16) - base
assert po % 4 == 0 and len(d) % 4 == 0
s = 0x5A5A5A5A
for (w,) in struct.iter_unpack('<I', bytes(d[:po])):
    s = ((s << 5 | s >> 27) & 0xFFFFFFFF) ^ w
struct.pack_into('<I', d, po, s)
for o in range(po + 4, len(d), 4):
    struct.pack_into('<I', d, o, (base + o) ^ 0xC0FFEE11)
open(sys.argv[2], 'wb').write(d)
print("padding from %.1f KB" % (po / 1024))
PY
  cp build/sizetest/t.elf build/sizetest/SIZETEST-${KB}KB.elf
  echo "SIZETEST-${KB}KB.bin  $(stat -c %s build/sizetest/SIZETEST-${KB}KB.bin) bytes"
done
rm -f build/sizetest/t.elf build/sizetest/t.bin
