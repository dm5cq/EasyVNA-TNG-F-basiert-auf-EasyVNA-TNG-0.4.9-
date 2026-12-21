/*
 * EasyVNA-TNG: USB serial port (CDC ACM) on the AT32F403A's full-speed device, polled.
 * GPL v3 or later.
 */
#pragma once
#include <stdint.h>
#include <stdbool.h>

void usb_init(void);                     /* after the clock runs at 168 MHz */
void usb_poll(void);                     /* moves data; call often (no interrupts in this firmware) */
bool usb_configured(void);
int  usb_read(uint8_t *buf, int max);    /* what has arrived, never waits */
int  usb_write(const void *buf, int len);/* 1 when all went out; waits while the host reads (gives up after 2 s without progress) */
void usb_puts(const char *s);
void shell_task(void);
#ifdef DT_F1
bool usb_host_present(void);             /* EasyVNA-TNG-F r5: a computer's USB port is there (frames seen) */
void usb_diag(char *b);                  /* EasyVNA-TNG-F r5: counters for SETUP -> INFO (48 bytes) */
#endif                   /* reads command lines and runs them (main loop only) */
