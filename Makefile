# EasyVNA-TNG for the NanoVNA-F V2 (Rev.D, Artery AT32F403A). Needs only arm-none-eabi-gcc.
#   make        -> build/EasyVNA-TNG-FV2-$(VERSION).bin
#   make fonts  -> regenerate fonts.c / dt_fonts.h from fonts/*.woff (needs python3 + pillow)
#   make sim    -> build/sim: draws every screen into PNG files on a PC (needs a host C compiler)
# Install: rename the .bin to update.bin, power on holding the middle key, copy it to the
# drive that appears, eject, power off and on. Back to stock: the same with the stock update.bin.
CC      = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
SIZE    = arm-none-eabi-size
VERSION = 0.4.9
CFLAGS  = -mcpu=cortex-m4 -mthumb -mfloat-abi=soft -O2 -ffunction-sections -fdata-sections -fno-strict-aliasing \
          -Wall -Wextra -Wno-unused-parameter -std=gnu11 -I. -Iboard
LDFLAGS = -T board/link.ld -nostartfiles -Wl,--gc-sections -specs=nano.specs -specs=nosys.specs
SRCS    = main.c core.c gfx.c ui.c usb.c shell.c fonts.c board/hw.c board/rf.c board/startup.c
HDRS    = core.h gfx.h ui.h usb.h dt_fonts.h board/hw.h board/rf.h
OUT     = build/EasyVNA-TNG-FV2-$(VERSION)

OUTC    = build/EasyVNA-TNG-FV2-RevC-$(VERSION)
CFLAGSC = -mcpu=cortex-m3 -mthumb -mfloat-abi=soft -Os -ffunction-sections -fdata-sections -fno-strict-aliasing \
          -Wall -Wextra -Wno-unused-parameter -std=gnu11 -I. -Iboard -DDT_FV2_REVC

all: $(OUT).bin
$(OUT).elf: $(SRCS) $(HDRS) board/link.ld
	@mkdir -p build
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(SRCS) -lm
$(OUT).bin: $(OUT).elf
	$(OBJCOPY) -O binary $< $@
	$(SIZE) $<
# Rev.C (GigaDevice GD32F103, 64 KB RAM): a test build, no USB
revc: $(OUTC).bin
$(OUTC).elf: $(SRCS) $(HDRS) board/link_revc.ld
	@mkdir -p build
	$(CC) $(CFLAGSC) -T board/link_revc.ld -nostartfiles -Wl,--gc-sections -specs=nano.specs -specs=nosys.specs -o $@ $(SRCS) -lm
$(OUTC).bin: $(OUTC).elf
	$(OBJCOPY) -O binary $< $@
	$(SIZE) $<
# EasyVNA-TNG-F: the original NanoVNA-F by BH5HNU / Deepelec (STM32F103VE, Si5351 + TLV320AIC3204),
# hardware 2.2 and later, on DipStick's NanoVNA-F drivers. No USB:  make f1
F1VER   = $(shell sed -n 's/^#define F1_VERSION "\(.*\)"/\1/p' core.h)
OUTF    = build/EasyVNA-TNG-F-$(F1VER)
CFLAGSF = -mcpu=cortex-m3 -mthumb -mfloat-abi=soft -Os -ffunction-sections -fdata-sections -fno-strict-aliasing \
          -Wall -Wextra -Wno-unused-parameter -std=gnu11 -I. -Iboard -DDT_FV2_REVC -DDT_F1
SRCSF   = main.c core.c gfx.c ui.c usb.c shell.c fonts.c board/hw.c board/rf_f1.c board/si5351_f.c board/aic3204_f.c board/fastmath_f1.c board/startup.c
HDRSF   = $(HDRS) board/f_shim.h board/si5351_f.h
f1: $(OUTF).bin
$(OUTF).elf: $(SRCSF) $(HDRSF) board/link_f1.ld
	@mkdir -p build
	$(CC) $(CFLAGSF) -T board/link_f1.ld -nostartfiles -Wl,--gc-sections -specs=nano.specs -specs=nosys.specs -o $@ $(SRCSF) -lm
# the stock NanoVNA-F bootloader takes an update.bin of at most 160 KB (163840 bytes); a larger
# file is refused and the old firmware keeps running (measured with tools/sizetest.sh, DM5CQ HW 2.2)
F1_MAX  = 163840
$(OUTF).bin: $(OUTF).elf
	$(OBJCOPY) -O binary $< $@
	$(SIZE) $<
	@n=$$(stat -c %s $@); echo "update.bin: $$n of $(F1_MAX) bytes"; \
	  if [ $$n -gt $(F1_MAX) ]; then echo "TOO LARGE for the NanoVNA-F bootloader"; rm -f $@; exit 1; fi
fonts:
	python3 tools/mkfonts.py
sim: build/sim
build/sim: $(SRCS) $(HDRS) sim/sim.c
	@mkdir -p build
	cc -O1 -g -DTNG_SIM -I. -Iboard -o $@ sim/sim.c core.c gfx.c ui.c shell.c fonts.c -lm
sim-f1: build/sim_f1
build/sim_f1: $(SRCS) $(HDRS) sim/sim.c
	@mkdir -p build
	cc -O1 -g -DTNG_SIM -DDT_FV2_REVC -DDT_F1 -I. -Iboard -o $@ sim/sim.c core.c gfx.c ui.c shell.c fonts.c -lm
clean:
	rm -rf build
.PHONY: all revc f1 fonts sim sim-f1 clean
