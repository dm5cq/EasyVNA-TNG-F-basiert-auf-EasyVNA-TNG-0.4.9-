/* Size test variant of link_f1.ld (tools/sizetest.sh).
 * EasyVNA-TNG-F: the original NanoVNA-F by BH5HNU / Deepelec (STM32F103VE: 512 KB flash, 64 KB RAM),
 * hardware 2.2 and later. The same layout as DipStick's NanoVNA-F build:
 *   0x08000000  64 KB   the U-disk bootloader (never touched)
 *   0x08010000  176 KB  the application (this image; the stock firmware goes here too)
 *   0x0803C000  44 KB   settings and calibrations (FLASH2_BASE in hw.h)
 *   0x08078000          where the stock firmware keeps its own settings (left alone)
 */
MEMORY {
  FLASH (rx)  : ORIGIN = 0x08010000, LENGTH = 176K
  RAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 64K
}
_estack = ORIGIN(RAM) + LENGTH(RAM);
SECTIONS {
  .isr_vector : { KEEP(*(.isr_vector)) } > FLASH
  .text : { *(.text*) *(.rodata*) *(.ARM.exidx*) . = ALIGN(4); } > FLASH   /* exidx here: nothing may follow the padding */
  _sidata = LOADADDR(.data);
  .data : { _sdata = .; *(.data*) . = ALIGN(4); _edata = .; } > RAM AT > FLASH
  .sizepad : { KEEP(*(.sizepad)) } > FLASH        /* size test only: padding at the very end */
  _image_end = LOADADDR(.sizepad) + SIZEOF(.sizepad);
  .bss  : { _sbss = .; *(.bss*) *(COMMON) . = ALIGN(4); _ebss = .; } > RAM
  /* keep at least 6 KB for the stack */
  ASSERT(_ebss + 6144 <= _estack, "NanoVNA-F: not enough RAM left for the stack")
}
