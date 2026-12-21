/* EasyVNA-TNG-F: small sinf / cosf / sincosf for the original NanoVNA-F build.
 *
 * newlib's versions bring about 3.3 KB of exact range reduction for huge arguments
 * (__kernel_rem_pio2f, two_over_pi). The screens only ever pass angles of a few turns (needle, arcs,
 * Smith chart, the cable-fault window), so a two-step reduction to [-pi, pi] and a 9th-order
 * polynomial are enough: error below 4e-6 for |x| < 10000 (tested against the C library). Linked only into `make f1`; it replaces
 * the library functions of the same name, which is what keeps the image under the stock bootloader's
 * size limit.
 * GPL v3 or later.
 */
#include <math.h>

static float reduce(float x) {                    /* x - k*2pi, k = nearest integer */
  float k = x * 0.15915494309f;
  k = k < 0 ? (float)(int)(k - 0.5f) : (float)(int)(k + 0.5f);
  x -= k * 6.28125f;                               /* 2pi in two parts (Cody-Waite) */
  x -= k * 1.9353071795864769e-3f;
  return x;
}
/* sin on [-pi/2, pi/2] */
static float sin_p(float x) {
  float z = x * x;
  return x * (1.0f + z * (-1.6666667e-1f + z * (8.3333310e-3f + z * (-1.9840874e-4f + z * 2.7525562e-6f))));
}
static void sc(float x, float *s, float *c) {
  if (!isfinite(x)) { *s = *c = NAN; return; }
  x = reduce(x);                                  /* -pi..pi */
  float a = x > 1.57079633f ? 3.14159265f - x : x < -1.57079633f ? -3.14159265f - x : x;
  *s = sin_p(a);                                  /* sin(pi - x) = sin(x) */
  *c = sin_p(1.57079633f - fabsf(x));             /* cos(x) = sin(pi/2 - |x|), argument in -pi/2..pi/2 */
}
float sinf(float x) { float s, c; sc(x, &s, &c); return s; }
float cosf(float x) { float s, c; sc(x, &s, &c); return c; }
void sincosf(float x, float *s, float *c) { sc(x, s, c); }
