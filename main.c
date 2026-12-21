/*
 * EasyVNA-TNG for the NanoVNA-F V2 (Rev.D, Artery AT32F403A).
 * Start-up order as in DipStick's port: interrupts off, own vector table, clock, pins, screen.
 * No interrupts and no RTOS: one loop measures, reads keys and touch, serves USB and draws.
 * GPL v3 or later.
 */
#include "core.h"
#include "ui.h"
#include "usb.h"

#define SCB_VTOR     REG(0xE000ED08)
#define SYST_CSR     REG(0xE000E010)
#define NVIC_ICER(n) REG(0xE000E180 + 4 * (n))
#define NVIC_ICPR(n) REG(0xE000E280 + 4 * (n))

static void stop(const char *a, const char *b) {
  fill(0, 0, LCD_W, LCD_H, RGB(0, 0, 0));
  gfx_text(LCD_W / 2, 330, &f_34, 2, RGB(0xF2, 0x38, 0x2F), 0, AL_CENTER, a);
  gfx_text(LCD_W / 2, 380, &f_20, 1, RGB(0xFF, 0xB4, 0x63), 0, AL_CENTER, b);
  gfx_text(LCD_W / 2, 440, &f_20, 1, RGB(0x4D, 0x8B, 0xFF), 0, AL_CENTER, "BACK TO STOCK: POWER ON HOLDING THE MIDDLE KEY");
  gfx_text(LCD_W / 2, 466, &f_20, 1, RGB(0x4D, 0x8B, 0xFF), 0, AL_CENTER, "AND COPY THE STOCK UPDATE.BIN TO THE DRIVE");
  for (;;) delay_ms(100);
}

#ifdef DT_FV2_REVC
/* Rev.C test build: a crash shows a screen instead of hanging (startup.c jumps here) */
#ifdef DT_F1
void fault_show(void) { stop("FIRMWARE FAULT", "EASYVNA-TNG-F " S_DASH " PLEASE REPORT WHAT YOU DID"); }
#else
void fault_show(void) { stop("FIRMWARE FAULT", "REV.C TEST BUILD " S_DASH " PLEASE REPORT WHAT YOU DID"); }
#endif
#endif

#ifdef SIZETEST_KB
/* EasyVNA-TNG-F size test 2 (tools/sizetest.sh): finds out how much of an update.bin the stock
   bootloader of the NanoVNA-F really writes, and whether it changes anything in it.
   Layout of the file: code and data, then the padding (board/link_f1_sizetest.ld). The first
   padding word holds a checksum of the code part; every other padding word is its own address
   XOR 0xC0FFEE11. The screen shows where the first wrong word is and what it holds
   (FFFFFFFF = never written, i.e. cut off; anything else = changed by the bootloader).
   Nothing is written to flash. */
extern const uint32_t _image_end[];
const uint32_t sizetest_pad[SIZETEST_PAD / 4] __attribute__((used, aligned(4), section(".sizepad"))) = {1};
static char *st_dec(char *q, uint32_t v) {
  char t[12]; int n = 0;
  do { t[n++] = (char)('0' + v % 10); v /= 10; } while (v);
  while (n) *q++ = t[--n];
  *q = 0; return q;
}
static char *st_str(char *q, const char *s) { while (*s) *q++ = *s++; *q = 0; return q; }
static char *st_kb(char *q, uint32_t addr) {          /* offset from the app start in KB, one decimal */
  uint32_t o = addr - 0x08010000u;
  q = st_dec(q, o / 1024); *q++ = '.'; q = st_dec(q, (o % 1024) * 10 / 1024);
  return st_str(q, " KB");
}
static char *st_hex(char *q, uint32_t v) {
  for (int i = 7; i >= 0; i--) *q++ = "0123456789ABCDEF"[(v >> (4 * i)) & 15];
  *q = 0; return q;
}
static void st_line(int y, uint16_t c, const char *s) { gfx_text(LCD_W / 2, y, &f_23, 1, c, 0, AL_CENTER, s); }
__attribute__((noinline, used)) void sizetest(void);
void sizetest(void) {
  const uint16_t W = RGB(255, 255, 255), G = RGB(0x33, 0xD1, 0x7A), R = RGB(0xF2, 0x38, 0x2F), Y = RGB(0xFF, 0xC4, 0x14);
  char b[48], *q;
  fill(0, 0, LCD_W, LCD_H, RGB(0, 0, 0));
  q = st_str(b, "SIZE TEST 2 " S_DOT " FILE "); q = st_dec(q, SIZETEST_KB); st_str(q, " KB");
  gfx_text(LCD_W / 2, 90, &f_27, 2, Y, 0, AL_CENTER, b);
  /* the code part */
  uint32_t s = 0x5A5A5A5Au;
  for (const uint32_t *p = (const uint32_t *)0x08010000; p < sizetest_pad; p++) s = (s << 5 | s >> 27) ^ *(const volatile uint32_t *)p;
  uint32_t want0 = *(const volatile uint32_t *)sizetest_pad;   /* read the flash, not the initialiser */
  st_line(160, s == want0 ? G : R, s == want0 ? "CODE PART: OK" : "CODE PART: CHANGED");
  /* the padding */
  const uint32_t *first = 0, *last = 0;
  uint32_t bad = 0, ff = 0, firstval = 0;
  for (const uint32_t *p = sizetest_pad + 1; p < _image_end; p++) {
    uint32_t want = (uint32_t)p ^ 0xC0FFEE11u;
    uint32_t v = *(const volatile uint32_t *)p;
    if (v != want) {
      if (!first) { first = p; firstval = v; }
      last = p; bad++;
      if (v == 0xFFFFFFFFu) ff++;
    }
  }
  q = st_str(b, "PADDING FROM "); st_kb(q, (uint32_t)sizetest_pad);
  st_line(200, W, b);
  q = st_str(b, "FILE ENDS AT "); st_kb(q, (uint32_t)_image_end);
  st_line(232, W, b);
  if (!bad) {
    gfx_text(LCD_W / 2, 300, &f_huge, 0, G, 0, AL_CENTER, "OK");
    st_line(440, W, "THE WHOLE FILE ARRIVED UNCHANGED");
  } else {
    q = st_str(b, "FIRST WRONG AT "); st_kb(q, (uint32_t)first);
    st_line(300, R, b);
    q = st_str(b, "VALUE THERE "); st_hex(q, firstval);
    st_line(336, R, b);
    q = st_str(b, "LAST WRONG AT "); st_kb(q, (uint32_t)last);
    st_line(372, R, b);
    q = st_str(b, "WRONG WORDS "); q = st_dec(q, bad); q = st_str(q, " " S_DOT " OF THEM FFFFFFFF "); st_dec(q, ff);
    st_line(408, R, b);
    st_line(460, W, ff == bad && last == _image_end - 1 ? "LOOKS CUT OFF (END NEVER WRITTEN)" : "SOMETHING WAS CHANGED, NOT JUST CUT");
  }
  st_line(560, RGB(0x4D, 0x8B, 0xFF), "PLEASE TAKE A PHOTO OF THIS SCREEN.");
  st_line(596, RGB(0x4D, 0x8B, 0xFF), "NOTHING WAS SAVED. THEN COPY THE");
  st_line(628, RGB(0x4D, 0x8B, 0xFF), "NORMAL UPDATE.BIN AGAIN.");
  for (;;) delay_ms(100);
}
#endif

int main(void) {
  __asm volatile ("cpsid i");
  for (int n = 0; n < 3; n++) { NVIC_ICER(n) = 0xFFFFFFFF; NVIC_ICPR(n) = 0xFFFFFFFF; }
  SYST_CSR = 0;
  SCB_VTOR = 0x08010000;
  int xtal = hw_clock_init();
  hw_gpio_init();
  lcd_init();
  time_init();
  bat_init();
  touch_init();
  fill(0, 0, LCD_W, LCD_H, RGB(0, 0, 0));
#ifdef SIZETEST_KB
  (void)xtal;
  sizetest();
#endif
  if (!xtal) stop("CLOCK CRYSTAL NOT RUNNING", "EASYVNA-TNG CANNOT MEASURE WITHOUT IT");
  gfx_text(LCD_W / 2, 380, &f_44, 4, RGB(0xFF, 0x8A, 0x00), 0, AL_CENTER, "EASYVNA-TNG");
  int rf = rf_init();
  if (!(rf & RF_ADC_RUNNING)) stop("RECEIVER SAMPLING DID NOT START", "PLEASE REPORT THIS");
  cfg_load();
  calage_boot();
  prefs_load();
#ifdef DT_F1
  screen_prefs_load();
  backlight_set(bright_pct[bright_idx()]);
#endif
  usb_init();
#ifdef DT_F1
  hw_poll_hook = usb_poll;                       /* EasyVNA-TNG-F r5: answer the host during every wait */
#endif
  input_init();
  if (!cfg.touch_ok) touch_calibrate();
  ui_init();
  for (;;) ui_task();
}
